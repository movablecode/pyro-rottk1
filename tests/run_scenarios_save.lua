-- tests/run_scenarios_save.lua — Tests for 6 scenarios, engine integration, and NEW/LOAD/save flow (v0.121.2)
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
local input = require("src.input")
local scenarios = require("data.scenarios")
local raw_cities = require("data.cities")
local raw_factions = require("data.factions")

local valid_city = {}
for _, c in ipairs(raw_cities) do valid_city[c.id] = true end
local valid_faction = {}
for _, f in ipairs(raw_factions) do valid_faction[f.id] = true end

-- 1. Scenario data integrity & count >= 6
check("scenarios count >= 6", type(scenarios) == "table" and #scenarios >= 6, tostring(scenarios and #scenarios))
check("engine.scenarios exposed", type(engine.scenarios) == "table" and #engine.scenarios == #scenarios)

local expected_ids = { s184 = 184, s190 = 190, s200 = 200, s208 = 208, s220 = 220, s234 = 234 }
local seen_ids = {}
local fingerprints = {}

for _, sc in ipairs(scenarios) do
  seen_ids[sc.id] = true
  check("scenario has valid year: " .. sc.id, expected_ids[sc.id] == sc.year, tostring(sc.year))
  check("scenario has name & subtitle: " .. sc.id, type(sc.name) == "string" and #sc.name > 0 and type(sc.subtitle) == "string")
  check("scenario default_faction valid: " .. sc.id, valid_faction[sc.default_faction] == true, tostring(sc.default_faction))

  for cid, ov in pairs(sc.cities or {}) do
    check("scenario city valid " .. sc.id .. "." .. cid, valid_city[cid] == true)
    if ov.faction_id ~= nil then
      check("scenario faction valid " .. sc.id .. "." .. cid, valid_faction[ov.faction_id] == true, tostring(ov.faction_id))
    end
  end

  local st = engine.new({ scenario = sc.id, seed = 42 })
  check("engine.new year matches " .. sc.id, st.year == sc.year, tostring(st.year))
  check("engine.new month matches " .. sc.id, st.month == sc.month, tostring(st.month))
  check("engine.new scenario_id matches " .. sc.id, st.scenario_id == sc.id, tostring(st.scenario_id))
  check("engine.new scenario_name matches " .. sc.id, st.scenario_name == sc.name, tostring(st.scenario_name))

  local parts = {}
  for _, c in ipairs(st.cities) do
    parts[#parts + 1] = c.id .. ":" .. tostring(c.faction_id) .. ":" .. tostring(c.troops) .. ":" .. tostring(c.gold)
  end
  local fp = table.concat(parts, "|")
  check("scenario fingerprint unique: " .. sc.id, not fingerprints[fp], "duplicate distribution")
  fingerprints[fp] = sc.id

  -- Advance 3 turns cleanly
  for t = 1, 3 do
    local ok, err = engine.end_turn(st)
    check("scenario " .. sc.id .. " turn " .. t .. " ok", ok == true, tostring(err))
  end
  check("scenario " .. sc.id .. " turn_count == 4", st.turn_count == 4, tostring(st.turn_count))
end

for id in pairs(expected_ids) do
  check("required scenario present: " .. id, seen_ids[id] == true)
end

-- 2. Backward compatibility (no scenario & legacy middle/late)
local st_default = engine.new({ seed = 10 })
check("default engine.new year == 190", st_default.year == 190 and st_default.month == 1)
check("default engine.new player == shu", st_default.player_faction == "shu")

local st_mid = engine.new({ scenario = "middle", seed = 10 })
check("legacy middle resolves to 208", st_mid.year == 208, tostring(st_mid.year))
local st_late = engine.new({ scenario = "late", seed = 10 })
check("legacy late resolves to 220", st_late.year == 220, tostring(st_late.year))

-- 3. In-memory save_io adapter
local store = {}
local save_log = {}
local save_io = {
  list = function()
    local out = {}
    for i = 1, 4 do
      local txt = store[i]
      if txt then
        local st_meta = engine.save.loads(txt)
        out[i] = {
          exists = true,
          label = (i == 4) and "자동저장" or ("슬롯 " .. i),
          year = st_meta and st_meta.year or nil,
          month = st_meta and st_meta.month or nil,
          faction = st_meta and st_meta.player_faction or nil,
        }
      else
        out[i] = {
          exists = false,
          label = (i == 4) and "자동저장" or ("슬롯 " .. i),
        }
      end
    end
    return out
  end,
  save = function(slot, text)
    store[slot] = text
    save_log[#save_log + 1] = slot
    return true
  end,
  load = function(slot)
    if not store[slot] then return nil, "not found" end
    return store[slot], nil
  end,
}

-- 4. NEW -> scenario -> faction -> map flow with start_grace
local ctx = input.new_ctx({ engine = engine, save_io = save_io, seed = 777, no_dialogue = true })
check("initial mode is start", ctx.mode == "start")
check("initial start_step is menu", ctx.start_step == "menu")
check("initial title_idx is 1", ctx.title_idx == 1)

-- Grace blocks early Enter
input.on_frame(ctx, 0.05)
input.on_key(ctx, "Enter", {}, true)
check("grace blocks Enter on menu", ctx.mode == "start" and ctx.start_step == "menu")

-- Advance past grace
input.on_frame(ctx, 0.4)
input.on_key(ctx, "Enter", {}, true)
check("menu Enter -> scenario step", ctx.mode == "start" and ctx.start_step == "scenario")

-- Pick s220 (move down from s190 index 2 -> s200 (3) -> s208 (4) -> s220 (5))
input.on_key(ctx, "ArrowDown", {}, true)
input.on_key(ctx, "ArrowDown", {}, true)
input.on_key(ctx, "ArrowDown", {}, true)
check("scenario_idx moved to 5 (s220)", ctx.scenario_idx == 5, tostring(ctx.scenario_idx))
input.on_key(ctx, "Enter", {}, true)
check("scenario Enter -> faction step", ctx.mode == "start" and ctx.start_step == "faction")

input.on_key(ctx, "Enter", {}, true)
check("faction Enter -> map", ctx.mode == "map" and ctx.st ~= nil)
check("started game is s220 year 220", ctx.st.scenario_id == "s220" and ctx.st.year == 220, tostring(ctx.st.year))

-- 5. Manual save (s key -> slot 1)
input.on_key(ctx, "s", {}, true)
check("manual save wrote slot 1", type(store[1]) == "string" and #store[1] > 100)
check("manual save msg ok", ctx.msg_kind == "ok", tostring(ctx.msg))

-- 6. Autosave every 5 turns (turn_count starts at 1; after 4 end_turns turn_count == 5 -> slot 4 saved!)
for i = 1, 4 do
  input.on_key(ctx, "Space", {}, true)
  -- U1a/U1f: Confirm end-of-turn when idle officers remain, skip war_anim, then dismiss annual/briefing
  if ctx.mode == "end_confirm" then input.on_key(ctx, "Enter", {}, true) end
  if ctx.mode == "war_anim" then input.on_key(ctx, "Enter", {}, true) end
  if ctx.mode == "annual" then input.on_key(ctx, "Enter", {}, true) end
  if ctx.mode == "briefing" then input.on_key(ctx, "Enter", {}, true) end
end
check("turn_count reached 5", ctx.st.turn_count == 5, tostring(ctx.st.turn_count))
check("autosave wrote slot 4", type(store[4]) == "string" and #store[4] > 100)
check("save_slots[4].exists is true", ctx.save_slots[4] and ctx.save_slots[4].exists == true)

-- 7. LOAD flow: empty slot shows "세이브 없음" and stays in load mode
local ctx2 = input.new_ctx({ engine = engine, save_io = save_io, seed = 1 })
input.on_frame(ctx2, 0.5)
input.on_key(ctx2, "ArrowDown", {}, true)
check("title_idx toggled to 2 (LOAD)", ctx2.title_idx == 2)
input.on_key(ctx2, "Enter", {}, true)
check("LOAD entered mode=load", ctx2.mode == "load")

-- Slot 2 is empty
ctx2.save_slot_idx = 2
input.on_key(ctx2, "Enter", {}, true)
check("empty slot stays in load mode", ctx2.mode == "load")
check("empty slot shows 세이브 없음", ctx2.msg == "세이브 없음", tostring(ctx2.msg))

-- Slot 1 exists (manual save at turn 1, year 220)
ctx2.save_slot_idx = 1
input.on_key(ctx2, "Enter", {}, true)
check("slot 1 loaded into map", ctx2.mode == "map" and ctx2.st ~= nil)
check("loaded slot 1 year/turn matches", ctx2.st.year == 220 and ctx2.st.turn_count == 1 and ctx2.st.scenario_id == "s220")

-- Escape from load returns to menu
local ctx3 = input.new_ctx({ engine = engine, save_io = save_io })
input.on_frame(ctx3, 0.5)
input.on_key(ctx3, "ArrowDown", {}, true)
input.on_key(ctx3, "Enter", {}, true)
check("ctx3 in load mode", ctx3.mode == "load")
input.on_key(ctx3, "Escape", {}, true)
check("Escape returns to start/menu", ctx3.mode == "start" and ctx3.start_step == "menu")

print(string.format("ROTTK-1 v0.121.2 scenarios/save tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
