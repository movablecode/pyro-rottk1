-- tests/run_s29_unlock_milestones.lua — S29 unlock milestone notices (25/50/75/100) & persistence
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
local save = require("engine.save")
local Render = require("src.render")

local g = {
  clear = function() end, fill = function() end, rect = function() end, line = function() end,
  clip = function() end, blend = function() end, alpha = function() end, present = function() end,
  text = function() end, load_sprite = function() return "H_M", 256, 144 end,
  free_sprite = function() end, sprite = function() end,
}
local r = Render.new({ game = g, asset_root = "." })
local keys = sa.list_keys()

local function trigger_scene(ctx, key)
  ctx.dialogue = {
    id = "ms_test",
    scene_key = key,
    index = 1,
    speaker = { name = "유비" },
    lines = { { speaker = "유비", text = "테스트" } },
  }
  r:render_dialogue(g, ctx)
end

-- 1. Old save without scene_milestones loads cleanly
local old_st, old_err = save.loads('return { seed = 7, year = 190, month = 1, factions = {}, cities = {}, generals = {} }\n')
check(old_st ~= nil and not old_err, "old save without scene_milestones loads cleanly")
check(type(old_st.scene_milestones) == "table" and next(old_st.scene_milestones) == nil,
  "old save defaults scene_milestones to {}")

-- 2. Trigger milestones 25 / 50 / 75 / 100 exactly once each
local ctx = { st = old_st, msg = nil, msg_kind = nil }
for i = 1, 24 do
  trigger_scene(ctx, keys[i])
end
check(ctx.msg == nil and not ctx.st.scene_milestones[25], "24 unlocks does not trigger milestone 25")

trigger_scene(ctx, keys[25])
check(ctx.msg == "삽화 도감 25/100 해금!", "25th unlock triggers exact notice")
check(ctx.msg_kind == "ok" and ctx.st.scene_milestones[25] == true, "milestone 25 recorded")
check(#ctx.st.logs == 1 and ctx.st.logs[1] == "삽화 도감 25/100 해금!", "milestone 25 logged")

-- Re-rendering does not re-fire milestone 25
ctx.msg = nil
trigger_scene(ctx, keys[25])
check(ctx.msg == nil, "re-rendering seen scene does not re-fire milestone 25")

for i = 26, 50 do trigger_scene(ctx, keys[i]) end
check(ctx.msg == "삽화 도감 50/100 해금!" and ctx.st.scene_milestones[50] == true, "50th unlock triggers notice")

for i = 51, 75 do trigger_scene(ctx, keys[i]) end
check(ctx.msg == "삽화 도감 75/100 해금!" and ctx.st.scene_milestones[75] == true, "75th unlock triggers notice")

-- Save/load round-trip mid-way preserves milestones 25, 50, 75
local dumped = save.dumps(ctx.st)
local reloaded, r_err = save.loads(dumped)
check(reloaded ~= nil and not r_err, "save/load round-trip succeeds with scene_milestones")
check(reloaded.scene_milestones[25] == true and reloaded.scene_milestones[50] == true and reloaded.scene_milestones[75] == true,
  "reloaded save preserves milestones 25/50/75")
check(not reloaded.scene_milestones[100], "milestone 100 not yet reached")

-- Continue on reloaded state to 100
ctx.st = reloaded
ctx.msg = nil
for i = 76, 100 do trigger_scene(ctx, keys[i]) end
check(ctx.msg == "삽화 도감 100/100 해금! 모든 삽화를 감상했습니다",
  "100th unlock triggers special completion message")
check(ctx.st.scene_milestones[100] == true, "milestone 100 recorded")

-- Verify 100 does not fire again
ctx.msg = nil
trigger_scene(ctx, keys[100])
check(ctx.msg == nil, "milestone 100 fires only once")

r:dispose()

print(string.format("ROTTK-1 S29 unlock milestones tests: %d passed, %d failed", pass, fail))
if fail > 0 then os.exit(1) end
