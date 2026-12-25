-- tests/run_s18_gallery_detail.lua — S18 fullscreen 2x '삽화 감상' detail recall view tests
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

local sa = require("data.scene_art")
local input = require("src.input")
local Render = require("src.render")

local keys = sa.list_keys()
local k1 = keys[1]
local k2 = keys[2]
local m1 = sa.meta(k1)
check(type(m1.summary) == "string" and #m1.summary > 0, "meta(k) provides non-empty event summary")

local ctx = input.new_ctx({ skip_start = true })
ctx.mode = "gallery"
ctx.gallery_cat = "all"
ctx.gallery_idx = 2 -- locked!
ctx.st = { seen_scenes = { [k1] = true } }

-- 1. Enter on locked entry does NOT open detail view
input.on_key(ctx, "Enter", {}, true)
check(ctx.gallery_detail == false, "Enter on locked entry does not open detail view")

-- 2. Move to unlocked entry -> Enter opens fullscreen detail view
input.on_key(ctx, "ArrowUp", {}, true)
check(ctx.gallery_idx == 1, "ArrowUp moves back to unlocked entry 1")
input.on_key(ctx, "Enter", {}, true)
check(ctx.gallery_detail == true, "Enter on unlocked entry opens fullscreen detail view")

-- 3. Render fullscreen detail view & verify 2x sprite + title + summary + lazy cache
local sprites = {}
local texts = {}
local loads = 0
local frees = 0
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
  text = function(_, _, s) texts[#texts + 1] = tostring(s or "") end,
  load_sprite = function(path)
    if path:find("assets/scenes/", 1, true) then loads = loads + 1 end
    local h = next_id; next_id = next_id + 1
    return h, 256, 144
  end,
  free_sprite = function() frees = frees + 1 end,
  sprite = function(h, x, y, opts)
    sprites[#sprites + 1] = { h = h, x = x, y = y, scale = opts and opts.scale or 1 }
  end,
}
local function has_text(needle)
  for _, t in ipairs(texts) do
    if t:find(needle, 1, true) then return true end
  end
  return false
end

local r = Render.new({ game = g, asset_root = "." })
r:init_assets()
r:render(ctx)

check(#sprites == 1 and sprites[1].x == 64 and sprites[1].y == 40 and sprites[1].scale == 2,
  "detail view draws 2x (512x288) illustration centered at (64,40)")
check(has_text("[삽화 감상]"), "detail view renders '[삽화 감상]' badge")
check(has_text(m1.title), "detail view renders scene Korean title")
check(has_text("[Enter / ESC] 도감으로 복귀"), "detail view renders return hint")
check(loads == 1, "detail view lazy-loads only 1 PNG")

-- 4. Escape returns from detail view to gallery list (stays in gallery mode)
input.on_key(ctx, "Escape", {}, true)
check(ctx.gallery_detail == false and ctx.mode == "gallery", "Escape exits detail view back to gallery list")

-- Re-open and test Enter return
input.on_key(ctx, "Enter", {}, true)
check(ctx.gallery_detail == true, "Enter re-opens detail view")
input.on_key(ctx, "Enter", {}, true)
check(ctx.gallery_detail == false and ctx.mode == "gallery", "Enter exits detail view back to gallery list")

-- 5. Leaving gallery frees lazy cache
input.on_key(ctx, "Escape", {}, true)
check(ctx.mode == "start", "Escape from gallery list returns to main menu")
r:render(ctx)
check(frees == 1 and next(r.gallery_cache) == nil, "leaving gallery frees cached detail PNG")

-- Confirm locked k2 still not in seen_scenes
check(not ctx.st.seen_scenes[k2], "locked entry remains locked")

r:dispose()

print(string.format("ROTTK-1 S18 gallery detail tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
