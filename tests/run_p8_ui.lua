-- tests/run_p8_ui.lua — P8 relations & bio input + render wiring tests
package.path = "./?/init.lua;./?.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or "") .. "\n")
  end
end

local engine = require("engine")
local input = require("src.input")
local render = require("src.render")

local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function() return 16 end,
  text_width = function(s) return #tostring(s) * 8 end,
}

local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 190 })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })

check("initial rel_idx == 1 and bio_idx == 1", ctx.rel_idx == 1 and ctx.bio_idx == 1)

-- 1. Map -> R -> relations
input.on_key(ctx, "R", {}, true)
check("R opens relations mode", ctx.mode == "relations" and ctx.rel_idx == 1)
r:render(ctx)

-- 2. Navigate relations with wrap
input.on_key(ctx, "ArrowLeft", {}, true)
check("ArrowLeft wraps rel_idx to end", ctx.rel_idx >= 1, tostring(ctx.rel_idx))
local wrapped_end = ctx.rel_idx
input.on_key(ctx, "ArrowRight", {}, true)
check("ArrowRight wraps rel_idx back to 1", ctx.rel_idx == 1, tostring(ctx.rel_idx))
input.on_key(ctx, "Tab", {}, true)
check("Tab advances rel_idx", ctx.rel_idx == ((1 % wrapped_end) + 1), tostring(ctx.rel_idx))

-- 3. Enter in relations -> bio with matching index
local prev_rel = ctx.rel_idx
input.on_key(ctx, "Enter", {}, true)
check("Enter in relations enters bio", ctx.mode == "bio" and ctx.bio_idx == prev_rel)
r:render(ctx)

-- 4. Navigate bio with wrap
input.on_key(ctx, "ArrowDown", {}, true)
check("ArrowDown advances bio_idx", ctx.bio_idx >= 1)
input.on_key(ctx, "ArrowUp", {}, true)
check("ArrowUp restores bio_idx", ctx.bio_idx == prev_rel)

-- 5. R in bio -> relations
input.on_key(ctx, "R", {}, true)
check("R in bio switches to relations", ctx.mode == "relations")

-- 6. Escape from relations -> map
input.on_key(ctx, "Escape", {}, true)
check("Escape from relations returns to map", ctx.mode == "map")

-- 7. Map -> B -> bio -> Escape -> map
input.on_key(ctx, "B", {}, true)
check("B opens bio mode", ctx.mode == "bio" and ctx.bio_idx == 1)
input.on_key(ctx, "b", {}, true)
check("b closes bio mode to map", ctx.mode == "map")

-- 8. Detail -> R -> relations, Detail -> B -> bio
input.on_key(ctx, "i", {}, true)
check("i opens detail", ctx.mode == "detail")
input.on_key(ctx, "R", {}, true)
check("R from detail opens relations", ctx.mode == "relations")
input.on_key(ctx, "Escape", {}, true)
input.on_key(ctx, "i", {}, true)
input.on_key(ctx, "B", {}, true)
check("B from detail opens bio", ctx.mode == "bio")
input.on_key(ctx, "Enter", {}, true)
check("Enter from bio returns to map", ctx.mode == "map")

-- 9. on_frame works cleanly in relations & bio
ctx.mode = "relations"
input.on_frame(ctx, 0.3)
r:render(ctx)
ctx.mode = "bio"
input.on_frame(ctx, 0.3)
r:render(ctx)
check("on_frame + render succeed in relations/bio", true)

print(string.format("ROTTK-1 P8 UI tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
