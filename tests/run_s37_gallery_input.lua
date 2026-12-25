-- tests/run_s37_gallery_input.lua — S37 gallery keyboard (PageUp/Down, Home/End) & mouse polish tests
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

local keys = sa.list_keys()
local ctx = input.new_ctx({ skip_start = true })
ctx.mode = "gallery"
ctx.gallery_cat = "all"
ctx.gallery_idx = 1
ctx.st = { seen_scenes = { [keys[1]] = true, [keys[3]] = true } }

-- 1. Keyboard: PageDown / PageUp / End / Home
input.on_key(ctx, "PageDown", {}, true)
check(ctx.gallery_idx == 13, "PageDown advances +12 to 13")
input.on_key(ctx, "PageUp", {}, true)
check(ctx.gallery_idx == 1, "PageUp returns -12 to 1")
input.on_key(ctx, "End", {}, true)
check(ctx.gallery_idx == 130, "End jumps to last entry (130)")
input.on_key(ctx, "Home", {}, true)
check(ctx.gallery_idx == 1, "Home jumps to first entry (1)")

-- 2. Mouse wheel up/down
check(input.on_mouse(ctx, 200, 150, "wheel_down", true) == true, "wheel_down handled")
check(ctx.gallery_idx == 2, "wheel_down moves selection 1 -> 2")
check(input.on_mouse(ctx, 200, 150, "scroll_down", true) == true, "scroll_down handled")
check(ctx.gallery_idx == 3, "scroll_down moves selection 2 -> 3")
check(input.on_mouse(ctx, 200, 150, "wheel_up", true) == true, "wheel_up handled")
check(ctx.gallery_idx == 2, "wheel_up moves selection 3 -> 2")

-- 3. Mouse click category tab ("조우" is tab index 3 -> x = 28 + 2*118 = 264)
check(input.on_mouse(ctx, 280, 76, "left", true) == true, "clicking pair tab handled")
check(ctx.gallery_cat == "pair" and ctx.gallery_idx == 1, "tab click switches to 'pair' and resets idx")
-- Switch back to "all" tab (x=28..142)
check(input.on_mouse(ctx, 50, 76, "left", true) == true, "clicking all tab handled")
check(ctx.gallery_cat == "all" and ctx.gallery_idx == 1, "tab click switches back to 'all'")

-- 4. Mouse click list row 3 (index 3, unlocked) selects it, clicking again opens detail view
local row3_y = 96 + 2 * 23 + 4
check(input.on_mouse(ctx, 120, row3_y, "left", true) == true, "clicking row 3 selects it")
check(ctx.gallery_idx == 3 and ctx.gallery_detail == false, "first click selects row 3")
check(input.on_mouse(ctx, 120, row3_y, "left", true) == true, "clicking selected unlocked row 3 opens detail")
check(ctx.gallery_detail == true, "second click opens fullscreen detail view")

-- 5. Clicking in detail view closes detail view back to gallery list
check(input.on_mouse(ctx, 300, 200, "left", true) == true, "click in detail view handled")
check(ctx.gallery_detail == false and ctx.mode == "gallery", "click exits detail view back to gallery list")

-- 6. Clicking preview card on unlocked entry opens detail view
check(input.on_mouse(ctx, 420, 150, "left", true) == true, "clicking preview card on unlocked entry handled")
check(ctx.gallery_detail == true, "preview card click opens detail view")
check(input.on_mouse(ctx, 100, 100, "left", true) == true, "click closes detail view")

-- 7. Clicking locked entry preview card does NOT open detail view
input.on_key(ctx, "ArrowUp", {}, true) -- idx 2 (locked)
check(ctx.gallery_idx == 2, "moved to locked entry 2")
check(input.on_mouse(ctx, 420, 150, "left", true) == false, "clicking preview card on locked entry returns false")
check(ctx.gallery_detail == false, "locked preview click keeps detail closed")

print(string.format("ROTTK-1 S37 gallery input tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
