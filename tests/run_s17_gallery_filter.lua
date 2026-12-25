-- tests/run_s17_gallery_filter.lua — S17 gallery category tabs, counts, and next-locked hint tests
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

-- 1. Categories & key lists
check(type(sa.CATEGORIES) == "table" and #sa.CATEGORIES == 5, "5 gallery categories defined")
local expected_labels = { all = "전체", novel = "소설", pair = "조우", domestic = "내정", emergent = "창발" }
for _, cat in ipairs(sa.CATEGORIES) do
  check(cat.label == expected_labels[cat.id], "category label matches: " .. tostring(cat.id))
  local list = sa.list_keys_by_category(cat.id)
  check(type(list) == "table" and #list > 0, "category has non-empty key list: " .. tostring(cat.id))
end

local all_keys = sa.list_keys_by_category("all")
local novel_keys = sa.list_keys_by_category("novel")
local pair_keys = sa.list_keys_by_category("pair")
local dom_keys = sa.list_keys_by_category("domestic")
local emg_keys = sa.list_keys_by_category("emergent")

check(#all_keys == 100 and #novel_keys == 100, "all and novel categories cover 100 unique keys")
check(#pair_keys >= 25, "pair category has unique scene keys (got " .. tostring(#pair_keys) .. ")")
check(#dom_keys >= 8, "domestic category has unique scene keys (got " .. tostring(#dom_keys) .. ")")
check(#emg_keys >= 10, "emergent category has unique scene keys (got " .. tostring(#emg_keys) .. ")")

-- 2. Per-category unlock stats & next_locked
local seen = { [dom_keys[1]] = true, [emg_keys[1]] = true }
local st_stats = sa.category_stats(seen)
check(st_stats.domestic.unlocked == 1 and st_stats.domestic.total == #dom_keys, "domestic stats accurate")
check(st_stats.emergent.unlocked == 1 and st_stats.emergent.total == #emg_keys, "emergent stats accurate")
check(sa.next_locked("domestic", seen) == dom_keys[2], "next_locked skips unlocked domestic key[1]")

local all_dom_seen = {}
for _, k in ipairs(dom_keys) do all_dom_seen[k] = true end
check(sa.next_locked("domestic", all_dom_seen) == nil, "next_locked returns nil when category fully unlocked")

-- 3. Tab cycles category filter in input.lua
local ctx = input.new_ctx({ skip_start = true })
ctx.mode = "gallery"
ctx.gallery_idx = 5
check(ctx.gallery_cat == "all", "initial gallery_cat is 'all'")
input.on_key(ctx, "Tab", {}, true)
check(ctx.gallery_cat == "novel" and ctx.gallery_idx == 1, "Tab cycles all -> novel and resets idx")
input.on_key(ctx, "Tab", {}, true)
check(ctx.gallery_cat == "pair", "Tab cycles novel -> pair")
input.on_key(ctx, "Tab", {}, true)
check(ctx.gallery_cat == "domestic", "Tab cycles pair -> domestic")
input.on_key(ctx, "Tab", {}, true)
check(ctx.gallery_cat == "emergent", "Tab cycles domestic -> emergent")
input.on_key(ctx, "Tab", {}, true)
check(ctx.gallery_cat == "all", "Tab cycles emergent -> all")

-- 4. Render checks: tabs, counts, next-locked hint, and lazy cache <= 1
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
  sprite = function() end,
}
local function has_text(needle)
  for _, t in ipairs(texts) do
    if t:find(needle, 1, true) then return true end
  end
  return false
end

local r = Render.new({ game = g, asset_root = "." })
r:init_assets()

-- Partial unlock in domestic category
for i = #texts, 1, -1 do texts[i] = nil end
ctx.gallery_cat = "domestic"
ctx.gallery_idx = 1
ctx.st = { seen_scenes = { [dom_keys[1]] = true } }
r:render(ctx)
check(has_text("전체 1/100"), "renders all tab count")
check(has_text("소설 1/100"), "renders novel tab count")
check(has_text(string.format("내정 1/%d", #dom_keys)), "renders domestic tab count")
check(has_text("다음 미해금:"), "renders next-locked hint line")
check(has_text("[Tab] 분류"), "renders Tab category hint in footer")
check(loads == 1, "lazy loads only 1 unlocked PNG")

-- Fully unlocked domestic category -> completion message
for i = #texts, 1, -1 do texts[i] = nil end
ctx.st = { seen_scenes = all_dom_seen }
r:render(ctx)
check(has_text("모든 삽화 해금 완료!"), "shows completion message when category fully unlocked")

r:dispose()

print(string.format("ROTTK-1 S17 gallery filter tests: %d passed, %d failed (novel=%d pair=%d dom=%d emg=%d)",
  pass, fail, #novel_keys, #pair_keys, #dom_keys, #emg_keys))
if fail > 0 then os.exit(1) end
