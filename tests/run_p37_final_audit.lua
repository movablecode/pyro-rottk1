-- tests/run_p37_final_audit.lua — P37 Comprehensive Data Integrity & Cross-Reference Audit
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n")
  end
end

local function is_finite(v)
  return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
end

local engine = require("engine")
local generals = require("data.generals")
local cities = require("data.cities")
local factions = require("data.factions")
local traits = require("data.traits")
local dh = require("data.dialogue_hooks")
local em = require("data.emergent_lines")
local dm = require("data.domestic_lines")
local pers = require("engine.personality")
local goods = require("data.goods")

-- 1. Build faction & city ID maps
local fid_map = {}
for _, f in ipairs(factions) do
  check("faction unique id: " .. tostring(f.id), f.id and not fid_map[f.id])
  fid_map[f.id] = true
end

local cid_map = {}
for _, c in ipairs(cities) do
  cid_map[c.id] = c
end

-- 2. City graph integrity
local dup_city, bad_adj, bad_spec, bad_res = 0, 0, 0, 0
local seen_cid = {}
for _, c in ipairs(cities) do
  if seen_cid[c.id] then dup_city = dup_city + 1 end
  seen_cid[c.id] = true
  for _, nid in ipairs(c.neighbors or c.adj or {}) do
    if not cid_map[nid] then bad_adj = bad_adj + 1 end
  end
  if c.specialty and goods.GOODS and not goods.GOODS[c.specialty] then
    bad_spec = bad_spec + 1
  end
  for _, k in ipairs({ "gold", "food", "troops", "pop", "defense" }) do
    if c[k] ~= nil and (not is_finite(c[k]) or c[k] < 0) then bad_res = bad_res + 1 end
  end
end
check("all cities have unique id", dup_city == 0, tostring(dup_city))
check("zero dangling city neighbor refs", bad_adj == 0, tostring(bad_adj))
check("all city specialties valid", bad_spec == 0, tostring(bad_spec))
check("all city initial resources non-negative/finite", bad_res == 0, tostring(bad_res))

-- 3. Generals integrity
local seen_gid = {}
local name_to_count = {}
local dup_gid, bad_name, bad_stat, bad_ref = 0, 0, 0, 0
for _, g in ipairs(generals) do
  if not g.id or seen_gid[g.id] then dup_gid = dup_gid + 1 end
  seen_gid[g.id] = true
  if type(g.name) ~= "string" or g.name == "" then
    bad_name = bad_name + 1
  else
    name_to_count[g.name] = (name_to_count[g.name] or 0) + 1
  end
  if type(g.stats) == "table" then
    for _, sk in ipairs({ "war", "int", "pol", "ldr", "cha" }) do
      local v = g.stats[sk]
      if v ~= nil and (not is_finite(v) or v < 0 or v > 120) then bad_stat = bad_stat + 1 end
    end
  end
  if g.faction_id and not fid_map[g.faction_id] then bad_ref = bad_ref + 1 end
  if g.city_id and not cid_map[g.city_id] then bad_ref = bad_ref + 1 end
end
check("all generals have unique id", dup_gid == 0, tostring(dup_gid))
check("all generals have valid name", bad_name == 0, tostring(bad_name))
check("all general stats in sane bounds (0..120)", bad_stat == 0, tostring(bad_stat))
check("all general faction_id/city_id refs valid", bad_ref == 0, tostring(bad_ref))

-- 4. All FAMOUS names appear in data/generals.lua without duplicates & 129/129 voice coverage
local famous_names = {}
for name in pairs(traits.FAMOUS or {}) do
  famous_names[#famous_names + 1] = name
end
table.sort(famous_names)
check("traits.FAMOUS count == 129", #famous_names == 129, tostring(#famous_names))

local missing_gen, dup_gen, miss_dh, miss_em, miss_dm = 0, 0, 0, 0, 0
for _, name in ipairs(famous_names) do
  local cnt = name_to_count[name] or 0
  if cnt == 0 then missing_gen = missing_gen + 1 end
  if cnt > 1 then dup_gen = dup_gen + 1 end
  if not (dh.FAMOUS and dh.FAMOUS[name] and #dh.FAMOUS[name] > 0) then miss_dh = miss_dh + 1 end
  if not (em.FAMOUS and em.FAMOUS[name] and #em.FAMOUS[name] > 0) then miss_em = miss_em + 1 end
  if not (dm.FAMOUS and type(dm.FAMOUS[name]) == "table" and next(dm.FAMOUS[name]) ~= nil) then miss_dm = miss_dm + 1 end
end
check("all 129 FAMOUS exist in data/generals.lua", missing_gen == 0, tostring(missing_gen))
check("no duplicate FAMOUS names in data/generals.lua", dup_gen == 0, tostring(dup_gen))
check("129/129 FAMOUS covered in dialogue_hooks.FAMOUS", miss_dh == 0, tostring(miss_dh))
check("129/129 FAMOUS covered in emergent_lines.FAMOUS", miss_em == 0, tostring(miss_em))
check("129/129 FAMOUS covered in domestic_lines.FAMOUS", miss_dm == 0, tostring(miss_dm))

-- 5. All 6 scenarios boot cleanly with >= 1 city & >= 1 alive officer per living faction + read-only traits
local scenarios = { "s184", "s190", "s200", "s208", "s220", "s234" }
for _, sc in ipairs(scenarios) do
  local ok_new, st = pcall(engine.new, { scenario = sc, seed = 3700 })
  check(sc .. " boots cleanly", ok_new == true and type(st) == "table", tostring(st))
  if ok_new and type(st) == "table" then
    local alive = engine.state.alive_factions(st)
    check(sc .. " has living factions", #alive >= 2, tostring(#alive))
    local no_city, no_gen = 0, 0
    for _, f in ipairs(alive) do
      if #engine.state.faction_cities(st, f.id) < 1 then no_city = no_city + 1 end
      local has_g = false
      for _, g in ipairs(st.generals or {}) do
        if g.faction_id == f.id and g.alive ~= false then has_g = true; break end
      end
      if not has_g then no_gen = no_gen + 1 end
    end
    check(sc .. " every living faction has >= 1 city", no_city == 0, tostring(no_city))
    check(sc .. " every living faction has >= 1 alive officer", no_gen == 0, tostring(no_gen))

    local snap = {}
    for i, g in ipairs(st.generals) do
      snap[i] = {}
      for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
    end
    engine.end_turn(st)
    local mutated = 0
    for i, g in ipairs(st.generals) do
      for _, ax in ipairs(pers.AXES) do
        if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
      end
    end
    check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))
  end
end

print(string.format("[audit] factions=%d cities=%d generals=%d famous=%d scenarios=%d",
  #factions, #cities, #generals, #famous_names, #scenarios))
print(string.format("ROTTK-1 P37 final audit tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
