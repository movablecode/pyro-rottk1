-- tests/run_p98_final_tally.lua — P98: Final UI/Gameplay Edge Polish & Full Check-Count Tally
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

local function count_files(cmd)
  local n = 0
  local p = io.popen(cmd)
  if p then
    for _ in p:lines() do n = n + 1 end
    p:close()
  end
  return n
end

local engine = require("engine")
local state = engine.state
local input = require("src.input")
local render = require("src.render")
local pers = engine.personality
local traits_data = require("data.traits")
local enc_data = require("data.encounter_lines")
local nov_data = require("data.novel_events")
local dlg_data = require("data.dialogues")
local generals = require("data.generals")

local nil_texts = 0
local total_texts = 0
local noop = function() end
local mock_game = {
  key_mode = function() return false end,
  clear = noop, pixel = noop, fill = noop, fill_rect = noop,
  rect = noop, line = noop, circle = noop, fill_circle = noop,
  clip = noop, blend = noop, alpha = noop, present = noop,
  load_sprite = function() return 1, 64, 64 end,
  free_sprite = noop, sprite = noop,
  tilemap = function() return 1 end, tiles = noop,
  text = function(_, _, s)
    total_texts = total_texts + 1
    if s == nil then nil_texts = nil_texts + 1 end
    return #tostring(s or "") * 8
  end,
  text_width = function(s) return #tostring(s or "") * 8 end,
}

-- 1. All 6 scenarios start cleanly with alive_factions >= 3 and turn_count == 1
local SCENARIOS = {
  { id = "s184", pf = "han" },
  { id = "s190", pf = "shu" },
  { id = "s200", pf = "shu" },
  { id = "s208", pf = "shu" },
  { id = "s220", pf = "shu" },
  { id = "s234", pf = "shu" },
}
for _, sc in ipairs(SCENARIOS) do
  local st = engine.new({ scenario = sc.id, player_faction = sc.pf, seed = 9801 })
  local alive = state.alive_factions(st)
  check(sc.id .. " alive_factions >= 3", #alive >= 3, tostring(#alive))
  check(sc.id .. " turn_count == 1", (st.turn_count or 0) == 1, tostring(st.turn_count))
end

-- 2. Render every major screen with an active campaign state (6 turns advanced)
local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 9802, scenario = "s190" })
local snap = {}
for _, g in ipairs(ctx.st.generals) do
  snap[g.id] = {}
  for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
end
for _ = 1, 6 do
  if ctx.st.status ~= "playing" then break end
  engine.turn.end_turn(ctx.st)
end

local r = render.new({ game = mock_game, engine = engine, asset_root = "." })
local SCREENS = { "map", "detail", "policy", "diplomacy", "bio", "relations", "save_load", "dialogue" }
local r_errs = {}
for _, m in ipairs(SCREENS) do
  ctx.mode = m
  local ok, err = pcall(function() r:render(ctx) end)
  if not ok then r_errs[#r_errs + 1] = m .. ": " .. tostring(err) end
end
check("all 8 major screens render cleanly", #r_errs == 0, table.concat(r_errs, "; "))
check("zero nil-text render calls", nil_texts == 0, tostring(nil_texts))
check("rendered non-zero text calls", total_texts > 0, tostring(total_texts))

-- 3. Traits strictly read-only
local mutated = 0
for _, g in ipairs(ctx.st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[g.id][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))

-- 4. Exact repository counts tally
local lua_files = count_files('ls -1 init.lua engine/*.lua src/*.lua data/*.lua 2>/dev/null')
local test_suites = count_files('ls -1 tests/run_*.lua 2>/dev/null')
local portraits = count_files('ls -1 assets/portraits/*.png 2>/dev/null')
local curated_traits = 0
for _ in pairs(traits_data.FAMOUS or {}) do curated_traits = curated_traits + 1 end
local pairs_n = 0
for _ in pairs(enc_data.PAIRS or {}) do pairs_n = pairs_n + 1 end
local novel_n = #(nov_data or {})
local dlg_n = #(dlg_data or {})

print(string.format("[p98] lua_files=%d test_suites=%d portraits=%d/%d curated_traits=%d pairs=%d novel=%d dialogues=%d texts=%d nil_texts=%d",
  lua_files, test_suites, portraits, #generals, curated_traits, pairs_n, novel_n, dlg_n, total_texts, nil_texts))
print(string.format("ROTTK-1 P98 final tally: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
