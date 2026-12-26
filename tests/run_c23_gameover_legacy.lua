-- tests/run_c23_gameover_legacy.lua — C23 Game Over / Victory CK Dynasty Legacy Summary Tests
package.path = "./?.lua;" .. package.path

local engine = require("engine.init")
local marriage = require("engine.marriage")
local event_chains = require("engine.event_chains")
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

local texts = {}
local noop = function() end
local mock_g = {
  clear = noop, fill = noop, fill_rect = noop, rect = noop, line = noop,
  circle = noop, fill_circle = noop, clip = noop, sprite = noop, tiles = noop,
  text = function(_, _, s) if s then texts[#texts + 1] = tostring(s) end return 10 end,
  text_width = function() return 10 end,
  alpha = noop, blend = noop, present = noop, key_mode = function() return false end,
  load_sprite = function() return nil, "mock" end, free_sprite = noop,
}

local st = engine.new({ seed = 323, player_faction = "wei" })
st.status = "victory"
st.faction_legitimacy = st.faction_legitimacy or {}
st.faction_legitimacy.wei = 88

-- Create 1 marriage & complete 1 event chain
local mc = marriage.candidates(st, "wei", { same_faction = true, gender = "M" })
local fc = marriage.candidates(st, "wei", { same_faction = true, gender = "F" })
for _, m in ipairs(mc) do
  for _, f in ipairs(fc) do
    if marriage.can_marry(st, m.id, f.id) then
      marriage.propose(st, m.id, f.id, { force = true })
      break
    end
  end
  if #marriage.list(st, "wei") >= 1 then break end
end
local cat = event_chains.catalog()
event_chains.start(st, cat[1].id, { faction_id = "wei" })
for _ = 1, 5 do
  local act = event_chains.active(st)
  if #act == 0 then break end
  event_chains.choose(st, act[1].chain_id, 1)
end

local r = render.new({ game = mock_g, engine = engine, asset_root = "." })
local ctx = input.new_ctx({ engine = engine })
ctx.st = st
ctx.mode = "gameover"
check("render gameover modal succeeds", pcall(r.render, r, ctx))

local want_line = string.format("왕조 기록: 명분 %d · 혼인 1쌍 · 서사 완결 1", math.floor(tonumber(st.faction_legitimacy.wei) or 0))
local saw_legacy, got_line = false, ""
for _, s in ipairs(texts) do
  if s:find("왕조 기록:", 1, true) then got_line = s end
  if s == want_line then
    saw_legacy = true
    break
  end
end
check("gameover modal shows CK dynasty legacy line", saw_legacy, got_line .. " != " .. want_line)

-- Also test defeat state renders cleanly
st.status = "defeat"
texts = {}
check("render defeat gameover modal succeeds", pcall(r.render, r, ctx))

print(string.format("ROTTK-1 C23 gameover CK legacy tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
