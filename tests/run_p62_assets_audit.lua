-- tests/run_p62_assets_audit.lua — P62 Portraits, Assets & Curated Roster Integrity Audit (68th Suite)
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

local PNG_MAGIC = "\137PNG\r\n\26\n"

local function check_png(path)
  local f = io.open(path, "rb")
  if not f then return false, "missing" end
  local head = f:read(8)
  local size = f:seek("end") or 0
  f:close()
  if size <= 0 then return false, "empty" end
  if head ~= PNG_MAGIC then return false, "bad_magic" end
  return true, size
end

local engine = require("engine")
local generals = require("data.generals")
local traits = require("data.traits")
local pers = require("engine.personality")
local input = require("src.input")
local render = require("src.render")

-- 1. world_tiles.png exists & valid PNG magic
local wt_ok, wt_info = check_png("assets/tiles/world_tiles.png")
check("assets/tiles/world_tiles.png valid PNG", wt_ok == true, tostring(wt_info))

-- 2. Check portrait PNG for every general in data/generals.lua
local missing, bad_png, ok_png = 0, 0, 0
local name_to_gen = {}
local missing_sample = nil
for _, g in ipairs(generals) do
  if g.name then name_to_gen[g.name] = g end
  local pid = g.portrait_id or g.id
  local ok, info = check_png("assets/portraits/" .. tostring(pid) .. ".png")
  if ok then
    ok_png = ok_png + 1
  elseif info == "missing" then
    missing = missing + 1
    if not missing_sample then missing_sample = tostring(pid) end
  else
    bad_png = bad_png + 1
  end
end
check("all generals have valid PNG portraits", missing == 0 and bad_png == 0,
  string.format("ok=%d missing=%d bad=%d sample=%s", ok_png, missing, bad_png, tostring(missing_sample)))

-- 3. Verify all 129 curated traits.FAMOUS match generals & valid 6-axis bounds (0..100)
local famous_n, famous_miss, famous_bad_axis, famous_bad_png = 0, 0, 0, 0
for name, prof in pairs(traits.FAMOUS or {}) do
  famous_n = famous_n + 1
  local g = name_to_gen[name]
  if not g then
    famous_miss = famous_miss + 1
  else
    local pid = g.portrait_id or g.id
    if not check_png("assets/portraits/" .. tostring(pid) .. ".png") then
      famous_bad_png = famous_bad_png + 1
    end
  end
  for _, ax in ipairs(pers.AXES) do
    local v = prof[ax]
    if type(v) ~= "number" or v ~= v or v < 0 or v > 100 then
      famous_bad_axis = famous_bad_axis + 1
    end
  end
end
check("traits.FAMOUS has 129 entries", famous_n == 129, tostring(famous_n))
check("all 129 FAMOUS match data/generals.lua", famous_miss == 0, tostring(famous_miss))
check("all 129 FAMOUS have valid PNG portraits", famous_bad_png == 0, tostring(famous_bad_png))
check("all 129 FAMOUS 6-axis values in 0..100", famous_bad_axis == 0, tostring(famous_bad_axis))

-- 4. Missing/nil portrait renders safely in src/render.lua (zero crash)
local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return nil, "not found" end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function(_, _, s) return #tostring(s) * 8 end,
  text_width = function(s) return #tostring(s) * 8 end,
}
local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 6262, scenario = "s190" })
local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
local pc = engine.state.faction_cities(ctx.st, ctx.st.player_faction)[1]
for _, g in ipairs(ctx.st.generals) do
  if g.city_id == pc.id then
    g.portrait_id = "nonexistent_portrait_xyz"
  end
end
ctx.mode = "detail"
local ok_r, err_r = pcall(function() r:render(ctx) end)
check("missing portrait renders safely in detail modal", ok_r == true, tostring(err_r))

print(string.format("[p62] generals=%d portraits_ok=%d missing=%d bad=%d famous=%d world_tiles_bytes=%s",
  #generals, ok_png, missing, bad_png, famous_n, tostring(wt_info)))
print(string.format("ROTTK-1 P62 assets & roster audit tests (68th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
