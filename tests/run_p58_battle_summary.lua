-- tests/run_p58_battle_summary.lua — P58 Battle Summary, Post-Combat Cleanup & Casualty Audit (64th Suite)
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
local input = require("src.input")
local tactics = engine.tactics
local pers = engine.personality

local function pick_border(ctx)
  local pcs = input.player_cities(ctx)
  for i = 1, #pcs do
    ctx.sel = i
    local tgts = input.attack_targets(ctx)
    if #tgts > 0 then
      pcs[i].troops = math.max(pcs[i].troops or 0, 12000)
      pcs[i].acted = false
      return pcs[i], tgts[1]
    end
  end
  return nil, nil
end

local function check_no_nil_logs(st, start_idx, label)
  local bad = 0
  for i = start_idx + 1, #(st.logs or {}) do
    local ln = tostring(st.logs[i] or "")
    if ln == "" or ln:find("%bnil%b") or ln:find(" nil ", 1, true) or ln:find("(nil)", 1, true) then
      bad = bad + 1
    end
  end
  check(label .. " zero nil/empty battle log lines", bad == 0, tostring(bad))
end

local function check_troops_valid(st, label)
  local bad = 0
  for _, c in ipairs(st.cities) do
    if not is_finite(c.troops) or c.troops < 0 then bad = bad + 1 end
  end
  check(label .. " all city troops finite & >= 0", bad == 0, tostring(bad))
end

-- 1. Auto-battle victory (capture) & defeat cleanup
local ctx_a = input.new_ctx({ engine = engine, skip_start = true, seed = 5801, scenario = "s190" })
local snap = {}
for i, g in ipairs(ctx_a.st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end
local pc, tc = pick_border(ctx_a)
check("found border city for auto-battle", pc ~= nil and tc ~= nil)
tc.troops = 50
tc.defense = 1
local log0 = #(ctx_a.st.logs or {})
input.on_key(ctx_a, "6", {}, true)
input.on_key(ctx_a, "a", {}, true)
check("auto-battle capture clears ctx.battle & returns to map",
  ctx_a.mode == "map" and ctx_a.battle == nil and ctx_a.st.battle == nil)
check_troops_valid(ctx_a.st, "auto-battle capture")
check_no_nil_logs(ctx_a.st, log0, "auto-battle capture")

-- 2. Auto-battle against officerless empty city (post-battle hook safety)
local ctx_e = engine.new({ player_faction = "shu", seed = 5802, scenario = "s190" })
local pc_e, tc_e = nil, nil
for _, c in ipairs(engine.state.faction_cities(ctx_e, "shu")) do
  for _, nb in ipairs(engine.state.neighbors(ctx_e, c.id)) do
    if nb.faction_id ~= "shu" then pc_e = c; tc_e = nb; break end
  end
  if tc_e then break end
end
if pc_e and tc_e then
  pc_e.troops = 10000
  pc_e.acted = false
  tc_e.troops = 0
  tc_e.defense = 0
  for _, g in ipairs(ctx_e.generals) do
    if g.city_id == tc_e.id then g.city_id = nil end
  end
  local log_e0 = #(ctx_e.logs or {})
  local ok_e, rep_e = pcall(engine.attack, ctx_e, pc_e.id, tc_e.id, 4000)
  check("auto-battle vs officerless empty city succeeds safely",
    ok_e == true and rep_e ~= nil, tostring(rep_e))
  check_troops_valid(ctx_e, "officerless capture")
  check_no_nil_logs(ctx_e, log_e0, "officerless capture")
end

-- 3. Manual tactical combat: retreat, victory, and defeat cleanup
local ctx_t = input.new_ctx({ engine = engine, skip_start = true, seed = 5803, scenario = "s190" })
local pct, tct = pick_border(ctx_t)
check("found border city for tactical retreat", pct ~= nil and tct ~= nil)
local log_t0 = #(ctx_t.st.logs or {})
input.on_key(ctx_t, "6", {}, true)
input.on_key(ctx_t, "Enter", {}, true)
check("entered manual battle", ctx_t.mode == "battle" and ctx_t.battle ~= nil)
input.on_key(ctx_t, "Escape", {}, true)
check("retreat clears ctx.battle & st.battle & unlocks map",
  ctx_t.mode == "map" and ctx_t.battle == nil and ctx_t.st.battle == nil)
check_troops_valid(ctx_t.st, "tactical retreat")
check_no_nil_logs(ctx_t.st, log_t0, "tactical retreat")

-- Tactical victory
local ctx_v = input.new_ctx({ engine = engine, skip_start = true, seed = 5804, scenario = "s190" })
local pcv = pick_border(ctx_v)
check("found border city for tactical victory", pcv ~= nil)
local log_v0 = #(ctx_v.st.logs or {})
input.on_key(ctx_v, "6", {}, true)
input.on_key(ctx_v, "Enter", {}, true)
local b = ctx_v.battle
local defs = tactics.side_units(b, "defender")
for i = 2, #defs do defs[i].hp = 0 end
local u1 = tactics.side_units(b, "attacker")[1]
defs[1].hp = 1
defs[1].x = u1.x + 1
defs[1].y = u1.y
u1.acted = false
ctx_v.battle_unit = u1.id
input.on_key(ctx_v, "Enter", {}, true)
check("tactical victory clears ctx.battle & st.battle & returns to map",
  ctx_v.mode == "map" and ctx_v.battle == nil and ctx_v.st.battle == nil)
check_troops_valid(ctx_v.st, "tactical victory")
check_no_nil_logs(ctx_v.st, log_v0, "tactical victory")

-- 4. Traits strictly read-only
local mutated = 0
for i, g in ipairs(ctx_a.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P58 battle summary & cleanup tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
