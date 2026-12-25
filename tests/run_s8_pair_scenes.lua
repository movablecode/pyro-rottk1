-- tests/run_s8_pair_scenes.lua — S8 encounter pair scene art tests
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

local function file_exists(path)
  local f = io.open(path, "rb")
  if f then f:close(); return true end
  return false
end

local sa = require("data.scene_art")
local el = require("data.encounter_lines")

-- 1. PAIR_SCENES table checks
check(type(sa.PAIR_SCENES) == "table", "M.PAIR_SCENES table exists")
local count = 0
local bad_pair_keys = {}
local missing_pngs = {}
for pk, skey in pairs(sa.PAIR_SCENES) do
  count = count + 1
  if not el.PAIRS[pk] then
    bad_pair_keys[#bad_pair_keys + 1] = pk
  end
  if type(skey) ~= "string" or not file_exists("assets/scenes/" .. skey .. ".png") then
    missing_pngs[#missing_pngs + 1] = tostring(pk) .. "->" .. tostring(skey)
  end
end
check(count >= 30, "M.PAIR_SCENES has at least 30 mappings (got " .. tostring(count) .. ")")
check(#bad_pair_keys == 0, "all M.PAIR_SCENES keys exist in data.encounter_lines.PAIRS (" .. table.concat(bad_pair_keys, ",") .. ")")
check(#missing_pngs == 0, "all M.PAIR_SCENES targets exist in assets/scenes/ (" .. table.concat(missing_pngs, ",") .. ")")

-- 2. Lookup precedence: event_id > pair_key > nil
check(sa.lookup("nov_oath_peach_garden", el.pair_key("유비", "조조")) == "peach_oath", "event_id takes precedence over pair_key")
check(sa.lookup("enc_unknown_1", el.pair_key("제갈량", "사마의")) == "empty_strategy", "pair_key fallback resolves M.PAIR_SCENES")
check(sa.lookup("enc_unknown_2", el.pair_key("사마의", "제갈량")) == "empty_strategy", "pair_key order-insensitive lookup works")
check(sa.lookup("enc_unknown_3", "존재안함|아무개") == nil, "unknown event_id and pair_key returns nil")

-- 3. Render integration & seen_scenes recording
local Render = require("src.render")
local function make_mock_game()
  local scene_loads = {}
  local sprites = {}
  local next_id = 1
  local g = {
    clear = function() end,
    fill = function() end,
    rect = function() end,
    line = function() end,
    clip = function() end,
    blend = function() end,
    alpha = function() end,
    present = function() end,
    text = function() end,
    load_sprite = function(path)
      local h = next_id; next_id = next_id + 1
      if path:find("assets/scenes/", 1, true) then
        scene_loads[#scene_loads + 1] = path
      end
      return h, 256, 144
    end,
    free_sprite = function() end,
    sprite = function(h, x, y)
      sprites[#sprites + 1] = { id = h, x = x, y = y }
    end,
  }
  return g, scene_loads, sprites
end

local g, scene_loads, sprites = make_mock_game()
local r = Render.new({ game = g, asset_root = "." })

-- Explicit pair_key
local st1 = { seen_scenes = {} }
r:render_dialogue(g, {
  st = st1,
  dialogue = {
    id = "enc_test_1",
    pair_key = el.pair_key("관우", "조조"),
    title = "화용도의 조우",
    speaker = { name = "관우" },
    listener = { name = "조조" },
    lines = { { speaker = "관우", text = "승상, 여기서 뵙는군요." } },
  },
})
check(st1.seen_scenes["huarong_trail"] == true, "explicit pair_key unlocks seen_scenes['huarong_trail']")
check(#scene_loads == 1 and scene_loads[1]:find("huarong_trail.png", 1, true) ~= nil, "explicit pair_key loads huarong_trail.png")

-- Derived pair_key (reverse order speaker/listener)
for i = #scene_loads, 1, -1 do scene_loads[i] = nil end
local st2 = { seen_scenes = {} }
r:render_dialogue(g, {
  st = st2,
  dialogue = {
    id = "enc_test_2",
    title = "적벽의 논쟁",
    speaker = { name = "주유" },
    listener = { name = "제갈량" },
    lines = { { speaker = "주유", text = "화공에는 동남풍이 필요하오." } },
  },
})
check(st2.seen_scenes["change_fire"] == true, "derived pair_key unlocks seen_scenes['change_fire']")
check(#scene_loads == 1 and scene_loads[1]:find("change_fire.png", 1, true) ~= nil, "derived pair_key loads change_fire.png")

-- Unmapped encounter keeps silent 2-portrait fallback
for i = #scene_loads, 1, -1 do scene_loads[i] = nil end
for i = #sprites, 1, -1 do sprites[i] = nil end
local st3 = { seen_scenes = {} }
r:render_dialogue(g, {
  st = st3,
  dialogue = {
    id = "enc_unmapped_xyz",
    title = "평범한 조우",
    speaker = { name = "없는장수A" },
    listener = { name = "없는장수B" },
    lines = { { speaker = "없는장수A", text = "안녕하세요." } },
  },
})
check(next(st3.seen_scenes) == nil, "unmapped encounter does not add to seen_scenes")
check(#scene_loads == 0, "unmapped encounter loads 0 scene PNGs (falls back to 2 portraits)")

r:dispose()

print(string.format("ROTTK-1 S8 pair scene tests: %d passed, %d failed (pair_scenes=%d)", pass, fail, count))
if fail > 0 then os.exit(1) end
