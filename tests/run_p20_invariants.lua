-- tests/run_p20_invariants.lua — P20 Global Invariants & Roster Voice Audit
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

local function list_lua_files(dir)
  local out = {}
  local p = io.popen('ls -1 "' .. dir .. '"/*.lua 2>/dev/null')
  if p then
    for line in p:lines() do
      out[#out + 1] = line
    end
    p:close()
  end
  return out
end

-- 1. Static audit across engine/*.lua, data/*.lua, src/*.lua
local adjust_violations = {}
local direct_mut_violations = {}
local allow_direct = {
  ["engine/personality.lua"] = true,
  ["data/traits.lua"] = true,
  ["engine/state.lua"] = true,
}

for _, dir in ipairs({ "engine", "data", "src" }) do
  for _, path in ipairs(list_lua_files(dir)) do
    local f = io.open(path, "r")
    if f then
      local lno = 0
      for line in f:lines() do
        lno = lno + 1
        local code = line:gsub("%-%-.*$", "")
        if path ~= "engine/personality.lua" then
          if code:find("personality%.adjust%s*%(") or code:find("pers%.adjust%s*%(") then
            adjust_violations[#adjust_violations + 1] = path .. ":" .. lno
          end
        end
        if not allow_direct[path] then
          if code:match("%.traits%.[a-z_]+%s*=%s*[^=]") then
            direct_mut_violations[#direct_mut_violations + 1] = path .. ":" .. lno
          end
        end
      end
      f:close()
    end
  end
end

check("zero personality.adjust() callers outside personality.lua",
  #adjust_violations == 0, table.concat(adjust_violations, ", "))
check("zero direct g.traits.<axis> = mutations outside allowlist",
  #direct_mut_violations == 0, table.concat(direct_mut_violations, ", "))

-- 2. Roster parity audit: traits.FAMOUS == 129 & present in dh, em, dm
local traits = require("data.traits")
local dh = require("data.dialogue_hooks")
local em = require("data.emergent_lines")
local dm = require("data.domestic_lines")

local trait_cnt = 0
local missing_dh, missing_em, missing_dm = {}, {}, {}
for name in pairs(traits.FAMOUS) do
  trait_cnt = trait_cnt + 1
  if not dh.FAMOUS[name] then missing_dh[#missing_dh + 1] = name end
  if not em.FAMOUS[name] then missing_em[#missing_em + 1] = name end
  if not dm.FAMOUS[name] then missing_dm[#missing_dm + 1] = name end
end
check("traits.FAMOUS count == 129", trait_cnt == 129, tostring(trait_cnt))
check("all 129 FAMOUS in dialogue_hooks.FAMOUS", #missing_dh == 0, #missing_dh .. " missing")
check("all 129 FAMOUS in emergent_lines.FAMOUS", #missing_em == 0, #missing_em .. " missing")
check("all 129 FAMOUS in domestic_lines.FAMOUS", #missing_dm == 0, #missing_dm .. " missing")

-- 3. Runtime audit across ALL 6 scenarios (10 turns each)
local engine = require("engine")
local pers = require("engine.personality")
local lc = require("engine.lifecycle")

for _, sc_id in ipairs({ "s184", "s190", "s200", "s208", "s220", "s234" }) do
  local st = engine.new({ scenario = sc_id, player_faction = "shu", seed = 2020 })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  local errs = 0
  for _ = 1, 10 do
    st.active_dialogue = nil
    local ok = pcall(engine.end_turn, st)
    if not ok then errs = errs + 1; break end
    if st.status ~= "playing" then break end
  end
  check(sc_id .. " 10-turn zero errors", errs == 0)

  local bad_nums = 0
  for _, c in ipairs(st.cities) do
    for _, k in ipairs({ "gold", "food", "troops", "pop", "dev", "commerce", "agri", "defense" }) do
      if not is_finite(c[k]) then bad_nums = bad_nums + 1 end
    end
  end
  for _, g in ipairs(st.generals) do
    if not is_finite(g.loyalty) or not is_finite(g.age) then bad_nums = bad_nums + 1 end
  end
  check(sc_id .. " zero NaN/inf", bad_nums == 0, tostring(bad_nums))

  local mut = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mut = mut + 1 end
    end
  end
  check(sc_id .. " 100% trait immutability", mut == 0, tostring(mut))

  check(sc_id .. " event_queue <= 12", #(st.event_queue or {}) <= 12)
  check(sc_id .. " emergent_log <= 60", #(st.emergent_log or {}) <= 60)
  check(sc_id .. " encounter_log <= 40", #(st.encounter_log or {}) <= 40)

  local empty_f = 0
  for _, f in ipairs(engine.state.alive_factions(st)) do
    if #lc.alive_generals(st, f.id) < 1 then empty_f = empty_f + 1 end
  end
  check(sc_id .. " >= 1 alive officer per living faction", empty_f == 0, tostring(empty_f))
end

print(string.format("ROTTK-1 P20 global invariants tests: %d passed, %d failed (traits=%d)", pass, fail, trait_cnt))
os.exit(fail == 0 and 0 or 1)
