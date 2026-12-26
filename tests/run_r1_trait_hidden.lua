-- tests/run_r1_trait_hidden.lua — R1-2 (128px portraits) & R1-3 (zero internal trait/ambition numbers in UI)
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local input = require("src.input")
local render = require("src.render")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

local st = engine.new({ seed = 339, player_faction = "wei" })
engine.diplomacy.init(st)
engine.family.init(st)

-- Forbidden internal labels/patterns on player UI
local forbidden = {
  "기질 %(6축",
  "기질 · ",
  "야심 %d+",
  "위험 %d+%%",
  "배반위험 %d+%%",
  "%[사교%d+%]",
  "%[대담%d+%]",
  "%[냉철%d+%]",
  "%[원칙%d+%]",
  "%[지배욕%d+%]",
  "%[의심%d+%]",
}

local function check_screen(mode, extra)
  local texts, sprite_sizes = {}, {}
  local noop = function() end
  local mg = {
    clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
    circle = noop, fill_circle = noop, clip = noop, tiles = noop,
    sprite = function(_, _, _, opts)
      if type(opts) == "table" and opts.sx then
        sprite_sizes[#sprite_sizes + 1] = opts.sx
      else
        sprite_sizes[#sprite_sizes + 1] = 1.0
      end
    end,
    text = function(_, _, s) if s then texts[#texts + 1] = tostring(s) end return 10 end,
    text_width = function() return 10 end,
    alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
    load_sprite = function() return nil, "mock" end, free_sprite = noop,
  }
  local r = render.new({ game = mg, engine = engine, asset_root = "." })
  local ctx = input.new_ctx({ engine = engine })
  ctx.st = st
  ctx.mode = mode
  ctx.officer_card_gen = st.generals[1]
  if extra then for k, v in pairs(extra) do ctx[k] = v end end
  local ok_r = pcall(r.render, r, ctx)
  check(mode .. " renders cleanly", ok_r)
  for _, t in ipairs(texts) do
    for _, pat in ipairs(forbidden) do
      if t:match(pat) then
        check(mode .. " hides internal stat " .. pat, false, t)
        return
      end
    end
  end
  check(mode .. " hides all internal trait/ambition numbers", true)
end

check_screen("map")
check_screen("detail")
check_screen("officer_card")
check_screen("bio")
check_screen("relations")
check_screen("family_screen", { family_tab = "ambition" })
check_screen("hub", { hub_tab = "court" })

-- R1-2: Check static source has ZERO draw_portrait_box(..., 64) calls
local f = assert(io.open("src/render.lua", "r"))
local src = f:read("*a"); f:close()
check("no draw_portrait_box shrunk to 64px in src/render.lua", not src:match("draw_portrait_box%([^%)]*,%s*64%s*%)"))
check("no draw_dialogue_portrait shrunk to 64px in src/render.lua", not src:match("draw_dialogue_portrait%([^%)]*,%s*64%s*[,%)]"))

print(string.format("ROTTK-1 R1-2/R1-3 128px portrait & hidden traits tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
