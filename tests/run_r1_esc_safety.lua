-- tests/run_r1_esc_safety.lua — R1-1: ESC / q must NEVER quit the game from any screen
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

local function fresh_ctx(mode)
  local ctx = input.new_ctx({ engine = engine, skip_start = true })
  ctx.mode = mode
  ctx.running = true
  ctx.battle = nil
  return ctx
end

-- 1. Map ESC -> settings (pause menu), running stays true
local c_map = fresh_ctx("map")
input.on_key(c_map, "Escape")
check("map ESC keeps running=true", c_map.running == true)
check("map ESC opens settings pause menu", c_map.mode == "settings", tostring(c_map.mode))
input.on_key(c_map, "Escape")
check("settings ESC returns to map", c_map.mode == "map" and c_map.running == true, tostring(c_map.mode))

local c_map_q = fresh_ctx("map")
input.on_key(c_map_q, "q")
check("map q keeps running=true", c_map_q.running == true)
check("map q opens settings pause menu", c_map_q.mode == "settings", tostring(c_map_q.mode))

-- 2. Every other screen: ESC & q keep running=true and return cleanly
local modes_to_map = {
  "detail", "relations", "bio", "policy", "log", "hub",
  "family_screen", "inst_screen", "missions_screen", "estates_screen",
  "diplo_screen", "war_screen", "notif_feed", "settings", "end_confirm", "help",
}
for _, m in ipairs(modes_to_map) do
  local c = fresh_ctx(m)
  input.on_key(c, "Escape")
  check(m .. " ESC keeps running=true", c.running == true)
  check(m .. " ESC returns to map", c.mode == "map", tostring(c.mode))
end

-- 3. Officer card ESC returns to detail
local c_oc = fresh_ctx("officer_card")
input.on_key(c_oc, "Escape")
check("officer_card ESC keeps running=true and returns to detail",
  c_oc.running == true and c_oc.mode == "detail", tostring(c_oc.mode))

-- 4. Start menu / scenario / faction / load / gameover ESC & q never quit
local c_s = input.new_ctx({ engine = engine })
c_s.mode = "start"; c_s.start_step = "menu"
input.on_key(c_s, "Escape")
check("start menu ESC keeps running=true", c_s.running == true and c_s.mode == "start")
input.on_key(c_s, "q")
check("start menu q keeps running=true", c_s.running == true)

c_s.start_step = "scenario"
input.on_key(c_s, "Escape")
check("start scenario ESC -> menu, running=true", c_s.running == true and c_s.start_step == "menu")

c_s.start_step = "faction"
input.on_key(c_s, "Escape")
check("start faction ESC -> scenario, running=true", c_s.running == true and c_s.start_step == "scenario")

c_s.mode = "load"
input.on_key(c_s, "Escape")
check("load ESC -> start/menu, running=true", c_s.running == true and c_s.mode == "start")

c_s.mode = "gameover"
input.on_key(c_s, "Escape")
check("gameover ESC -> start/menu, running=true", c_s.running == true and c_s.mode == "start")

print(string.format("ROTTK-1 R1-1 ESC safety tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
