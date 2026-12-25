-- tests/run_s23_gallery_blurbs.lua — S23 story recap blurbs for all 100 scene keys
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
local Render = require("src.render")
local input = require("src.input")

local keys = sa.list_keys()
check(type(sa.BLURBS) == "table", "M.BLURBS table exists")

local count = 0
local missing = {}
local mismatch = {}
for _, k in ipairs(keys) do
  local b = sa.BLURBS[k]
  if type(b) ~= "string" or #b < 10 then
    missing[#missing + 1] = k
  else
    count = count + 1
    if sa.meta(k).blurb ~= b then
      mismatch[#mismatch + 1] = k
    end
  end
end
check(#keys == 130 and count == 130, "M.BLURBS covers all 130 scene keys (got " .. tostring(count) .. ")")
check(#missing == 0, "no missing/empty blurbs (" .. table.concat(missing, ",") .. ")")
check(#mismatch == 0, "M.meta(k).blurb matches M.BLURBS[k] for all 100 keys")

-- Render detail view and confirm blurb appears under the title + lazy cache <= 1
local texts = {}
local loads = 0
local g = {
  clear = function() end, fill = function() end, rect = function() end, line = function() end,
  clip = function() end, blend = function() end, alpha = function() end, present = function() end,
  text = function(_, _, s) texts[#texts + 1] = tostring(s or "") end,
  load_sprite = function(path)
    if path:find("assets/scenes/", 1, true) then loads = loads + 1 end
    return "H_BLURB", 256, 144
  end,
  free_sprite = function() end,
  sprite = function() end,
}

local r = Render.new({ game = g, asset_root = "." })
r:init_assets()

local target_key = keys[1]
local target_blurb = sa.BLURBS[target_key]
local ctx = input.new_ctx({ skip_start = true })
ctx.mode = "gallery"
ctx.gallery_cat = "all"
ctx.gallery_idx = 1
ctx.gallery_detail = true
ctx.st = { seen_scenes = { [target_key] = true } }

r:render(ctx)

local joined = table.concat(texts, " ")
local snippet = target_blurb:sub(1, 24)
check(joined:find(snippet, 1, true) ~= nil, "detail view renders flavor blurb under title")
check(loads == 1, "lazy loading kept at 1 PNG for detail view")

r:dispose()

print(string.format("ROTTK-1 S23 gallery blurbs tests: %d passed, %d failed (blurbs=%d)", pass, fail, count))
if fail > 0 then os.exit(1) end
