-- tests/run_s10_scene_reach.lua — S10 domestic & emergent scene art reach tests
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

local function file_exists(path)
  local f = io.open(path, "rb")
  if f then f:close(); return true end
  return false
end

local sa = require("data.scene_art")
local dom = require("data.domestic_lines")
local emg = require("data.emergent_lines")

check(type(sa.DOMESTIC_SCENES) == "table", "M.DOMESTIC_SCENES exists")
check(type(sa.EMERGENT_SCENES) == "table", "M.EMERGENT_SCENES exists")

local dom_count, emg_count = 0, 0
local missing = {}
for k, skey in pairs(sa.DOMESTIC_SCENES) do
  dom_count = dom_count + 1
  if type(skey) ~= "string" or not file_exists("assets/scenes/" .. skey .. ".png") then
    missing[#missing + 1] = "dom:" .. tostring(k) .. "->" .. tostring(skey)
  end
end
for k, skey in pairs(sa.EMERGENT_SCENES) do
  emg_count = emg_count + 1
  if type(skey) ~= "string" or not file_exists("assets/scenes/" .. skey .. ".png") then
    missing[#missing + 1] = "emg:" .. tostring(k) .. "->" .. tostring(skey)
  end
end

check(dom_count + emg_count >= 25, "combined domestic+emergent mappings >= 25 (got " .. tostring(dom_count + emg_count) .. ")")
check(#missing == 0, "all mapped domestic/emergent PNGs exist (" .. table.concat(missing, ",") .. ")")

-- All tasks and axes from data modules are covered
for task in pairs(dom.TASK_LABELS) do
  check(sa.DOMESTIC_SCENES[task] ~= nil, "domestic task covered: " .. task)
end
for axis in pairs(dom.BY_AXIS) do
  check(sa.DOMESTIC_SCENES[axis] ~= nil, "domestic axis covered: " .. axis)
end
for axis in pairs(emg.BY_AXIS) do
  check(sa.EMERGENT_SCENES[axis] ~= nil, "emergent axis covered: " .. axis)
end

-- Lookup precedence
check(sa.lookup("nov_oath_peach_garden", nil, { kind = "domestic", task = "agri", axis = "principle" }) == "peach_oath",
  "novel event_id takes precedence over domestic opts")
check(sa.lookup("dom_1", nil, { kind = "domestic", task = "fortify", axis = "daring" }) == "yanghugu_defense",
  "domestic task:axis resolves before task")
check(sa.lookup("dom_2", nil, { kind = "domestic", task = "agri" }) == "seven_reforms",
  "domestic task fallback resolves")
check(sa.lookup("dom_3", nil, { kind = "domestic", axis = "social" }) == "wcc_chu_table",
  "domestic axis fallback resolves")
check(sa.lookup("emg_1", nil, { kind = "emergent", action_kind = "ambition_move", axis = "cold" }) == "simayi_coup",
  "emergent action_kind resolves before axis")
check(sa.lookup("emg_2", nil, { kind = "emergent", axis = "principle" }) == "baidicheng_oath",
  "emergent axis fallback resolves")
check(sa.lookup("unknown_evt", nil, { kind = "domestic", task = "nonexistent", axis = "nonexistent" }) == nil,
  "unknown domestic opts returns nil")

-- Render integration & gallery unlock persistence
local Render = require("src.render")
local scene_loads = {}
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
  text = function() end,
  load_sprite = function(path)
    local h = next_id; next_id = next_id + 1
    if path:find("assets/scenes/", 1, true) then
      scene_loads[#scene_loads + 1] = path
    end
    return h, 256, 144
  end,
  free_sprite = function() end,
  sprite = function() end,
}

local r = Render.new({ game = g, asset_root = "." })

local st_dom = { seen_scenes = {} }
r:render_dialogue(g, {
  st = st_dom,
  dialogue = {
    id = "dom_agri_1",
    kind = "domestic",
    task = "commerce",
    axis = "social",
    title = "상업 진흥 보고",
    speaker = { name = "미축" },
    lines = { { speaker = "미축", text = "장터 교역이 활발합니다." } },
  },
})
check(st_dom.seen_scenes["lu_su_negotiation"] == true, "domestic dialogue unlocks seen_scenes['lu_su_negotiation']")
check(#scene_loads == 1, "domestic dialogue loads 1 scene PNG")

for i = #scene_loads, 1, -1 do scene_loads[i] = nil end
local st_emg = { seen_scenes = {} }
r:render_dialogue(g, {
  st = st_emg,
  dialogue = {
    id = "emg_intel_1",
    kind = "emergent",
    action_kind = "counter_intel",
    axis = "suspicion",
    title = "첩보 정탐",
    speaker = { name = "가후" },
    lines = { { speaker = "가후", text = "적의 밀정을 색출했습니다." } },
  },
})
check(st_emg.seen_scenes["diaoche_tempt"] == true, "emergent dialogue unlocks seen_scenes['diaoche_tempt']")
check(#scene_loads == 1, "emergent dialogue loads 1 scene PNG")

-- Silent 2-portrait fallback
for i = #scene_loads, 1, -1 do scene_loads[i] = nil end
local st_fb = { seen_scenes = {} }
r:render_dialogue(g, {
  st = st_fb,
  dialogue = {
    id = "dom_unknown",
    kind = "domestic",
    task = "mystery_task",
    axis = "mystery_axis",
    title = "미지 업무",
    speaker = { name = "미지" },
    lines = { { speaker = "미지", text = "보고합니다." } },
  },
})
check(next(st_fb.seen_scenes) == nil, "unknown domestic dialogue does not unlock seen_scenes")
check(#scene_loads == 0, "unknown domestic dialogue keeps 2-portrait fallback")

r:dispose()

print(string.format("ROTTK-1 S10 scene reach tests: %d passed, %d failed (dom=%d, emg=%d, total=%d)",
  pass, fail, dom_count, emg_count, dom_count + emg_count))
if fail > 0 then os.exit(1) end
