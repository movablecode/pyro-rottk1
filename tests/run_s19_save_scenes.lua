-- tests/run_s19_save_scenes.lua — S19 save/load robustness & migration guard for seen_scenes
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

local function count_keys(t)
  local n = 0
  if type(t) == "table" then
    for _, v in pairs(t) do
      if v == true then n = n + 1 end
    end
  end
  return n
end

local save = require("engine.save")
local sa = require("data.scene_art")
local Render = require("src.render")
local input = require("src.input")

-- 1. Legacy save with NO seen_scenes field loads cleanly & is playable in gallery
local legacy_str = 'return { seed = 101, year = 194, month = 3, factions = {}, cities = {}, generals = {} }\n'
local st_legacy, err1 = save.loads(legacy_str)
check(st_legacy ~= nil and not err1, "legacy save (no seen_scenes) loads cleanly")
check(type(st_legacy.seen_scenes) == "table" and count_keys(st_legacy.seen_scenes) == 0,
  "legacy save initializes seen_scenes to empty table")

local g = {
  clear = function() end, fill = function() end, rect = function() end, line = function() end,
  clip = function() end, blend = function() end, alpha = function() end, present = function() end,
  text = function() end, load_sprite = function() return "H", 256, 144 end,
  free_sprite = function() end, sprite = function() end,
}
local r = Render.new({ game = g, asset_root = "." })
local ctx = input.new_ctx({ skip_start = true })
ctx.st = st_legacy
ctx.mode = "gallery"
local ok_gal, err_gal = pcall(function() r:render(ctx) end)
check(ok_gal, "legacy save renders gallery without error: " .. tostring(err_gal))

-- 2. Corrupted / non-table seen_scenes migrates safely to {}
for _, bad in ipairs({ '"broken"', '123', 'true' }) do
  local s, e = save.loads('return { seed = 1, seen_scenes = ' .. bad .. ' }\n')
  check(s ~= nil and not e and type(s.seen_scenes) == "table" and next(s.seen_scenes) == nil,
    "non-table seen_scenes (" .. bad .. ") migrates to empty table")
end

-- 3. Mixed/array-style seen_scenes normalizes cleanly
local mixed_str = 'return { seed = 2, seen_scenes = { "peach_oath", "chibi_cliffs", guandu_burn = true, bad_false = false, [""] = true } }\n'
local st_mixed, err_m = save.loads(mixed_str)
check(st_mixed ~= nil and not err_m, "mixed/array seen_scenes loads cleanly")
check(st_mixed.seen_scenes["peach_oath"] == true, "array entry peach_oath migrated")
check(st_mixed.seen_scenes["chibi_cliffs"] == true, "array entry chibi_cliffs migrated")
check(st_mixed.seen_scenes["guandu_burn"] == true, "map entry guandu_burn preserved")
check(st_mixed.seen_scenes["bad_false"] == nil, "false entry dropped")
check(st_mixed.seen_scenes[""] == nil, "empty string key dropped")
check(count_keys(st_mixed.seen_scenes) == 3, "exact normalized count is 3")

-- 4. Large save with >100 unlocked scenes (all 100 real keys + 50 extra = 150) round-trips cleanly
local large_st = { seed = 999, year = 220, month = 6, factions = {}, cities = {}, generals = {}, seen_scenes = {} }
local real_keys = sa.list_keys()
for _, k in ipairs(real_keys) do
  large_st.seen_scenes[k] = true
end
for i = 1, 50 do
  large_st.seen_scenes[string.format("extra_scene_%03d", i)] = true
end
check(count_keys(large_st.seen_scenes) == 150, "prepared 150 unlocked scenes (>100)")

local dumped, d_err = save.dumps(large_st)
check(type(dumped) == "string" and not d_err, "save.dumps succeeds for 150 unlocked scenes")
local reloaded, r_err = save.loads(dumped)
check(reloaded ~= nil and not r_err, "save.loads succeeds for 150 unlocked scenes")
check(count_keys(reloaded.seen_scenes) == 150, "round-trip preserves all 150 unlocked scenes")
check(reloaded.seen_scenes["lübu_falling"] == true, "unicode key 'lübu_falling' round-trips intact")
check(reloaded.seen_scenes["extra_scene_050"] == true, "extra_scene_050 round-trips intact")

-- Double round-trip stability
local dumped2 = save.dumps(reloaded)
local reloaded2 = save.loads(dumped2)
check(count_keys(reloaded2.seen_scenes) == 150, "double round-trip keeps exact 150 count")

r:dispose()

print(string.format("ROTTK-1 S19 save scenes tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
