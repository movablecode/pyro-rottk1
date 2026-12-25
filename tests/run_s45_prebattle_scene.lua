-- tests/run_s45_prebattle_scene.lua — S45 scene art on pre-battle confirmation screen (attack_select)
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

-- Base minimal campaign state with adjacent enemy city
local function make_state(atk_name, def_name, extra_target)
  local tgt = { id = "c2", name = "적벽", faction_id = "wei", troops = 5000, x = 0.6, y = 0.5, neighbors = { "c1" } }
  if extra_target then
    for k, v in pairs(extra_target) do tgt[k] = v end
  end
  return {
    year = 208, month = 11, player_faction = "shu",
    factions = {
      { id = "shu", name = atk_name or "유비", ruler_name = atk_name or "유비" },
      { id = "wei", name = def_name or "조조", ruler_name = def_name or "조조" },
    },
    cities = {
      { id = "c1", name = "하구", faction_id = "shu", troops = 4000, x = 0.4, y = 0.5, neighbors = { "c2" } },
      tgt,
    },
    generals = {},
    seen_scenes = {},
  }
end

-- 1. Auto-matched faction leader pair (유비 vs 조조 -> chibi_cliffs)
reset()
local st1 = make_state("유비", "조조")
local ctx1 = { mode = "attack_select", st = st1, sel = 1, target_idx = 1 }
r:render(ctx1)
check(#sprites == 1 and #scene_loads == 1, "pre-battle auto-matches and lazy-loads faction pair scene")
check(has_text("[출진 전야]"), "pre-battle displays '[출진 전야]' badge")
check(has_text(sa.TITLES["chibi_cliffs"]), "pre-battle displays Korean title for chibi_cliffs")
check(st1.seen_scenes["chibi_cliffs"] == true, "pre-battle unlocks seen_scenes['chibi_cliffs']")

-- Re-render hits lazy cache
reset()
r:render(ctx1)
check(#scene_loads == 0 and #sprites == 1, "repeated pre-battle render hits lazy cache")

-- 2. Explicit ctx.prebattle_event overrides auto-match
reset()
local st2 = make_state("무명A", "무명B")
local ctx2 = {
  mode = "attack_select", st = st2, sel = 1, target_idx = 1,
  prebattle_event = { id = "nov_sishui_pass" },
}
r:render(ctx2)
check(#sprites == 1 and st2.seen_scenes["lv_bu_fight"] == true, "explicit prebattle_event renders & unlocks lv_bu_fight")

-- 3. Unmapped factions with no event silently fall back (0 scene loads)
reset()
local st3 = make_state("무명A", "무명B")
local ctx3 = { mode = "attack_select", st = st3, sel = 1, target_idx = 1 }
r:render(ctx3)
check(#scene_loads == 0 and #sprites == 0, "unmapped pre-battle loads 0 scene PNGs")
check(next(st3.seen_scenes) == nil, "unmapped pre-battle does not unlock seen_scenes")
check(has_text("출진 대상:"), "normal pre-battle bar still renders on fallback")

r:dispose()

print(string.format("ROTTK-1 S45 pre-battle scene tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
