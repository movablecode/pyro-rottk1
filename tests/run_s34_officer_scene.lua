-- tests/run_s34_officer_scene.lua — S34 scene art in officer bio & detail/personnel screens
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
local engine = require("engine.init")

local texts = {}
local sprites = {}
local scene_loads = {}
local scene_handles = {}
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
      scene_handles[h] = true
    end
    return h, 256, 144
  end,
  free_sprite = function() end,
  sprite = function(h, x, y)
    if scene_handles[h] then
      sprites[#sprites + 1] = { h = h, x = x, y = y }
    end
  end,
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

-- 1. Officer bio screen with mapped historical event
reset()
local st1 = { year = 207, month = 12, factions = {}, cities = {}, generals = {}, seen_scenes = {} }
local ctx1 = {
  mode = "bio",
  st = st1,
  bio_event = { id = "nov_three_visits", scene_key = "three_visits" },
}
r:render(ctx1)
check(#sprites == 1 and #scene_loads == 1, "bio screen draws and lazy-loads 1 scene illustration")
check(has_text("[인물 일화]"), "bio screen shows '[인물 일화]' badge")
check(has_text(sa.TITLES["three_visits"]), "bio screen shows Korean title")
check(st1.seen_scenes["three_visits"] == true, "bio screen unlocks seen_scenes['three_visits']")

-- Re-render hits lazy cache
reset()
r:render(ctx1)
check(#scene_loads == 0 and #sprites == 1, "repeated bio event render uses lazy cache")

-- 2. City/officer detail modal with mapped personnel/emergent event
reset()
local st2 = { year = 219, month = 8, factions = {}, cities = {}, generals = {}, seen_scenes = {} }
local ctx2 = {
  mode = "detail",
  st = st2,
  detail_event = { kind = "emergent", action_kind = "oath_pledge" },
}
r:render(ctx2)
check(#sprites == 1 and #scene_loads == 1, "detail modal draws and lazy-loads 1 scene illustration")
check(has_text("[인사 회고]"), "detail modal shows '[인사 회고]' badge")
check(st2.seen_scenes["peach_oath"] == true, "detail modal unlocks seen_scenes['peach_oath']")

-- 3. Unmapped events keep silent fallback on both screens
reset()
local st3 = { year = 220, month = 1, factions = {}, cities = {}, generals = {}, seen_scenes = {} }
r:render({ mode = "bio", st = st3, bio_event = { id = "unmapped_bio_xyz" } })
r:render({ mode = "detail", st = st3, detail_event = { id = "unmapped_det_xyz" } })
check(#scene_loads == 0 and #sprites == 0, "unmapped bio/detail events load 0 scene PNGs")
check(next(st3.seen_scenes) == nil, "unmapped bio/detail events do not unlock seen_scenes")

r:dispose()

print(string.format("ROTTK-1 S34 officer/detail scene tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
