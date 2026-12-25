-- tests/run_p13_hook_wiring.lua — P13 live dialogue hook wiring tests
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

local engine = require("engine")
local battle = require("engine.battle")
local diplomacy = require("engine.diplomacy")
local assignments = require("engine.assignments")
local pers = require("engine.personality")

local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 131313 })
st.emergent_log = {}

-- Snapshot traits for strict read-only verification
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do
    snap[i][ax] = g.traits[ax]
  end
end

-- 1. Live battle.attack triggers on_battle & appends to emergent_log
local c02 = engine.state.get_city(st, "c02")
c02.troops = 30000
local ok_b, bres = battle.attack(st, "c02", "c08", 12000)
check("live battle.attack ok", ok_b == true and type(bres) == "table")
check("battle appended hook to emergent_log", #st.emergent_log == 1, tostring(#st.emergent_log))
local bev = st.emergent_log[#st.emergent_log]
check("battle hook kind starts with hook_", type(bev.action_kind) == "string" and bev.action_kind:find("^hook_") ~= nil, tostring(bev.action_kind))
check("battle return table includes optional hook", type(bres.hook) == "table" and type(bres.hook.toast) == "string")

-- 2. Live diplomacy hooks: propose_alliance, propose_truce, break_alliance
diplomacy.add_relation(st, "shu", "wu", 60)
local before_dip = #st.emergent_log
local ok_a = diplomacy.propose_alliance(st, "shu", "wu")
check("propose_alliance ok", ok_a == true)
check("alliance fired hook_dip_ally", #st.emergent_log == before_dip + 1 and st.emergent_log[#st.emergent_log].action_kind == "hook_dip_ally")

local ok_t = diplomacy.propose_truce(st, "shu", "wu")
check("propose_truce ok", ok_t == true)
check("truce fired hook_dip_truce", #st.emergent_log == before_dip + 2 and st.emergent_log[#st.emergent_log].action_kind == "hook_dip_truce")

local ok_br = diplomacy.break_alliance(st, "shu", "wu")
check("break_alliance ok", ok_br == true)
check("break_alliance fired hook_dip_betray", #st.emergent_log == before_dip + 3 and st.emergent_log[#st.emergent_log].action_kind == "hook_dip_betray")

-- 3. Live assignments.resolve_turn triggers on_domestic (capped at 2 per turn)
local before_dom = #st.emergent_log
assignments.auto_assign_faction(st, "shu")
local reps = assignments.resolve_turn(st)
check("assignments resolved >= 3 tasks", #reps >= 3, tostring(#reps))
local dom_hooks = #st.emergent_log - before_dom
check("domestic hooks capped at 2 per turn", dom_hooks == 2, tostring(dom_hooks))
check("domestic hook kind is hook_dom_*", st.emergent_log[#st.emergent_log].action_kind:find("^hook_dom_") ~= nil)

-- 4. Emergent log stays bounded (<= 60)
for _ = 1, 80 do
  engine.dialogue_hooks.on_diplomacy(st, st.generals[1], "ally")
end
check("emergent_log capped at 60", #st.emergent_log <= 60, tostring(#st.emergent_log))

-- 5. Strict trait immutability across all live hooks
local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("all 528 generals traits strictly immutable", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P13 hook wiring tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
