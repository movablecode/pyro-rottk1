-- tests/run.lua — headless checks for the ROTTK-1 engine and UI shell.
-- Run: luajit tests/run.lua   (from the plugin directory)

package.path = "./?.lua;./?/init.lua;" .. package.path

local pass, fail = 0, 0
local function check(name, cond, detail)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    print(string.format("FAIL  %s  %s", name, detail or ""))
  end
end

-- ------------------------------------------------------------ mocked pyro
local draw = { cells = {}, px = 0, opened = nil }
local mock_tui = {
  clear = function() draw.cells = {}; draw.px = 0 end,
  fill = function() end,
  box = function() end,
  print = function(x, y, s) draw.cells[#draw.cells + 1] = { x = x, y = y, s = tostring(s) } end,
  open = function(opts, cb) draw.opened = { opts = opts, cb = cb } end,
  close = function() draw.opened = nil end,
  set_interval = function() return 1 end,
  px = setmetatable({}, { __index = function() return function() draw.px = draw.px + 1 end end }),
}
_G.pyro = { tui = mock_tui }

local engine = require("engine")
local ui = require("init")

-- ------------------------------------------------------------ engine tests
do
  local st = engine.new({ player_faction = "shu", seed = 42 })
  local s = engine.summary(st)
  check("engine.new cities", s.cities > 0, "cities=" .. s.cities)
  check("engine.new alive factions", s.alive_factions >= 2, "alive=" .. s.alive_factions)

  local ok, res = engine.command(st, "develop", "c01", nil)
  check("develop ok", ok == true, tostring(res))
  check("develop result table", ok and res and res.cmd == "develop")
  local ok2, res2 = engine.command(st, "develop", "c01", nil)
  check("second action blocked", ok2 == false, tostring(res2))

  local ok3, res3 = engine.command(st, "recruit", "c01", nil, 500)
  check("recruit on acted city blocked", ok3 == false, tostring(res3))

  local st2 = engine.new({ player_faction = "shu", seed = 7 })
  local okr, resr = engine.command(st2, "recruit", "c01", nil, 500)
  check("recruit ok", okr == true, tostring(resr))
  check("recruit gained", okr and resr.gained and resr.gained >= 400, resr and tostring(resr.gained))

  local before = st2.turn_count
  local okt, rest = engine.end_turn(st2)
  check("end_turn ok", okt == true, tostring(rest))
  check("turn advanced", st2.turn_count == before + 1)
  check("acted reset", engine.state.get_city(st2, "c01").acted == false)

  -- determinism: same seed + same commands -> same summary
  local function run()
    local st = engine.new({ player_faction = "shu", seed = 99 })
    engine.command(st, "agri", "c01", nil)
    engine.end_turn(st)
    engine.end_turn(st)
    return engine.summary(st)
  end
  local a, b = run(), run()
  check("deterministic", a.troops == b.troops and a.gold == b.gold and a.food == b.food)

  -- battle: attack a neighbor and see state changes
  local st3 = engine.new({ player_faction = "shu", seed = 3 })
  local city = engine.state.get_city(st3, "c01")
  local nid = city.neighbors[1]
  local okb, resb = engine.attack(st3, "c01", nid, 5000, nil)
  check("attack returns", okb ~= nil, tostring(resb))
end

-- ------------------------------------------------------------ UI tests
do
  local st = ui.open({ faction = "shu", seed = 11 })
  check("ui.open returns state", st ~= nil)
  check("popup opened", draw.opened ~= nil and draw.opened.opts.window == true)
  check("popup size", draw.opened and draw.opened.opts.cols == 80 and draw.opened.opts.rows == 26)
  check("render printed cells", #draw.cells > 5, "cells=" .. #draw.cells)
  check("pixel layer used", draw.px > 0, "px=" .. draw.px)

  local found = false
  for _, c in ipairs(draw.cells) do
    if c.s:find("ROTTK-1", 1, true) then found = true end
  end
  check("header drawn", found)

  -- key: move selection, then issue a command
  ui.on_key({ key = "Right" })
  ui.on_key({ text = "d" })
  check("command message", ui._msg ~= "", ui._msg)

  ui.on_key({ text = "h" })
  check("help mode", ui._mode == "help")
  ui.on_key({ text = "h" })
  check("help toggles back", ui._mode == "map")

  ui.on_key({ key = "Space" })
  check("turn via space", ui._st.turn_count == 2, tostring(ui._st.turn_count))

  ui.on_key({ key = "Escape" })
  check("escape closes", draw.opened == nil)
end

print(string.format("ROTTK-1 tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
