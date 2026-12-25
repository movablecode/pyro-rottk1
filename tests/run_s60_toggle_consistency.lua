-- tests/run_s60_toggle_consistency.lua — S60 verify ALL 10 scene art paths honor st.settings.scene_art = false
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

local scene_loads, sprites, texts, scene_handles = {}, {}, {}, {}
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
  for i = #scene_loads, 1, -1 do scene_loads[i] = nil end
  for i = #sprites, 1, -1 do sprites[i] = nil end
  for i = #texts, 1, -1 do texts[i] = nil end
end

local r = Render.new({ game = g, engine = engine, asset_root = "." })
r:init_assets()

local st = {
  year = 208, month = 11, player_faction = "shu",
  settings = { scene_art = false },
  seen_scenes = {},
  scene_milestones = {},
  logs = {},
  factions = {
    { id = "shu", name = "유비", ruler_name = "유비" },
    { id = "wei", name = "조조", ruler_name = "조조" },
  },
  cities = {
    { id = "c1", name = "하구", faction_id = "shu", troops = 4000, x = 0.4, y = 0.5, neighbors = { "c2" } },
    { id = "c2", name = "적벽", faction_id = "wei", troops = 5000, x = 0.6, y = 0.5, neighbors = { "c1" } },
  },
  generals = {},
}

-- 1. Dialogue modal
reset()
r:render_dialogue(g, {
  st = st,
  dialogue = { id = "nov_oath_peach_garden", index = 1, speaker = { name = "유비" }, lines = { { speaker = "유비", text = "a" } } },
})
check(#scene_loads == 0 and #sprites == 0 and st.seen_scenes["peach_oath"] == true,
  "1. dialogue modal: 0 PNG loads + unlocks peach_oath")

-- 2. Event stage (2x)
reset()
r:render_dialogue(g, {
  st = st, event_stage = true,
  dialogue = { id = "nov_yellow_turban", index = 1, speaker = { name = "유비" }, lines = { { speaker = "유비", text = "b" } } },
})
check(#scene_loads == 0 and #sprites == 0 and st.seen_scenes["yellow_turbans"] == true,
  "2. event stage: 0 PNG loads + unlocks yellow_turbans")

-- 3. Gallery list (unlocked entry shows silhouette)
reset()
r:render({ mode = "gallery", st = st, gallery_cat = "all", gallery_idx = 1 })
st.seen_scenes[sa.list_keys()[1]] = true
reset()
r:render({ mode = "gallery", st = st, gallery_cat = "all", gallery_idx = 1 })
check(#scene_loads == 0 and #sprites == 0 and has_text("삽화 표시 꺼짐"),
  "3. gallery list: 0 PNG loads + shows silhouette notice")

-- 4. Gallery detail view (BUG FIXED in S60!)
reset()
r:render({ mode = "gallery", st = st, gallery_cat = "all", gallery_idx = 1, gallery_detail = true })
check(#scene_loads == 0 and #sprites == 0 and has_text("삽화 표시 꺼짐"),
  "4. gallery detail view: 0 PNG loads + shows silhouette notice")

-- 5. Battle debrief
reset()
r:render({
  mode = "battle", st = st,
  battle = { w = 12, h = 8, units = {}, turn = 1, side = "attacker" },
  battle_debrief = { id = "nov_sishui_pass" },
})
check(#scene_loads == 0 and #sprites == 0 and st.seen_scenes["lv_bu_fight"] == true,
  "5. battle debrief: 0 PNG loads + unlocks lv_bu_fight")

-- 6. Diplomacy (relations)
reset()
r:render({ mode = "relations", st = st, diplomacy_event = { pair_key = el.pair_key("손권", "유비") } })
check(#scene_loads == 0 and #sprites == 0 and st.seen_scenes["marriage_gambit"] == true,
  "6. diplomacy (relations): 0 PNG loads + unlocks marriage_gambit")

-- 7. Trade / policy
reset()
r:render({ mode = "policy", st = st, trade_event = { kind = "domestic", task = "commerce", axis = "social" } })
check(#scene_loads == 0 and #sprites == 0 and st.seen_scenes["lu_su_negotiation"] == true,
  "7. trade/policy: 0 PNG loads + unlocks lu_su_negotiation")

-- 8. Officer bio
reset()
r:render({ mode = "bio", st = st, bio_event = { id = "nov_three_visits", scene_key = "three_visits" } })
check(#scene_loads == 0 and #sprites == 0 and st.seen_scenes["three_visits"] == true,
  "8. officer bio: 0 PNG loads + unlocks three_visits")

-- 9. Officer/city detail modal
reset()
r:render({ mode = "detail", st = st, detail_event = { kind = "emergent", action_kind = "ambition_move" } })
check(#scene_loads == 0 and #sprites == 0 and st.seen_scenes["simayi_coup"] == true,
  "9. detail modal: 0 PNG loads + unlocks simayi_coup")

-- 10. Pre-battle confirmation (attack_select)
reset()
r:render({ mode = "attack_select", st = st, sel = 1, target_idx = 1 })
check(#scene_loads == 0 and #sprites == 0 and st.seen_scenes["chibi_cliffs"] == true,
  "10. pre-battle confirm: 0 PNG loads + unlocks chibi_cliffs")

r:dispose()

print(string.format("ROTTK-1 S60 toggle consistency tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
