-- tests/run_c34_log_ck_tags.lua — C34 Chronicle / Log Viewer CK Color-Coded Category Tags
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local input = require("src.input")
local render = require("src.render")

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print("FAIL: " .. name .. (detail and (" — " .. tostring(detail)) or ""))
  end
end

local tags = {}
local noop = function() end
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function(_, _, s) if s then tags[#tags + 1] = tostring(s) end return 10 end,
  text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}

local st = engine.new({ seed = 334, player_faction = "wei" })
st.logs = {
  "[혼인] 조조 ↔ 초선 혼인 성사",
  "[서사] 연쇄 이벤트 완결: 황실 옥새 수색",
  "[찬탈] 사마의 찬탈 내전 발발!",
  "[평정] 군자금 500 투입으로 내전 조기 평정!",
  "[포상] 하후돈에게 금 200 하사",
  "[외교] 혼인 동맹 파기 및 개전",
  "일반 행정 기록",
}

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "log"
ctx.log_tab = 4
check("render log view succeeds", pcall(r.render, r, ctx))

for _, want in ipairs({ "[혼인]", "[서사]", "[찬탈]", "[평정]", "[포상]", "[외교]", "[기록]" }) do
  local found = false
  for _, s in ipairs(tags) do
    if s == want then found = true; break end
  end
  check("log view renders tag " .. want, found)
end

print(string.format("ROTTK-1 C34 chronicle CK category tags tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
