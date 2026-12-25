-- tests/run_s31_battle_scene.lua — S31 scene art in battle/debrief screens + unlock persistence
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

-- 1. Mapped post-battle historical debrief (ctx.battle_debrief)
reset()
local st1 = { year = 190, month = 5, seen_scenes = {}, scene_milestones = {}, logs = {} }
local ctx1 = {
  mode = "battle",
  st = st1,
  battle = { w = 12, h = 8, units = {}, turn = 3, side = "attacker" },
  battle_debrief = { id = "nov_sishui_pass" },
}
r:render(ctx1)
check(#sprites == 1, "battle debrief draws 1 scene illustration")
check(has_text("[전후 회고]"), "battle debrief displays '[전후 회고]' header")
check(has_text(sa.TITLES["lv_bu_fight"]), "battle debrief displays Korean scene title")
check(st1.seen_scenes["lv_bu_fight"] == true, "battle debrief unlocks seen_scenes['lv_bu_fight']")

-- 2. Mapped post-battle encounter pair event (b.result_event) + milestone 25 check
reset()
local st2 = { year = 208, month = 11, seen_scenes = {}, scene_milestones = {}, logs = {} }
local all_keys = sa.list_keys()
local added = 0
for _, k in ipairs(all_keys) do
  if k ~= "chibi_cliffs" and added < 24 then
    st2.seen_scenes[k] = true
    added = added + 1
  end
end
local ctx2 = {
  mode = "battle",
  st = st2,
  battle = {
    w = 12, h = 8, units = {}, turn = 5, side = "attacker",
    result_event = { pair_key = el.pair_key("유비", "조조") },
  },
}
r:render(ctx2)
check(st2.seen_scenes["chibi_cliffs"] == true, "battle result_event unlocks seen_scenes['chibi_cliffs']")
check(ctx2.msg == "삽화 도감 25/100 해금!" and st2.scene_milestones[25] == true,
  "battle debrief triggers S29 milestone 25 notice")

-- 3. Unmapped debrief falls back silently (0 scene loads, normal battle view)
reset()
local st3 = { year = 191, month = 1, seen_scenes = {} }
local ctx3 = {
  mode = "battle",
  st = st3,
  battle = { w = 12, h = 8, units = {}, turn = 1, side = "attacker" },
  battle_debrief = { id = "unmapped_battle_event_xyz" },
}
r:render(ctx3)
check(#scene_loads == 0 and #sprites == 0, "unmapped battle debrief loads 0 scene PNGs")
check(next(st3.seen_scenes) == nil, "unmapped battle debrief does not unlock seen_scenes")
check(has_text("전술 전투"), "normal battle view still renders on fallback")

r:dispose()

print(string.format("ROTTK-1 S31 battle scene tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
