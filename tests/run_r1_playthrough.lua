-- tests/run_r1_playthrough.lua — R1-5: Playable 12-turn walkthrough via input.on_key / on_mouse
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local input = require("src.input")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

local ctx = input.new_ctx({ engine = engine, skip_start = true })
check("new game starts on map with running=true", ctx.running == true and ctx.mode == "map", tostring(ctx.mode))
local start_turn = ctx.st.turn_count or 1

-- Helper: clear any modal that opens after end_turn (war_anim/dialogue/annual/briefing/end_confirm)
local function advance_to_map(max_steps)
  for _ = 1, (max_steps or 12) do
    if ctx.mode == "map" then return true end
    if ctx.mode == "end_confirm" then
      input.on_key(ctx, "Enter")
    elseif ctx.mode == "war_anim" then
      input.on_key(ctx, "Space")
    elseif ctx.mode == "briefing" or ctx.mode == "annual" then
      input.on_key(ctx, "Enter")
    elseif ctx.mode == "dialogue" then
      local dlg = ctx.st and ctx.st.active_dialogue
      if dlg and dlg.choices and #dlg.choices > 0 then
        input.on_key(ctx, "1")
      else
        input.on_key(ctx, "Enter")
      end
    elseif ctx.mode == "gameover" then
      return true
    else
      input.on_key(ctx, "Escape")
    end
  end
  return ctx.mode == "map"
end

-- Play 12 full turns via keyboard inputs only
local domestic_keys = { "1", "2", "3", "4", "5" }
for t = 1, 12 do
  local ok_t, err_t = pcall(function()
    -- Check ESC safety from map -> settings -> map
    input.on_key(ctx, "Escape")
    check("turn " .. t .. " map ESC safe (opens settings)", ctx.running == true and ctx.mode == "settings")
    input.on_key(ctx, "Escape")
    check("turn " .. t .. " settings ESC returns to map", ctx.running == true and ctx.mode == "map")

    -- Perform a domestic command (cycle 1..5)
    local dk = domestic_keys[((t - 1) % #domestic_keys) + 1]
    input.on_key(ctx, dk)
    check("turn " .. t .. " domestic key " .. dk .. " keeps running=true", ctx.running == true)
    if ctx.mode == "dialogue" then input.on_key(ctx, "Enter") end

    -- On turn 1, also visit officer roster (Enter) -> officer card (c) -> back (Esc) -> back (Esc)
    if t == 1 then
      input.on_key(ctx, "Enter")
      check("turn 1 Enter opens detail roster", ctx.mode == "detail", tostring(ctx.mode))
      input.on_key(ctx, "c")
      check("turn 1 c opens officer_card", ctx.mode == "officer_card", tostring(ctx.mode))
      input.on_key(ctx, "Escape")
      check("turn 1 officer_card ESC returns to detail", ctx.mode == "detail", tostring(ctx.mode))
      input.on_key(ctx, "Escape")
      check("turn 1 detail ESC returns to map", ctx.mode == "map", tostring(ctx.mode))
    end

    -- On turn 3, attempt an attack selection (6) -> cancel (Esc)
    if t == 3 then
      input.on_key(ctx, "6")
      check("turn 3 key 6 responds safely", ctx.running == true)
      if ctx.mode ~= "map" then
        input.on_key(ctx, "Escape")
        check("turn 3 attack cancel returns to map", ctx.mode == "map" and ctx.running == true, tostring(ctx.mode))
      end
    end

    -- End turn with Space and step through confirm/briefing/annual/events
    input.on_key(ctx, "Space")
    local back = advance_to_map(12)
    check("turn " .. t .. " ends & returns to map", back and ctx.running == true, tostring(ctx.mode))
  end)
  if not ok_t then
    check("turn " .. t .. " error-free", false, err_t)
    break
  end
end

check("12 full turns elapsed", (ctx.st.turn_count or 1) >= start_turn + 12,
  tostring(start_turn) .. " -> " .. tostring(ctx.st.turn_count))
check("annual settlement occurred by turn 12", (ctx.st.year or 190) >= 191, tostring(ctx.st.year))
check("still running=true at end of playthrough", ctx.running == true)

print(string.format("ROTTK-1 R1-5 12-turn playthrough tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
