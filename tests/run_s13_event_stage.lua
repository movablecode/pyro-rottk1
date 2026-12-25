-- tests/run_s13_event_stage.lua — S13 dedicated big-screen event stage tests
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
local input = require("src.input")
local sa = require("data.scene_art")

local function make_mock_game()
  local sprites = {}
  local texts = {}
  local scene_loads = 0
  local g = {
    clear = function() end,
    fill = function() end,
    rect = function() end,
    line = function() end,
    clip = function() end,
    blend = function() end,
    alpha = function() end,
    present = function() end,
    text = function(x, y, s)
      texts[#texts + 1] = { x = x, y = y, s = tostring(s or "") }
    end,
    load_sprite = function(path)
      if path:find("assets/scenes/", 1, true) then
        scene_loads = scene_loads + 1
      end
      return "HANDLE_STAGE", 256, 144
    end,
    free_sprite = function() end,
    sprite = function(h, x, y, opts)
      sprites[#sprites + 1] = { h = h, x = x, y = y, scale = opts and opts.scale or 1 }
    end,
  }
  local function has_text(needle)
    for _, t in ipairs(texts) do
      if t.s:find(needle, 1, true) then return true end
    end
    return false
  end
  return g, sprites, texts, has_text, function() return scene_loads end
end

-- 1. Big-screen stage rendering via ctx.event_stage = true
local g, sprites, texts, has_text, get_loads = make_mock_game()
local r = Render.new({ game = g, asset_root = "." })
local st = { year = 184, seen_scenes = {} }

r:render_dialogue(g, {
  st = st,
  event_stage = true,
  dialogue = {
    id = "nov_oath_peach_garden",
    is_novel = true,
    title = "도원결의",
    index = 1,
    speaker = { name = "유비" },
    listener = { name = "관우" },
    lines = {
      { speaker = "유비", text = "비록 다른 날에 태어났으나" },
      { speaker = "관우", text = "한날한시에 죽기를 원하옵니다." },
    },
  },
})

check(#sprites == 1, "stage draws 1 centered illustration sprite")
check(sprites[1].x == 64 and sprites[1].y == 40 and sprites[1].scale == 2,
  "stage draws 2x illustration (512x288) centered at (64,40)")
check(has_text("[역사 이벤트]"), "stage title bar shows novel event badge")
check(has_text(sa.TITLES["peach_oath"]), "stage title bar shows Korean scene title")
check(has_text("184년"), "stage title bar shows campaign year")
check(has_text("유비"), "stage bottom panel shows speaker name")
check(has_text("비록 다른 날에 태어났으나"), "stage bottom panel shows dialogue text")
check(has_text("1/2"), "stage bottom panel shows line counter")
check(has_text("[Enter/Space] 다음") and has_text("[ESC] 건너뛰기"), "stage shows keyboard hints")
check(st.seen_scenes["peach_oath"] == true, "stage records seen_scenes['peach_oath']")

-- 2. Stage choice step hint
local g2, _, _, has_text2 = make_mock_game()
r:render_dialogue(g2, {
  st = { seen_scenes = {} },
  event_stage = true,
  dialogue = {
    id = "nov_oath_peach_garden",
    is_novel = true,
    index = 2,
    speaker = { name = "유비" },
    lines = {
      { speaker = "유비", text = "첫 줄" },
      { speaker = "유비", text = "선택의 순간입니다." },
    },
    choices = {
      { label = "의형제를 맺는다" },
      { label = "다음에 다시 논의한다" },
    },
  },
})
check(has_text2("[1/2] 선택") and has_text2("[ESC] 건너뛰기"), "stage shows choice keyboard hints")
check(has_text2("[1] 의형제를 맺는다"), "stage renders choice 1")

-- 3. Unmapped event keeps portrait fallback even when event_stage = true
local g3, sprites3, _, has_text3, get_loads3 = make_mock_game()
local r3 = Render.new({ game = g3, asset_root = "." })
r3:render_dialogue(g3, {
  st = { seen_scenes = {} },
  event_stage = true,
  dialogue = {
    id = "unknown_no_scene_xyz",
    speaker = { name = "무명A" },
    listener = { name = "무명B" },
    lines = { { speaker = "무명A", text = "폴백 대화입니다." } },
  },
})
check(get_loads3() == 0, "unmapped stage dialogue loads 0 scene PNGs (portrait fallback)")
check(has_text3("폴백 대화입니다."), "portrait fallback still renders dialogue text")
r3:dispose()

-- 4. Input advance (Enter/Space) and skip (Escape) wiring
local advanced, dismissed = 0, 0
local mock_engine = {
  dialogue = {
    advance = function() advanced = advanced + 1; return "next" end,
    dismiss = function() dismissed = dismissed + 1 end,
  },
}
local ctx = input.new_ctx({ engine = mock_engine, skip_start = true })
ctx.mode = "dialogue"
ctx.st = { active_dialogue = { lines = { { text = "a" }, { text = "b" } } } }
input.on_key(ctx, "Enter", {}, true)
input.on_key(ctx, "Space", {}, true)
check(advanced == 2, "Enter and Space advance dialogue on stage")
input.on_key(ctx, "Escape", {}, true)
check(dismissed == 1 and ctx.mode == "map", "Escape skips dialogue and returns to map")

r:dispose()

print(string.format("ROTTK-1 S13 event stage tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
