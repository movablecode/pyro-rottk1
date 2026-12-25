-- tests/run_s82_gallery_pagination.lua — S82 130-entry gallery pagination, wrap-around, new keys & overflow checks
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

local function u8len(s)
  local n, i, len = 0, 1, #s
  while i <= len do
    local b = string.byte(s, i)
    i = i + ((b < 0x80 and 1) or (b < 0xE0 and 2) or (b < 0xF0 and 3) or 4)
    n = n + 1
  end
  return n
end

local sa = require("data.scene_art")
local input = require("src.input")
local Render = require("src.render")

local all_keys = sa.list_keys()
check(#all_keys == 130, "gallery has 130 total scene keys (got " .. #all_keys .. ")")

-- 1. All 30 new S78 keys present with valid title & blurb within UI bounds
local new30 = {
  "astronomer_star_tower", "autumn_rice_harvest", "bamboo_scroll_scribe", "blacksmith_forge_night",
  "border_beacon_chain", "canal_grain_barge", "canal_irrigation_build", "catapult_battery_hill",
  "chengdu_academy_hall", "chengdu_lantern_festival", "coastal_lighthouse_watch", "envoy_gate_welcome",
  "foggy_river_ferry", "huatuo_herb_clinic", "jiangdong_shipyard_dawn", "jianye_poetry_garden",
  "luoyang_library_restoration", "new_year_drum_dance", "river_boat_lanterns", "shu_cliff_plank_road",
  "siege_tower_approach", "silk_loom_workshop", "spring_peach_market", "tea_house_truce",
  "village_children_kite", "village_well_gossip", "winter_hearth_refugees", "wooden_ox_supply_train",
  "yangtze_fleet_review", "ye_bustling_market",
}
local key_set = {}
for _, k in ipairs(all_keys) do key_set[k] = true end
local missing_new, overflow_t, overflow_b = 0, 0, 0
for _, k in ipairs(new30) do
  local m = sa.meta(k)
  if not key_set[k] or not m.title or m.title == "" or not m.blurb or m.blurb == "" then
    missing_new = missing_new + 1
  end
end
for _, k in ipairs(all_keys) do
  if u8len(sa.TITLES[k] or "") > 18 then overflow_t = overflow_t + 1 end
  if u8len(sa.BLURBS[k] or "") > 60 then overflow_b = overflow_b + 1 end
end
check(missing_new == 0, "all 30 new keys present in gallery with title & blurb")
check(overflow_t == 0, "0 title layout overflows (>18 chars) across 130 entries")
check(overflow_b == 0, "0 blurb layout overflows (>60 chars) across 130 entries")

-- 2. Category counts match expected 130 / 130 / 72 / 27 / 27
local stats = sa.category_stats({})
check(stats.all.total == 130, "all category total == 130")
check(stats.novel.total == 130, "novel category total == 130")
check(stats.pair.total == 72, "pair category total == 72")
check(stats.domestic.total == 27, "domestic category total == 27")
check(stats.emergent.total == 27, "emergent category total == 27")

-- 3. Pagination across all 11 pages (12 per page -> page 11 has 10 entries: 121..130)
local texts = {}
local g = {
  clear = function() end, fill = function() end, rect = function() end, line = function() end,
  clip = function() end, blend = function() end, alpha = function() end, present = function() end,
  text = function(_, _, s) texts[#texts + 1] = tostring(s or "") end,
  load_sprite = function() return "H_S82", 256, 144 end,
  free_sprite = function() end, sprite = function() end,
}
local function has_text(needle)
  for _, t in ipairs(texts) do
    if t:find(needle, 1, true) then return true end
  end
  return false
end
local function reset()
  for i = #texts, 1, -1 do texts[i] = nil end
end

local r = Render.new({ game = g, asset_root = "." })
r:init_assets()
local all_seen = {}
for _, k in ipairs(all_keys) do all_seen[k] = true end

local ctx = input.new_ctx({ skip_start = true })
ctx.mode = "gallery"
ctx.gallery_cat = "all"
ctx.gallery_idx = 1
ctx.st = { seen_scenes = all_seen }

local ok_pages = true
for p = 1, 11 do
  reset()
  r:render(ctx)
  if not has_text(string.format("%d / 11쪽", p)) then ok_pages = false end
  if p == 11 then
    check(has_text("121 "), "page 11 starts at entry 121")
    check(has_text("130 "), "page 11 ends at entry 130")
    check(not has_text("131 "), "page 11 has no overflow entry 131")
  end
  input.on_key(ctx, "PageDown", {}, true)
end
check(ok_pages, "all 11 gallery pages render exact 'p / 11쪽' indicator")
check(ctx.gallery_idx == 1, "PageDown past page 11 wraps cleanly to entry 1")

-- 4. Celebration screen reflects updated '소설 204'
reset()
ctx.gallery_celebrate = true
r:render(ctx)
check(has_text("소설 204 · 조우 100 · 내정 36 · 창발 30 완전 정복"), "celebration screen shows updated '소설 204' breakdown")

r:dispose()

print(string.format("ROTTK-1 S82 gallery pagination tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
