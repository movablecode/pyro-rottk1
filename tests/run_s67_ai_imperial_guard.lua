-- tests/run_s67_ai_imperial_guard.lua — S67 regression guard for S65 AI imperial claim & stab=0 fix
package.path = "./?.lua;./?/init.lua;" .. package.path

local pass, fail = 0, 0
local function check(cond, msg)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. tostring(msg) .. "\n")
  end
end

local engine = require("engine.init")
local imp = require("engine.imperial")
local pol = require("engine.policy")

-- 1. Multi-seed s220 dominant AI simulation: must break stab=0 and claim Emperor within 45 turns
local seeds = { 4700, 1234, 2026 }
for _, seed in ipairs(seeds) do
  local st = engine.new({ player_faction = "shu", seed = seed, scenario = "s220" })
  check(imp.get_emperor(st) == nil, "s220 seed=" .. seed .. " starts with vacant throne")
  local claimed_turn = nil
  for t = 1, 45 do
    engine.end_turn(st)
    if imp.get_emperor(st) ~= nil then
      claimed_turn = t
      break
    end
  end
  check(claimed_turn ~= nil, "s220 seed=" .. seed .. " dominant AI claims Emperor within 45 turns")
end

-- 2. Controlled RNG check: float() = 0.12 triggers dominant (>=10 cities) stab/claim, NOT small realm (<10 cities)
local function make_realm_state(num_cities, fixed_float)
  local cities = {}
  for i = 1, num_cities do
    cities[#cities + 1] = {
      id = "c" .. i,
      name = "성" .. i,
      faction_id = "wei",
      troops = 10000,
      gold = 5000,
      food = 5000,
      neighbors = {},
    }
  end
  local f_shu = { id = "shu", name = "촉", alive = true }
  local f_wei = { id = "wei", name = "위", alive = true, ruler_id = "caopi" }
  local cmap = {}
  for _, c in ipairs(cities) do cmap[c.id] = c end
  local g_caopi = { id = "caopi", name = "조비", faction_id = "wei", city_id = "c1", alive = true }
  local st = {
    year = 220, month = 1, player_faction = "shu",
    factions = { f_shu, f_wei },
    _faction_map = { shu = f_shu, wei = f_wei },
    cities = cities,
    _city_map = cmap,
    generals = { g_caopi },
    _general_map = { caopi = g_caopi },
    stability = { shu = 0, wei = 0 },
    imperial = { emperor = nil, claimants = {}, legitimacy = { shu = 60, wei = 75 } },
    rng = { float = function() return fixed_float end },
    logs = {},
  }
  return st
end

-- Dominant realm (10 cities, vacant throne, stab=0) with float()=0.12:
--   stab_chance = 0.20 > 0.12 -> breaks stab=0 -> stab=1
--   claim_chance = 0.15 > 0.12 -> claims Emperor immediately!
local st_dom = make_realm_state(10, 0.12)
pol.adjust_stability(st_dom, "wei", 0)
imp.tick_turn(st_dom)
check(pol.get_stability(st_dom, "wei") >= 1, "dominant realm (>=10 cities) breaks stab=0 at RNG 0.12")
check(imp.get_emperor(st_dom) == "wei", "dominant realm (>=10 cities) claims Emperor at RNG 0.12")

-- Small realm (6 cities, vacant throne, stab=0) with float()=0.12:
--   stab_chance = 0.10 < 0.12 -> does NOT stabilize
--   claim_chance = 0.08 < 0.12 -> does NOT claim Emperor
local st_small = make_realm_state(6, 0.12)
pol.adjust_stability(st_small, "wei", 0)
imp.tick_turn(st_small)
check(pol.get_stability(st_small, "wei") == 0, "small realm (<10 cities) unchanged at RNG 0.12 (stab=0)")
check(imp.get_emperor(st_small) == nil, "small realm (<10 cities) unchanged at RNG 0.12 (emperor=nil)")

-- Non-vacant throne: even dominant realm keeps baseline 0.08 claim chance
local st_taken = make_realm_state(12, 0.12)
st_taken.imperial.emperor = "wu"
st_taken.stability.wei = 1
imp.tick_turn(st_taken)
check(not imp.is_claimant(st_taken, "wei"), "dominant realm uses baseline 0.08 claim chance when throne occupied")

print(string.format("ROTTK-1 S67 AI imperial guard tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
