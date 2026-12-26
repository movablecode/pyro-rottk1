-- tests/run_p100_centennial_seal.lua — P100 Centennial Milestone Seal Verification Suite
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

local function is_finite(x)
  return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge
end

local engine = require("engine")
local save = engine.save
local state = engine.state
local imp = engine.imperial
local pers = engine.personality
local traits_data = require("data.traits")
local dh_data = require("data.dialogue_hooks")
local em_data = require("data.emergent_lines")
local dm_data = require("data.domestic_lines")
local enc_data = require("data.encounter_lines")
local nov_data = require("data.novel_events")
local dlg_data = require("data.dialogues")
local generals = require("data.generals")

local t0 = os.clock()

-- 1. All 129/129 curated officers present across traits + 3 hero-voice pools
local curated = {}
local counts = {}
for name in pairs(traits_data.FAMOUS or {}) do
  curated[#curated + 1] = name
  counts[name] = 0
end
table.sort(curated)
check("data.traits FAMOUS == 129", #curated == 129, tostring(#curated))

local function check_129(label, pool)
  local missing = 0
  for _, name in ipairs(curated) do
    if pool[name] == nil then missing = missing + 1 end
  end
  check("129/129 curated in " .. label, missing == 0, "missing=" .. tostring(missing))
end
check_129("dialogue_hooks.FAMOUS", dh_data.FAMOUS or {})
check_129("emergent_lines.FAMOUS", em_data.FAMOUS or {})
check_129("domestic_lines.FAMOUS", dm_data.FAMOUS or {})

-- 2. Narrative corpus volume, source_dups == 0, and min_cov >= 19
local enc_pairs = 0
for k in pairs(enc_data.PAIRS or {}) do
  enc_pairs = enc_pairs + 1
  local a, b = tostring(k):match("^([^|]+)|([^|]+)$")
  if a and counts[a] then counts[a] = counts[a] + 1 end
  if b and counts[b] then counts[b] = counts[b] + 1 end
end
local src_dups = 0
local fh = io.open("data/encounter_lines.lua", "r")
if fh then
  local seen = {}
  for line in fh:lines() do
    local a, b = line:match('pair_key%(%"([^"]+)%"%s*,%s*%"([^"]+)%"%)')
    if a and b then
      local canon = (a < b) and (a .. "|" .. b) or (b .. "|" .. a)
      if seen[canon] then src_dups = src_dups + 1 else seen[canon] = true end
    end
  end
  fh:close()
end

for _, ev in ipairs(nov_data or {}) do
  local seen = {}
  local function bump(n)
    if n and counts[n] and not seen[n] then seen[n] = true; counts[n] = counts[n] + 1 end
  end
  bump(ev.speaker)
  bump(ev.listener)
  for _, rn in ipairs(ev.required_generals or {}) do bump(rn) end
  for _, ln in ipairs(ev.lines or {}) do bump(ln.speaker) end
end
for _, dg in ipairs(dlg_data or {}) do
  local seen = {}
  local function bump(n)
    if n and counts[n] and not seen[n] then seen[n] = true; counts[n] = counts[n] + 1 end
  end
  bump(dg.speaker)
  bump(dg.listener)
  for _, ln in ipairs(dg.lines or {}) do bump(ln.speaker) end
end

local min_cov = math.huge
for _, name in ipairs(curated) do
  if counts[name] < min_cov then min_cov = counts[name] end
end
if min_cov == math.huge then min_cov = 0 end

local nov_n = #(nov_data or {})
local dlg_n = #(dlg_data or {})
check("encounter_lines >= 1200 unique pairs", enc_pairs >= 1200, tostring(enc_pairs))
check("encounter_lines source_dups == 0", src_dups == 0, tostring(src_dups))
check("novel_events >= 1000", nov_n >= 1000, tostring(nov_n))
check("dialogues >= 1200", dlg_n >= 1200, tostring(dlg_n))
check("min curated coverage >= 19", min_cov >= 19, tostring(min_cov))

-- 3. 528/528 valid PNG portraits & 0 non-comment pyro.tui refs
local PNG_MAGIC = "\137PNG\r\n\26\n"
local ok_png = 0
for _, g in ipairs(generals) do
  local pfh = io.open("assets/portraits/" .. tostring(g.portrait_id or g.id) .. ".png", "rb")
  if pfh then
    local hdr = pfh:read(8)
    local sz = pfh:seek("end")
    pfh:close()
    if hdr == PNG_MAGIC and (sz or 0) > 8 then ok_png = ok_png + 1 end
  end
end
check("all valid PNG portraits", ok_png == #generals and #generals >= 528, ok_png .. "/" .. #generals)

local tui_refs = 0
local p = io.popen('ls -1 init.lua src/*.lua engine/*.lua 2>/dev/null')
if p then
  for path in p:lines() do
    local lfh = io.open(path, "r")
    if lfh then
      for line in lfh:lines() do
        local code = line:gsub("%-%-.*$", "")
        if code:find("pyro.tui", 1, true) then tui_refs = tui_refs + 1; break end
      end
      lfh:close()
    end
  end
  p:close()
end
check("0 non-comment pyro.tui refs", tui_refs == 0, tostring(tui_refs))

-- 4. All 6 scenarios: boot -> 10 turns -> save/load round-trip -> core invariants
local SCENARIOS = {
  { id = "s184", pf = "han", seed = 10001 },
  { id = "s190", pf = "shu", seed = 10002 },
  { id = "s200", pf = "shu", seed = 10003 },
  { id = "s208", pf = "shu", seed = 10004 },
  { id = "s220", pf = "shu", seed = 10005 },
  { id = "s234", pf = "shu", seed = 10006 },
}

for _, sc in ipairs(SCENARIOS) do
  local pf = sc.pf
  local st = engine.new({ scenario = sc.id, player_faction = pf, seed = sc.seed })
  if not state.get_faction(st, pf) then
    pf = st.factions[1].id
    st = engine.new({ scenario = sc.id, player_faction = pf, seed = sc.seed })
  end

  local snap = {}
  for _, g in ipairs(st.generals or {}) do
    snap[g.id] = {}
    for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits and g.traits[ax] end
  end

  for _ = 1, 10 do
    if st.status ~= "playing" then break end
    engine.turn.end_turn(st)
  end

  local blob = save.dumps(st)
  local loaded = save.loads(blob)
  check(sc.id .. " save/load round-trip", type(loaded) == "table")
  st = loaded or st

  local bad_city, dead_rulers, bad_loy, bad_leg, mutated = 0, 0, 0, 0, 0
  for _, c in ipairs(st.cities or {}) do
    for _, f in ipairs({ "gold", "food", "troops", "pop", "unrest", "order" }) do
      if c[f] ~= nil and (not is_finite(c[f]) or c[f] < 0) then bad_city = bad_city + 1 end
    end
  end
  for _, f in ipairs(state.alive_factions(st)) do
    if f.ruler_id then
      local rg = state.get_general(st, f.ruler_id)
      if rg and rg.alive == false then dead_rulers = dead_rulers + 1 end
    end
  end
  for _, g in ipairs(st.generals or {}) do
    if g.alive ~= false and g.loyalty ~= nil and (not is_finite(g.loyalty) or g.loyalty < 0 or g.loyalty > 100) then
      bad_loy = bad_loy + 1
    end
    local sn = snap[g.id]
    if sn then
      for _, ax in ipairs(pers.AXES) do
        if (g.traits and g.traits[ax]) ~= sn[ax] then mutated = mutated + 1 end
      end
    end
  end
  for _, f in ipairs(st.factions or {}) do
    local leg = imp.get_legitimacy(st, f.id)
    if not is_finite(leg) or leg < 0 or leg > 100 then bad_leg = bad_leg + 1 end
  end

  check(sc.id .. " zero NaN/negative city resources", bad_city == 0, tostring(bad_city))
  check(sc.id .. " zero dead-ruler leaks", dead_rulers == 0, tostring(dead_rulers))
  check(sc.id .. " loyalty in [0,100]", bad_loy == 0, tostring(bad_loy))
  check(sc.id .. " legitimacy in [0,100]", bad_leg == 0, tostring(bad_leg))
  check(sc.id .. " zero trait mutations", mutated == 0, tostring(mutated))
end

local elapsed_ms = (os.clock() - t0) * 1000
print(string.format("[p100] pairs=%d nov=%d dlg=%d portraits=%d/%d traits=%d min_cov=%d",
  enc_pairs, nov_n, dlg_n, ok_png, #generals, #curated, min_cov))
print(string.format("ROTTK-1 P100 centennial seal: %d passed, %d failed (ms=%.1f)", pass, fail, elapsed_ms))
os.exit(fail == 0 and 0 or 1)
