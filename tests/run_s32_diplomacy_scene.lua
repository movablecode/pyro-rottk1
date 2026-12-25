-- tests/run_s32_diplomacy_scene.lua — S32 scene art in diplomacy/trade panels + unlock tracking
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

local Render = require("src.render")
local sa = require("data.scene_art")
local el = require("data.encounter_lines")
local engine = require("engine.init")

local texts = {}
local sprites = {}
local scene_loads = {}
local next_id = 1
local g = {
  clear = function() end, fill = function() end, rect = function() end, line = function() end,
  clip = function() end, blend = function() end, alpha = function() end, present = function() end,
  fill_circle = function() end, circle = function() end,
  tilemap = function() end, draw_tilemap = function() end, load_tilemap = function() return nil end,
  text = function(_, _, s) texts[#texts + 1] = tostring(s or "") end,
  load_sprite = function(path)
    local h = next_id; next_id = next_id + 1
    if path:find("assets/scenes/", 1, true) then
      scene_loads[#scene_loads + 1] = path
    end
    return h, 256, 144
  end,
  free_sprite = function() end,
  sprite = function(h, x, y) sprites[#sprites + 1] = { h = h, x = x, y = y } end,
}
local function has_text(needle)
  for _, t in ipairs(texts) do
    if t:find(needle, 1, true) then return true end
  end
  return false
end
local function reset()
  for i = #texts, 1, -1 do texts[i] = nil end
  for i = #sprites, 1, -1 do sprites[i] = nil end
  for i = #scene_loads, 1, -1 do scene_loads[i] = nil end
end

local r = Render.new({ game = g, engine = engine, asset_root = "." })
r:init_assets()

-- 1. Relations (diplomacy) screen with mapped encounter pair event
reset()
local st1 = { year = 208, month = 9, factions = {}, cities = {}, generals = {}, seen_scenes = {} }
local ctx1 = {
  mode = "relations",
  st = st1,
  diplomacy_event = { pair_key = el.pair_key("손권", "유비") },
}
r:render(ctx1)
check(#sprites == 1 and #scene_loads == 1, "relations screen draws and lazy-loads 1 diplomacy scene")
check(has_text("[외교 회고]"), "relations screen shows '[외교 회고]' badge")
check(has_text(sa.TITLES["marriage_gambit"]), "relations screen shows Korean title")
check(st1.seen_scenes["marriage_gambit"] == true, "relations screen unlocks seen_scenes['marriage_gambit']")

-- Re-rendering same scene hits cache (0 extra loads)
reset()
r:render(ctx1)
check(#scene_loads == 0 and #sprites == 1, "repeated diplomacy scene render uses lazy cache")

-- 2. Policy (trade/economy) screen with mapped domestic/trade event
reset()
local st2 = { year = 212, month = 3, factions = {}, cities = {}, generals = {}, seen_scenes = {} }
local ctx2 = {
  mode = "policy",
  st = st2,
  trade_event = { kind = "domestic", task = "commerce", axis = "social" },
}
r:render(ctx2)
check(#sprites == 1 and #scene_loads == 1, "policy screen draws and lazy-loads 1 trade scene")
check(has_text("[교역·외교]"), "policy screen shows '[교역·외교]' badge")
check(st2.seen_scenes["lu_su_negotiation"] == true, "policy screen unlocks seen_scenes['lu_su_negotiation']")

-- 3. Unmapped events silently fall back on both screens
reset()
local st3 = { year = 215, month = 1, factions = {}, cities = {}, generals = {}, seen_scenes = {} }
r:render({ mode = "relations", st = st3, diplomacy_event = { id = "unmapped_dip_xyz" } })
r:render({ mode = "policy", st = st3, trade_event = { id = "unmapped_trd_xyz" } })
check(#scene_loads == 0 and #sprites == 0, "unmapped diplomacy/trade events load 0 scene PNGs")
check(next(st3.seen_scenes) == nil, "unmapped diplomacy/trade events do not unlock seen_scenes")

r:dispose()

print(string.format("ROTTK-1 S32 diplomacy/trade scene tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
