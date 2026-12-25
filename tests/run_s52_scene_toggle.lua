-- tests/run_s52_scene_toggle.lua — S52 persisted '삽화 표시' on/off toggle tests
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

local save = require("engine.save")
local input = require("src.input")
local Render = require("src.render")
local sa = require("data.scene_art")
local engine = require("engine.init")

-- 1. Old save without settings defaults scene_art = true
local old_st, old_err = save.loads('return { seed = 1, year = 190, month = 1, factions = {}, cities = {}, generals = {} }\n')
check(old_st ~= nil and not old_err, "old save without settings loads cleanly")
check(type(old_st.settings) == "table" and old_st.settings.scene_art == true,
  "old save defaults settings.scene_art to true")

-- 2. Toggle persists through save/load round-trip
local ctx = input.new_ctx({ skip_start = true })
ctx.st = old_st
ctx.mode = "gallery"
input.on_key(ctx, "v", {}, true)
check(ctx.st.settings.scene_art == false, "'v' toggles settings.scene_art off")

local dumped = save.dumps(ctx.st)
local reloaded, r_err = save.loads(dumped)
check(reloaded ~= nil and not r_err and reloaded.settings.scene_art == false,
  "settings.scene_art = false survives save/load round-trip")

-- 3. When OFF: dialogue falls back to portraits (0 scene PNG loads) BUT unlock tracking STILL works
local texts, sprites, scene_loads = {}, {}, {}
local g = {
  clear = function() end, fill = function() end, rect = function() end, line = function() end,
  clip = function() end, blend = function() end, alpha = function() end, present = function() end,
  fill_circle = function() end, circle = function() end,
  tilemap = function() end, draw_tilemap = function() end, load_tilemap = function() return nil end,
  text = function(_, _, s) texts[#texts + 1] = tostring(s or "") end,
  load_sprite = function(path)
    if path:find("assets/scenes/", 1, true) then scene_loads[#scene_loads + 1] = path end
    return "H_S52", 256, 144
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

reset()
ctx.st = reloaded
ctx.dialogue = {
  id = "nov_oath_peach_garden",
  index = 1,
  speaker = { name = "유비" },
  lines = { { speaker = "유비", text = "의형제를 맺읍시다." } },
}
r:render_dialogue(g, ctx)
check(#scene_loads == 0, "dialogue loads 0 scene PNGs when scene_art is OFF")
check(ctx.st.seen_scenes["peach_oath"] == true, "unlock tracking STILL records peach_oath when OFF")

-- 4. Overlay path (battle debrief) also skips PNG load when OFF, still records unlock
reset()
r:render({
  mode = "battle",
  st = ctx.st,
  battle = { w = 12, h = 8, units = {}, turn = 1, side = "attacker" },
  battle_debrief = { id = "nov_sishui_pass" },
})
check(#scene_loads == 0, "battle overlay loads 0 scene PNGs when scene_art is OFF")
check(ctx.st.seen_scenes["lv_bu_fight"] == true, "battle overlay STILL unlocks lv_bu_fight when OFF")

-- 5. Gallery shows silhouette + '삽화 표시 꺼짐' for unlocked entry when OFF (0 PNG loads)
reset()
local keys = sa.list_keys()
ctx.st.seen_scenes[keys[1]] = true
ctx.mode = "gallery"
ctx.gallery_cat = "all"
ctx.gallery_idx = 1
r:render(ctx)
check(#scene_loads == 0, "gallery loads 0 scene PNGs when scene_art is OFF")
check(has_text("삽화 표시 꺼짐"), "gallery shows '삽화 표시 꺼짐' silhouette label when OFF")
check(has_text("[V]삽화:OFF"), "gallery footer shows [V]삽화:OFF")

-- 6. Toggle back ON -> gallery loads PNG normally
reset()
input.on_key(ctx, "v", {}, true)
check(ctx.st.settings.scene_art == true, "'v' toggles settings.scene_art back ON")
r:render(ctx)
check(#scene_loads == 1 and has_text("[V]삽화:ON"), "gallery resumes loading PNG when toggled back ON")

r:dispose()

print(string.format("ROTTK-1 S52 scene toggle tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
