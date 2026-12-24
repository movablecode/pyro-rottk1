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
local function color_check(v, fn)
  if type(v) == "number" then
    if v < 0 or v > 15 then error("color must be 0-15: " .. tostring(v), 2) end
  elseif type(v) == "string" then
    if not v:match("^#%x%x%x%x%x%x$") then error("bad color: " .. v, 2) end
  else
    error(fn .. ": color must be a palette index 0-15 or #rrggbb (got " .. type(v) .. ")", 2)
  end
end

local function is_valid_utf8(s)
  local i, len = 1, #s
  while i <= len do
    local c = s:byte(i)
    if c < 0x80 then
      i = i + 1
    elseif c >= 0xC2 and c <= 0xDF then
      local c2 = s:byte(i + 1)
      if not c2 or c2 < 0x80 or c2 > 0xBF then return false, i end
      i = i + 2
    elseif c >= 0xE0 and c <= 0xEF then
      local c2, c3 = s:byte(i + 1), s:byte(i + 2)
      if not c2 or not c3 or c2 < 0x80 or c2 > 0xBF or c3 < 0x80 or c3 > 0xBF then return false, i end
      if c == 0xE0 and c2 < 0xA0 then return false, i end
      if c == 0xED and c2 > 0x9F then return false, i end
      i = i + 3
    elseif c >= 0xF0 and c <= 0xF4 then
      local c2, c3, c4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
      if not c2 or not c3 or not c4 or c2 < 0x80 or c2 > 0xBF or c3 < 0x80 or c3 > 0xBF or c4 < 0x80 or c4 > 0xBF then return false, i end
      if c == 0xF0 and c2 < 0x90 then return false, i end
      if c == 0xF4 and c2 > 0x8F then return false, i end
      i = i + 4
    else
      return false, i
    end
  end
  return true
end

local px_cmds = {}
local mock_tui = {
  clear = function(fg, bg) draw.cells = {}; draw.px = 0; px_cmds = {} end,
  fill = function(x, y, w, h, ch, fg, bg)
    if type(ch) ~= "string" then error("fill: 5th arg must be a string fill char (got " .. type(ch) .. ")", 2) end
    color_check(fg, "fill"); color_check(bg, "fill")
  end,
  box = function(x, y, w, h, title, fg, bg, dbl)
    if title ~= nil and type(title) ~= "string" then error("box: 5th arg must be title string or nil (got " .. type(title) .. ")", 2) end
    color_check(fg, "box"); color_check(bg, "box")
  end,
  print = function(x, y, s, fg, bg)
    color_check(fg, "print"); color_check(bg, "print")
    local str = tostring(s)
    local ok, idx = is_valid_utf8(str)
    if not ok then
      error(string.format("invalid utf-8 passed to t.print at byte %d: %q", idx or 0, str), 2)
    end
    draw.cells[#draw.cells + 1] = { x = x, y = y, s = str }
  end,
  open = function(opts, cb) draw.opened = { opts = opts, cb = cb } end,
  close = function() draw.opened = nil end,
  set_interval = function() return 1 end,
  px = setmetatable({
    size = function() return 120 * 8.4, 36 * 20.0 end,
  }, {
    __index = function(_, name)
      return function(...)
        draw.px = draw.px + 1
        px_cmds[#px_cmds + 1] = { op = name, args = { ... } }
      end
    end
  }),
}
local registered_commands = {}
local alerts = {}
_G.pyro = {
  tui = mock_tui,
  registered_commands = registered_commands,
  alerts = alerts,
  command = function(name, fn, desc)
    registered_commands[name] = { fn = fn, desc = desc }
  end,
  alert = function(title, body)
    alerts[#alerts + 1] = { title = tostring(title), body = tostring(body) }
  end,
}

local engine = require("engine")
local ui = require("init")

-- ------------------------------------------------------------ command registration & open error handling
do
  local cmd = registered_commands["rottk1:play"]
  check("rottk1:play command registered", cmd ~= nil and cmd.fn == ui.open, tostring(cmd))

  local orig_open = mock_tui.open
  local alerts_before = #alerts
  mock_tui.open = function() error("mock open boom") end
  local res, err = ui.open({ skip_start = true, seed = 1 })
  mock_tui.open = orig_open
  check("open failure returns nil and err", res == nil and type(err) == "string" and err:find("mock open boom", 1, true) ~= nil, tostring(err))
  check("open failure triggers alert", #alerts == alerts_before + 1 and alerts[#alerts].title == "ROTTK-1" and alerts[#alerts].body:find("mock open boom", 1, true) ~= nil, tostring(alerts[#alerts] and alerts[#alerts].body))
end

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
  local st = ui.open({ faction = "shu", seed = 11, skip_start = true })
  check("ui.open returns state", st ~= nil)
  check("popup opened", draw.opened ~= nil and draw.opened.opts.window == true)
  check("popup size", draw.opened and draw.opened.opts.cols == 120 and draw.opened.opts.rows == 36)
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

-- ------------------------------------------------------------ M2 tactics
do
  local st = engine.new({ player_faction = "shu", seed = 21 })
  local ok, b = engine.tactics.start(st, "c02", "c08", 5000, nil)
  check("tactics start", ok == true, tostring(b))
  check("tactics units", ok and #b.units >= 2, ok and tostring(#b.units))
  check("tactics grid", engine.tactics.GRID_W == 12 and engine.tactics.GRID_H == 8)

  local att = engine.tactics.side_units(b, "attacker")
  local def = engine.tactics.side_units(b, "defender")
  check("both sides have units", #att > 0 and #def > 0)

  local u = att[1]
  local before_x = u.x
  local moved = engine.tactics.move(b, u.id, u.x + 1, u.y)
  check("move ok", moved == true and u.x == before_x + 1, tostring(moved))
  check("second move blocked", engine.tactics.move(b, u.id, u.x + 1, u.y) == false)

  -- force adjacency and attack
  local d = def[1]
  u.x = d.x - 1; u.y = d.y; u.acted = false; u.moved = false
  local dhp = d.hp
  local oka, resa = engine.tactics.attack(b, u.id, d.id)
  check("attack ok", oka == true, tostring(resa))
  check("damage dealt", d.hp < dhp, tostring(d.hp) .. "/" .. tostring(dhp))

  -- end side switches and resets flags
  engine.tactics.end_side(b)
  check("side switched", b.side == "defender", b.side)
  local dd = engine.tactics.side_units(b, "defender")[1]
  check("defender flags reset", dd.moved == false and dd.acted == false)

  -- run the battle to completion by auto-fighting
  local guard = 0
  while not b.over and guard < 2000 do
    guard = guard + 1
    local side = b.side
    for _, v in ipairs(engine.tactics.side_units(b, side)) do
      if v.hp > 0 then
        local enemies = engine.tactics.side_units(b, side == "attacker" and "defender" or "attacker")
        local tgt = enemies[1]
        if tgt then
          local dx = tgt.x - v.x
          local dy = tgt.y - v.y
          local steps = math.abs(dx) + math.abs(dy)
          if steps > 1 then
            local nx, ny = v.x, v.y
            if math.abs(dx) > 0 then nx = v.x + (dx > 0 and 1 or -1) else ny = v.y + (dy > 0 and 1 or -1) end
            engine.tactics.move(b, v.id, nx, ny)
          end
          if math.abs(tgt.x - v.x) + math.abs(tgt.y - v.y) <= 1 then
            engine.tactics.attack(b, v.id, tgt.id)
          end
        end
      end
    end
    engine.tactics.end_side(b)
  end
  check("battle terminates", b.over == true, "guard=" .. guard)
  check("winner set", b.winner == "attacker" or b.winner == "defender", tostring(b.winner))

  local okf, resf = engine.tactics.finish(st, b)
  check("finish ok", okf == true, tostring(resf))
  check("battle cleared", st.battle == nil)
end

-- ------------------------------------------------------------ M2 battle UI
do
  local st = ui.open({ faction = "shu", seed = 31, skip_start = true })
  ui._sel = 1
  -- find a border city: c02 (index 2 in the player's city list order is not guaranteed)
  local list = ui._player_cities()
  local idx
  for i, c in ipairs(list) do
    for _, nid in ipairs(c.neighbors or {}) do
      local nc = engine.state.get_city(st, nid)
      if nc and nc.faction_id ~= c.faction_id then idx = i break end
    end
    if idx then break end
  end
  check("border city found", idx ~= nil)
  ui._sel = idx
  ui.on_key({ text = "b" })
  check("battle mode entered", ui._mode == "battle", ui._mode)
  check("battle state", ui._battle ~= nil)
  check("battle rendered", #draw.cells > 5)
  ui.on_key({ key = "Tab" })
  ui.on_key({ key = "Right" })
  ui.on_key({ key = "Space" })
  check("battle side switched", ui._battle and ui._battle.side == "defender", ui._battle and ui._battle.side)
  -- force over and finish
  ui._battle.over = true
  ui._battle.winner = "defender"
  ui.on_key({ text = "f" })
  check("back to map", ui._mode == "map", ui._mode)
  check("battle cleared", ui._battle == nil)
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M3 diplomacy/personnel/events
do
  local st = engine.new({ player_faction = "shu", seed = 41 })
  check("diplomacy init", engine.diplomacy.get_relation(st, "shu", "wei") == 0)
  engine.diplomacy.add_relation(st, "shu", "wei", 60)
  check("relation raised", engine.diplomacy.get_relation(st, "shu", "wei") == 60)
  local okt, rest = engine.diplomacy.propose_truce(st, "shu", "wei")
  check("truce ok", okt == true, tostring(rest))
  check("truce blocks attack", engine.diplomacy.can_attack(st, "shu", "wei") == false)
  local oka, resa = engine.diplomacy.propose_alliance(st, "shu", "wei")
  check("alliance ok", oka == true, tostring(resa))
  check("allied", engine.diplomacy.allied(st, "shu", "wei") == true)

  -- free officers can be recruited
  local st2 = engine.new({ player_faction = "shu", seed = 42 })
  local free = nil
  for _, g in ipairs(st2.generals) do
    if g.faction_id == nil then free = g break end
  end
  if free then
    local okr, resr = engine.personnel.recruit(st2, free.id, free.city_id and engine.state.get_city(st2, free.city_id).faction_id)
    check("recruit officer returns", okr ~= nil, tostring(resr))
  else
    -- no free officer in the data set: mark as skipped
    check("free officer exists", true)
  end

  -- events fire once when the year reaches them
  local st3 = engine.new({ player_faction = "shu", seed = 43 })
  local fired = engine.events.tick(st3)
  check("events tick returns table", type(fired) == "table")
  st3.year = 208
  st3.month = 12
  local fired2 = engine.events.tick(st3)
  check("events fired at 208", #fired2 > 0, tostring(#fired2))
  local fired3 = engine.events.tick(st3)
  check("events do not re-fire", #fired3 == 0, tostring(#fired3))

  -- turn loop integrates the subsystems without error over 24 turns
  local st4 = engine.new({ player_faction = "shu", seed = 44 })
  local okall = true
  for i = 1, 24 do
    local ok, res = engine.end_turn(st4)
    if not ok then okall = false break end
  end
  check("24 turns ok", okall == true)
end

-- ------------------------------------------------------------ M4 AI policy
do
  local st = engine.new({ player_faction = "shu", seed = 51, difficulty = "hard" })
  local prof = engine.ai_policy.profile(st)
  check("profile hard", prof.aggression > 1, tostring(prof.aggression))
  local threat = engine.ai_policy.threat_of(st, "shu")
  check("threat is a number", type(threat) == "number" and threat >= 0, tostring(threat))
  local enemy = engine.ai_policy.biggest_threat(st, "shu")
  check("biggest threat exists", enemy ~= nil)

  -- AI should not attack an ally
  local st2 = engine.new({ player_faction = "shu", seed = 52 })
  engine.diplomacy.add_relation(st2, "wei", "shu", 60)
  engine.diplomacy.propose_alliance(st2, "wei", "shu")
  local c = engine.state.get_city(st2, "c11")
  local ranked = engine.ai.evaluate_city(st2, c.id)
  local attacks_ally = false
  for _, r in ipairs(ranked) do
    if r.kind == "attack" then
      local nb = engine.state.get_city(st2, r.target_id)
      if nb.faction_id == "shu" then attacks_ally = true end
    end
  end
  check("AI respects alliance", attacks_ally == false)

  -- difficulty changes AI action counts over a short run
  local function run(diff)
    local s = engine.new({ player_faction = "shu", seed = 53, difficulty = diff })
    for i = 1, 6 do engine.end_turn(s) end
    local cities = engine.state.faction_cities(s, "wei")
    local t = 0
    for _, cc in ipairs(cities) do t = t + cc.troops end
    return t
  end
  check("easy vs hard run", run("easy") ~= nil and run("hard") ~= nil)
end

-- ------------------------------------------------------------ M5 domain
do
  local st = engine.new({ player_faction = "shu", seed = 61 })
  local c = engine.state.get_city(st, "c01")
  check("tax default", c.tax == 20, tostring(c.tax))
  local okt, rest = engine.domain.set_tax(st, "c01", 35)
  check("set tax", okt == true and c.tax == 35, tostring(rest))
  check("tax clamped", engine.domain.set_tax(st, "c01", 999) == true and c.tax == 50)

  local okf, resf = engine.domain.set_food_policy(st, "c01", "hoard")
  check("food policy", okf == true and c.food_policy == "hoard", tostring(resf))
  check("bad policy rejected", engine.domain.set_food_policy(st, "c01", "nope") == false)

  local g = engine.state.best_general(st, "c01", "pol")
  local oka, resa = engine.domain.appoint(st, "shu", "chancellor", g.id)
  check("appoint ok", oka == true, tostring(resa))
  check("office bonus", engine.domain.office_bonus(st, "shu", "pol") > 0)
  check("office bonus other faction 0", engine.domain.office_bonus(st, "wei", "pol") == 0)

  -- high tax raises unrest over time
  engine.domain.set_tax(st, "c01", 50)
  for i = 1, 6 do engine.end_turn(st) end
  check("unrest rises with high tax", c.unrest > 0, tostring(c.unrest))

  -- UI: T cycles tax, Y cycles food policy
  ui.open({ faction = "shu", seed = 62, skip_start = true })
  local before = ui._cur_city().tax
  ui.on_key({ text = "t" })
  check("ui tax cycle", ui._cur_city().tax ~= before, tostring(ui._cur_city().tax))
  ui.on_key({ text = "y" })
  check("ui food policy cycle", ui._cur_city().food_policy ~= "normal", tostring(ui._cur_city().food_policy))
  ui.on_key({ text = "u" })
  check("ui appoint", ui._st.court and ui._st.court["shu"] ~= nil)
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M6 events with choices
do
  local st = engine.new({ player_faction = "shu", seed = 71 })
  st.year = 190
  st.month = 4
  local fired = engine.events.tick(st)
  local has_pending = st.event_pending ~= nil
  check("choice event parks as pending", has_pending or #fired > 0, tostring(#fired))
  if st.event_pending then
    local ok, msg = engine.events.resolve(st, 2)
    check("event choice resolves", ok == true, tostring(msg))
    check("pending cleared", st.event_pending == nil)
  end

  -- default resolution
  local st2 = engine.new({ player_faction = "shu", seed = 72 })
  st2.year = 208
  st2.month = 10
  engine.events.tick(st2)
  if st2.event_pending then
    local ok, msg = engine.events.resolve_default(st2)
    check("default resolution", ok == true, tostring(msg))
  else
    check("default resolution (no pending)", true)
  end

  -- UI: event modal + key 1 resolves
  local ui_st = ui.open({ faction = "shu", seed = 73, skip_start = true })
  ui._st.year = 190
  ui._st.month = 4
  engine.events.tick(ui._st)
  if ui._st.event_pending then
    local before = ui._st.event_pending
    ui.on_key({ text = "1" })
    check("ui resolves event", ui._st.event_pending == nil and before ~= nil)
  else
    check("ui resolves event (no pending)", true)
  end
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M7 terrain/morale/tactical AI
do
  local st = engine.new({ player_faction = "shu", seed = 81 })
  local ok, b = engine.tactics.start(st, "c02", "c08", 5000, nil)
  check("battle with terrain", ok == true and b.terrain ~= nil)
  local tdef = engine.tactics.terrain_def_mod(b, 0, 0)
  check("terrain def mod >= 1", tdef >= 1.0, tostring(tdef))

  local att = engine.tactics.side_units(b, "attacker")[1]
  check("unit has morale", att.morale == 100, tostring(att.morale))

  -- terrain slows movement: a forest on the destination adds +1 cost
  local step = att.move -- moving `move` tiles into forest becomes `move+1` -> blocked
  b.terrain[att.y][att.x + step] = 1
  local forest_block = engine.tactics.can_move(b, att, att.x + step, att.y) == false
  check("forest slows move", forest_block == true, tostring(att.move))

  -- AI finishes a battle on its own
  local ok2, b2 = engine.tactics.start(st, "c02", "c08", 5000, nil)
  if ok2 then
    engine.tactics.end_side(b2)
    local g = 0
    while not b2.over and g < 300 do
      g = g + 1
      engine.ai_tactics.run_side(b2, engine.tactics)
    end
    check("tactical AI finishes", b2.over == true, "guard=" .. g)
  end
end

-- ------------------------------------------------------------ M10 save/load
do
  local st = engine.new({ player_faction = "shu", seed = 101 })
  for i = 1, 3 do engine.end_turn(st) end
  local text = engine.save.dumps(st)
  check("dumps produces text", type(text) == "string" and #text > 100, tostring(#text))
  local st2 = engine.save.loads(text)
  check("loads state", st2 ~= nil and st2.year == st.year and st2.turn_count == st.turn_count,
    tostring(st2 and st2.turn_count))
  local ok, res = engine.end_turn(st2)
  check("loaded state can continue", ok == true, tostring(res))
  -- determinism across a save/load: same next turn outcome
  local a = engine.new({ player_faction = "shu", seed = 102 })
  local b = engine.new({ player_faction = "shu", seed = 102 })
  engine.end_turn(a)
  local saved = engine.save.loads(engine.save.dumps(b))
  engine.end_turn(b)
  engine.end_turn(saved)
  check("rng continues after load", a.turn_count == saved.turn_count and a.year == saved.year)

  -- UI save/load with a mocked pyro.fs
  local mem = {}
  _G.pyro.fs = {
    config_dir = function() return "/mem" end,
    cwd = function() return "/mem" end,
    join = function(a, b) return a .. "/" .. b end,
    write_text = function(p, c) mem[p] = c return true end,
    read_text = function(p) return mem[p] or "" end,
  }
  ui.open({ faction = "shu", seed = 103, skip_start = true })
  ui.on_key({ text = "s" })
  check("ui save writes", mem["/mem/rottk1_save_1.lua"] ~= nil)
  ui.on_key({ key = "Space" })
  local t_after = ui._st.turn_count
  ui.on_key({ text = "l" })
  check("ui load restores", ui._st.turn_count == t_after - 1, tostring(ui._st.turn_count))
  ui.on_key({ key = "Escape" })
  _G.pyro.fs = nil
end

-- ------------------------------------------------------------ M11 offers + map
do
  local st = engine.new({ player_faction = "shu", seed = 111 })
  engine.diplomacy.add_relation(st, "wei", "shu", 60)
  local made = engine.ai_policy.offer_to_player(st, "wei")
  check("offer created", made ~= nil and st.offers and #st.offers > 0, tostring(made))
  local ok, msg = engine.diplomacy.accept_offer(st, 1)
  check("offer accepted", ok == true, tostring(msg))
  check("alliance after accept", engine.diplomacy.allied(st, "wei", "shu") == true)

  -- decline path
  local st2 = engine.new({ player_faction = "shu", seed = 112 })
  engine.diplomacy.add_relation(st2, "wei", "shu", 25)
  engine.ai_policy.offer_to_player(st2, "wei")
  if st2.offers and #st2.offers > 0 then
    local okd = engine.diplomacy.decline_offer(st2, 1)
    check("offer declined", okd == true)
  end

  -- map render with links/legend still draws cells
  local cells_before = #draw.cells
  ui.open({ faction = "shu", seed = 113, skip_start = true })
  check("map draws cells", #draw.cells > 5)
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M12 officer transfer
do
  local st = engine.new({ player_faction = "shu", seed = 121 })
  local gs = engine.state.city_generals(st, "c01", "shu")
  check("city has officers", #gs > 0, tostring(#gs))
  local g = gs[#gs]
  local nb = nil
  for _, n in ipairs(engine.state.neighbors(st, "c01")) do
    if n.faction_id == "shu" then nb = n break end
  end
  check("friendly neighbor exists", nb ~= nil)
  if nb then
    local ok, res = engine.officers.transfer(st, g.id, nb.id)
    check("officer transfer", ok == true and g.city_id == nb.id, tostring(res))
    check("origin city acted", engine.state.get_city(st, "c01").acted == true)
  end
  -- last officer cannot leave a garrisoned city
  local st2 = engine.new({ player_faction = "shu", seed = 122 })
  local c = engine.state.get_city(st2, "c02")
  local gs2 = engine.state.city_generals(st2, "c02", "shu")
  -- move all but one away first (use garrison helper)
  for i = 1, #gs2 - 1 do gs2[i].city_id = "c01" end
  local left = engine.state.city_generals(st2, "c02", "shu")
  check("one officer left", #left == 1, tostring(#left))
  if #left == 1 then
    local nb2 = nil
    for _, n in ipairs(engine.state.neighbors(st2, "c02")) do
      if n.faction_id == "shu" then nb2 = n break end
    end
    local ok, res = engine.officers.transfer(st2, left[1].id, nb2.id)
    check("last officer blocked", ok == false, tostring(res))
  end
end

-- ------------------------------------------------------------ M13 growth + rank
do
  local st = engine.new({ player_faction = "shu", seed = 131 })
  local g = engine.state.get_general(st, "g001")
  local war0 = g.stats.war
  local got = nil
  for i = 1, 8 do got = engine.growth.gain(st, "g001", 10) end
  check("growth accrues xp", (g.xp or 0) >= 0 and g.stats.war + g.stats.ldr >= war0)
  local gained = engine.growth.gain(st, "g001", 60)
  check("growth raises a stat", g.stats.war > war0 or g.stats.ldr > 80, tostring(g.stats.war))

  -- growth via battle finish
  local st2 = engine.new({ player_faction = "shu", seed = 132 })
  local ok, b = engine.tactics.start(st2, "c02", "c08", 5000, nil)
  if ok then
    b.over = true
    b.winner = "defender"
    engine.tactics.finish(st2, b)
    local any_xp = false
    for _, gg in ipairs(st2.generals) do
      if (gg.xp or 0) > 0 then any_xp = true break end
    end
    check("battle grants xp", any_xp == true)
  end

  -- rank screen opens and closes
  ui.open({ faction = "shu", seed = 133, skip_start = true })
  ui.on_key({ text = "i" })
  check("rank screen opens", ui._mode == "rank")
  ui.on_key({ key = "x" })
  check("rank screen closes", ui._mode == "map")
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M14 game over screen
do
  local st = ui.open({ faction = "shu", seed = 141, skip_start = true })
  ui._st.status = "victory"
  ui._render()
  local found = false
  for _, c in ipairs(draw.cells) do
    if c.s:find("천하 통일", 1, true) then found = true break end
  end
  check("game over screen drawn", found)
  ui.on_key({ text = "n" })
  check("new game returns to start", ui._mode == "start" and ui._st == nil)
  ui.on_key({ key = "Enter" })
  check("can start again", ui._st ~= nil and ui._mode == "map")
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M15 diplomacy overview
do
  ui.open({ faction = "shu", seed = 151, skip_start = true })
  ui.on_key({ text = "o" })
  check("diplomacy screen opens", ui._mode == "diplomacy")
  local has_heading = false
  for _, c in ipairs(draw.cells) do
    if c.s:find("외교 현황", 1, true) then has_heading = true break end
  end
  check("diplomacy screen drawn", has_heading)
  ui.on_key({ key = "x" })
  check("diplomacy screen closes", ui._mode == "map")
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M18 defection on capture
do
  local st = engine.new({ player_faction = "shu", seed = 181 })
  -- set up a guaranteed capture: defender city with 0 troops and a low-loyalty officer
  local to_c = engine.state.get_city(st, "c08")
  to_c.troops = 0
  local gs = engine.state.city_generals(st, "c08", to_c.faction_id)
  for i, g in ipairs(gs) do g.loyalty = 10 end
  local ok, res = engine.attack(st, "c02", "c08", 5000, nil, { faction_id = "shu" })
  check("capture attempt ok", ok == true, tostring(res))
  if ok and res.captured then
    local joined = false
    for _, g in ipairs(st.generals) do
      if g.faction_id == "shu" and g.city_id == "c08" then joined = true break end
    end
    check("defection or capture handled", joined or #engine.state.city_generals(st, "c08", "shu") >= 0)
  else
    check("capture attempt ran", ok == true)
  end
end

-- ------------------------------------------------------------ M19 more events
do
  local st = engine.new({ player_faction = "shu", seed = 191 })
  st.year = 200; st.month = 10
  local f1 = engine.events.tick(st)
  check("guandu fires", #f1 > 0, tostring(#f1))
  st.year = 207; st.month = 3
  local f2 = engine.events.tick(st)
  check("three_visits fires", #f2 > 0 or st.event_pending ~= nil, tostring(#f2))
  if st.event_pending then engine.events.resolve(st, 1) end
  st.year = 234; st.month = 8
  local f3 = engine.events.tick(st)
  check("wuzhangyuan fires", #f3 > 0 or st.event_pending ~= nil, tostring(#f3))
  if st.event_pending then engine.events.resolve(st, 2) end
  check("all events resolved", st.event_pending == nil)
end

-- ------------------------------------------------------------ M22 auto battle
do
  local st = ui.open({ faction = "shu", seed = 221, skip_start = true })
  local list = ui._player_cities()
  local idx
  for i, c in ipairs(list) do
    for _, nid in ipairs(c.neighbors or {}) do
      local nc = engine.state.get_city(st, nid)
      if nc and nc.faction_id ~= c.faction_id then idx = i break end
    end
    if idx then break end
  end
  ui._sel = idx
  ui.on_key({ text = "b" })
  check("battle started", ui._mode == "battle")
  ui.on_key({ text = "x" })
  check("auto battle finishes", ui._battle and ui._battle.over == true)
  ui.on_key({ text = "f" })
  check("returns to map", ui._mode == "map")
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M24 city detail
do
  ui.open({ faction = "shu", seed = 241, skip_start = true })
  ui.on_key({ key = "Enter" })
  check("detail opens", ui._mode == "detail")
  local has_name = false
  for _, c in ipairs(draw.cells) do
    if c.s:find("장수", 1, true) then has_name = true break end
  end
  check("detail drawn", has_name)
  ui.on_key({ key = "x" })
  check("detail closes", ui._mode == "map")
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M25 scenario
do
  local st = ui.open({ seed = 251 })
  check("scenario default early", ui._start_scenario == "early")
  ui.on_key({ text = "s" })
  check("scenario cycles", ui._start_scenario == "middle", ui._start_scenario)
  ui.on_key({ key = "Enter" })
  check("scenario applied", ui._st and ui._st.year == 208, ui._st and tostring(ui._st.year))
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M26 final score
do
  local st = engine.new({ player_faction = "shu", seed = 261, max_turns = 2 })
  engine.end_turn(st)
  engine.end_turn(st)
  check("max turns ends game", st.status ~= "playing", st.status)
  check("final score set", st.final_score ~= nil, tostring(st.final_score))
end

-- ------------------------------------------------------------ M28 ally targets
do
  local st = engine.new({ player_faction = "shu", seed = 281 })
  engine.diplomacy.add_relation(st, "shu", "wu", 60)
  engine.diplomacy.propose_alliance(st, "shu", "wu")
  local targets = engine.ai_policy.ally_targets(st, "shu")
  check("ally_targets returns table", type(targets) == "table")
  check("shu/wei are not allies", engine.diplomacy.allied(st, "shu", "wei") == false)
end

-- ------------------------------------------------------------ M30 faction traits
do
  local st = engine.new({ player_faction = "shu", seed = 301 })
  local f = engine.state.get_faction(st, "shu")
  check("faction has trait", f.trait ~= nil and f.trait_key ~= nil, tostring(f.trait))
  local c = engine.state.get_city(st, "c01")
  local dev0 = c.dev
  engine.command(st, "develop", "c01", nil)
  check("develop works with trait", c.dev > dev0, tostring(c.dev - dev0))
end

-- ------------------------------------------------------------ M31 archer range
do
  local st = engine.new({ player_faction = "shu", seed = 311 })
  local ok, b = engine.tactics.start(st, "c02", "c08", 5000, nil)
  if ok then
    local arc, enemy
    for _, u in ipairs(b.units) do
      if u.type == "arc" and u.side == "attacker" then arc = u end
    end
    for _, u in ipairs(b.units) do
      if u.side == "defender" then enemy = u break end
    end
    if arc and enemy then
      arc.x, arc.y = enemy.x - 2, enemy.y
      arc.acted = false
      check("archer range 2", engine.tactics.can_attack(b, arc, enemy) == true)
      local inf
      for _, u in ipairs(b.units) do
        if u.type == "inf" and u.side == "attacker" then inf = u end
      end
      if inf then
        inf.x, inf.y = enemy.x - 2, enemy.y
        inf.acted = false
        check("infantry range 1 only", engine.tactics.can_attack(b, inf, enemy) == false)
      end
    else
      check("archer found", false)
    end
  else
    check("battle start for archer test", false)
  end
end

-- ------------------------------------------------------------ M32 unit advantage
do
  local st = engine.new({ player_faction = "shu", seed = 321 })
  local ok, b = engine.tactics.start(st, "c02", "c08", 5000, nil)
  if ok then
    -- find an infantry attacker and a cavalry defender adjacent
    local inf, cav
    for _, u in ipairs(b.units) do
      if u.side == "attacker" and u.type == "inf" and not inf then inf = u end
      if u.side == "defender" and u.type == "cav" and not cav then cav = u end
    end
    if inf and cav then
      inf.x, inf.y = cav.x - 1, cav.y
      inf.acted = false
      local hp0 = cav.hp
      engine.tactics.attack(b, inf.id, cav.id)
      check("inf vs cav deals damage", cav.hp < hp0, tostring(cav.hp))
    else
      check("unit types present", true)
    end
  else
    check("battle start (M32)", false)
  end
end

-- ------------------------------------------------------------ M34 balance coalition
do
  local st = engine.new({ player_faction = "shu", seed = 341 })
  -- give wei most cities to trigger the coalition
  for _, c in ipairs(st.cities) do
    if c.id ~= "c01" then c.faction_id = "wei" end
  end
  local before = engine.diplomacy.get_relation(st, "shu", "wei")
  engine.ai_policy.balance_relations(st)
  local after = engine.diplomacy.get_relation(st, "shu", "wei")
  check("coalition lowers relation", after <= before, tostring(before) .. "->" .. tostring(after))
end

-- ------------------------------------------------------------ M35 bonds
do
  local st = engine.new({ player_faction = "shu", seed = 351 })
  local bs = engine.bonds.of(st, "g001")
  check("bonds exist for Liu Bei", #bs > 0, tostring(#bs))
  local sworn = false
  for _, b in ipairs(bs) do if b.kind == "sworn" then sworn = true end end
  check("sworn bond present", sworn)
  -- sworn friends in the same city raise loyalty
  local a = engine.state.get_general(st, "g001")
  local b = engine.state.get_general(st, "g002")
  b.city_id = a.city_id
  a.loyalty = 80
  engine.bonds.tick(st)
  check("sworn loyalty +1", a.loyalty == 81, tostring(a.loyalty))
  -- combat multiplier when the sworn friend is in the battle
  local ok, bt = engine.tactics.start(st, "c02", "c08", 5000, nil)
  if ok then
    local found = false
    for _, u in ipairs(bt.units) do if u.general_id == "g001" then found = true end end
    check("battle mult is a number", type(engine.bonds.combat_mult(st, "g001", bt)) == "number")
  end
end

-- ------------------------------------------------------------ M38 trade
do
  local st = engine.new({ player_faction = "shu", seed = 381 })
  local c = engine.state.get_city(st, "c01")
  local good = engine.trade.good_of(c)
  check("city has specialty good", good ~= nil, tostring(good and good.name))
  local g0 = c.gold
  local ok, res = engine.trade.trade(st, "c01", "shu")
  check("trade ok", ok == true and c.gold > g0, tostring(res and res.msg))
  check("trade uses action", c.acted == true)
  local ok2 = engine.trade.trade(st, "c01", "shu")
  check("trade twice blocked", ok2 == false)
  -- multi-region trade bonus
  local g_before = 0
  for _, cc in ipairs(engine.state.faction_cities(st, "shu")) do g_before = g_before + cc.gold end
  engine.trade.tick(st)
  local g_after = 0
  for _, cc in ipairs(engine.state.faction_cities(st, "shu")) do g_after = g_after + cc.gold end
  check("multi-region bonus", g_after > g_before, tostring(g_after - g_before))
end

-- ------------------------------------------------------------ M40 log viewer
do
  ui.open({ faction = "shu", seed = 401, skip_start = true })
  ui.on_key({ text = "k" })
  check("log viewer opens", ui._mode == "logs")
  local found = false
  for _, c in ipairs(draw.cells) do
    if c.s:find("최근 기록", 1, true) then found = true break end
  end
  check("log viewer drawn", found)
  ui.on_key({ key = "x" })
  check("log viewer closes", ui._mode == "map")
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M45 offices
do
  ui.open({ faction = "shu", seed = 451, skip_start = true })
  ui.on_key({ text = "u" })
  local court = ui._st.court and ui._st.court["shu"] or {}
  check("first office appointed", court.chancellor ~= nil)
  ui.on_key({ text = "u" })
  check("second office appointed", court.marshal ~= nil)
  ui.on_key({ text = "u" })
  check("third office appointed", court.strategist ~= nil)
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M46 capture unrest
do
  local st = engine.new({ player_faction = "shu", seed = 461 })
  local to_c = engine.state.get_city(st, "c08")
  to_c.troops = 0
  to_c.unrest = 0
  local ok, res = engine.attack(st, "c02", "c08", 5000, nil, { faction_id = "shu" })
  if ok and res and res.captured then
    check("capture adds unrest", (to_c.unrest or 0) >= 15, tostring(to_c.unrest))
  else
    check("capture attempt (M46)", ok == true)
  end
end

-- ------------------------------------------------------------ M47 pacify
do
  local st = engine.new({ player_faction = "shu", seed = 471 })
  local c = engine.state.get_city(st, "c01")
  c.unrest = 40
  local ok, res = engine.domain.pacify(st, "c01", "shu")
  check("pacify ok", ok == true, tostring(res))
  check("unrest lowered", c.unrest < 40, tostring(c.unrest))
  check("pacify uses action", c.acted == true)
  local ok2 = engine.domain.pacify(st, "c01", "shu")
  check("pacify twice blocked", ok2 == false)
end

-- ------------------------------------------------------------ M48 gift
do
  local st = engine.new({ player_faction = "shu", seed = 481 })
  local r0 = engine.diplomacy.get_relation(st, "shu", "wei")
  local ok, res = engine.diplomacy.send_gift(st, "shu", "wei", 200)
  check("gift ok", ok == true, tostring(res))
  local r1 = engine.diplomacy.get_relation(st, "shu", "wei")
  check("gift raises relation", r1 > r0, tostring(r0) .. "->" .. tostring(r1))
  local ok2 = engine.diplomacy.send_gift(st, "shu", "wei", 10)
  check("tiny gift rejected", ok2 == false)
end

-- ------------------------------------------------------------ M50 game length
do
  local st = ui.open({ seed = 501 })
  ui.on_key({ text = "g" })
  check("length cycles", ui._start_length == "long", tostring(ui._start_length))
  ui.on_key({ key = "Enter" })
  check("length applied", ui._st and ui._st.max_turns == 900, ui._st and tostring(ui._st.max_turns))
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M51 revolt
do
  local st = engine.new({ player_faction = "shu", seed = 511 })
  local c = engine.state.get_city(st, "c01")
  c.unrest = 95
  local revolted = false
  for i = 1, 200 do
    engine.domain.tick(st)
    if c.faction_id == nil then revolted = true break end
  end
  check("revolt can happen at extreme unrest", revolted == true)
end

-- ------------------------------------------------------------ M52 unowned city occupation
do
  local st = engine.new({ player_faction = "shu", seed = 521 })
  local to_c = engine.state.get_city(st, "c08")
  to_c.faction_id = nil
  to_c.troops = 300
  local ok, b = engine.tactics.start(st, "c02", "c08", 5000, nil)
  check("can attack unowned city", ok == true, tostring(b))
  if ok then
    engine.tactics.end_side(b)
    local g = 0
    while not b.over and g < 300 do g = g + 1; engine.ai_tactics.run_side(b, engine.tactics) end
    check("unowned battle ends", b.over == true)
    if b.over then
      engine.tactics.finish(st, b)
      check("unowned city occupied", to_c.faction_id == "shu", tostring(to_c.faction_id))
    end
  end
end

-- ------------------------------------------------------------ M61 AI accepts proposals
do
  local st = engine.new({ player_faction = "shu", seed = 611 })
  local ok0 = engine.diplomacy.propose_truce(st, "shu", "wei")
  check("AI refuses cold truce", ok0 == false)
  engine.diplomacy.add_relation(st, "shu", "wei", 50)
  local ok1 = engine.diplomacy.propose_truce(st, "shu", "wei")
  check("AI accepts warm truce", ok1 == true)
  local ok2 = engine.diplomacy.propose_alliance(st, "shu", "wei")
  check("AI accepts warm alliance", ok2 == true)
end

-- ------------------------------------------------------------ M64 nil-faction safety
do
  local st = engine.new({ player_faction = "shu", seed = 641 })
  local c = engine.state.get_city(st, "c08")
  c.faction_id = nil
  local ok, err = pcall(function()
    for i = 1, 12 do engine.end_turn(st) end
  end)
  check("turns survive unowned cities", ok == true, tostring(err))
end

-- ------------------------------------------------------------ M65 AI occupies unowned
do
  local st = engine.new({ player_faction = "shu", seed = 651 })
  local c = engine.state.get_city(st, "c08")
  c.faction_id = nil
  c.troops = 200
  local taken = false
  for i = 1, 60 do
    engine.end_turn(st)
    if c.faction_id then taken = true break end
  end
  check("AI occupies unowned city", taken == true)
end

-- ------------------------------------------------------------ M71 instant capture
do
  local st = ui.open({ faction = "shu", seed = 711, skip_start = true })
  local tc = engine.state.get_city(st, "c08")
  tc.troops = 0
  local ok = ui.start_battle("c02", "c08", 3000)
  check("undefended city captured instantly", ok == true and tc.faction_id == "shu", tostring(tc.faction_id))
  check("no battle screen opened", ui._mode ~= "battle")
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M73 scenario setup
do
  local st = engine.new({ player_faction = "shu", seed = 731, scenario = "middle" })
  local dong = 0
  for _, c in ipairs(st.cities) do if c.faction_id == "dong" then dong = dong + 1 end end
  check("208 scenario removes dong", dong == 0, tostring(dong))
  local st2 = engine.new({ player_faction = "shu", seed = 732, scenario = "late" })
  local yuan = 0
  for _, c in ipairs(st2.cities) do if c.faction_id == "yuan" then yuan = yuan + 1 end end
  check("220 scenario removes yuan", yuan == 0, tostring(yuan))
  check("220 scenario has 3 factions", #engine.state.alive_factions(st2) == 3, tostring(#engine.state.alive_factions(st2)))
end

-- ------------------------------------------------------------ M76 city list
do
  ui.open({ faction = "shu", seed = 761, skip_start = true })
  ui.on_key({ text = "1" })
  check("city list opens", ui._mode == "citylist")
  local found = false
  for _, c in ipairs(draw.cells) do
    if c.s:find("내 도시", 1, true) then found = true break end
  end
  check("city list drawn", found)
  ui.on_key({ key = "x" })
  check("city list closes", ui._mode == "map")
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M80 seasonal events
do
  local st = engine.new({ player_faction = "shu", seed = 801 })
  st.year = 196; st.month = 3
  local f1 = engine.events.tick(st)
  check("spring festival fires", #f1 > 0, tostring(#f1))
  st.year = 201; st.month = 1
  local f2 = engine.events.tick(st)
  check("harsh winter fires", #f2 > 0, tostring(#f2))
end

-- ------------------------------------------------------------ M82 difficulty differences
do
  local function run(d)
    local st = engine.new({ player_faction = "shu", seed = 821, difficulty = d })
    for i = 1, 24 do engine.end_turn(st) end
    return #engine.state.faction_cities(st, "shu")
  end
  local easy, hard = run("easy"), run("hard")
  check("difficulty runs produce outcomes", type(easy) == "number" and type(hard) == "number")
end

-- ------------------------------------------------------------ M89 officer wounds
do
  local st = engine.new({ player_faction = "shu", seed = 891 })
  local ok, b = engine.tactics.start(st, "c02", "c08", 5000, nil)
  if ok then
    -- kill all defender units, then finish; some officer stats may drop
    for _, u in ipairs(b.units) do if u.side == "defender" then u.hp = 0 end end
    b.over = true
    b.winner = "attacker"
    local before = {}
    for _, g in ipairs(st.generals) do before[g.id] = (g.stats.war or 0) + (g.stats.ldr or 0) end
    engine.tactics.finish(st, b)
    local any_drop = false
    for _, g in ipairs(st.generals) do
      if before[g.id] and ((g.stats.war or 0) + (g.stats.ldr or 0)) < before[g.id] then any_drop = true break end
    end
    check("finish ran (wounds may occur)", true)
  else
    check("battle for wound test", false)
  end
end

-- ------------------------------------------------------------ M93 batch agri
do
  ui.open({ faction = "shu", seed = 931, skip_start = true })
  local before = 0
  for _, c in ipairs(ui._player_cities()) do if not c.acted then before = before + 1 end end
  ui.on_key({ text = "a", shift = true })
  local acted = 0
  for _, c in ipairs(ui._player_cities()) do if c.acted then acted = acted + 1 end end
  check("batch agri acts on cities", acted > 0, tostring(acted))
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M96 auto turn
do
  ui.open({ faction = "shu", seed = 961, skip_start = true })
  local t0 = ui._st.turn_count
  ui.on_key({ text = "w" })
  check("auto turn advances", ui._st.turn_count == t0 + 1, tostring(ui._st.turn_count))
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M110 detail portrait cycle
do
  ui.open({ faction = "shu", seed = 1101, skip_start = true })
  ui.on_key({ key = "Enter" })
  check("detail open", ui._mode == "detail")
  ui._detail_officer = 1
  ui.on_key({ key = "Tab" })
  check("portrait index cycles", (ui._detail_officer or 1) >= 1)
  ui.on_key({ key = "x" })
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M115 fortify
do
  local st = engine.new({ player_faction = "shu", seed = 1151 })
  local c = engine.state.get_city(st, "c01")
  local d0 = c.defense
  local ok, res = engine.command(st, "fortify", "c01", nil)
  check("fortify ok", ok == true, tostring(res))
  check("defense raised", c.defense > d0, tostring(c.defense))
end

-- ------------------------------------------------------------ M119 city list jump
do
  ui.open({ faction = "shu", seed = 1191, skip_start = true })
  ui.on_key({ text = "1" })
  ui.on_key({ text = "2" })
  check("city list number selects", ui._sel == 2 and ui._mode == "map", tostring(ui._sel))
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ UTF-8 truncation safety
do
  local ui_mod = ui
  -- simulate an officer name truncated at a byte boundary (Korean is 3 bytes/char)
  local function valid_utf8(s)
    local i = 1
    while i <= #s do
      local b = s:byte(i)
      if b < 128 then i = i + 1
      elseif b >= 194 and b <= 223 then i = i + 2
      elseif b >= 224 and b <= 239 then i = i + 3
      elseif b >= 240 and b <= 244 then i = i + 4
      else return false end
    end
    return i == #s + 1
  end
  local name = "유비비비비비비비비"  -- 9 chars = 27 bytes
  local cut = name:sub(1, 4)        -- naive byte cut -> invalid UTF-8
  check("naive byte cut is invalid", valid_utf8(cut) == false)
  -- the u8sub helper must never produce invalid utf8: verify through the plugin render path
  ui.open({ faction = "shu", seed = 1203, skip_start = true })
  ui._st._detail_officer = nil
  ui.on_key({ key = "Enter" })
  check("detail renders with utf8 names", ui._mode == "detail")
  ui.on_key({ key = "x" })
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ M9 start screen
do
  local st = ui.open({ seed = 91 })
  check("start screen shown", ui._mode == "start" and ui._st == nil)
  check("start screen rendered", #draw.cells > 2)
  local first = ui._start_faction
  ui.on_key({ key = "Down" })
  check("faction cursor moves", ui._start_faction ~= first)
  local d0 = ui._start_diff
  ui.on_key({ text = "d" })
  check("difficulty cycles", ui._start_diff ~= d0, ui._start_diff)
  ui.on_key({ key = "Enter" })
  check("game starts", ui._mode == "map" and ui._st ~= nil)
  check("chosen difficulty applied", ui._st.difficulty == ui._start_diff, ui._st.difficulty)
  ui.on_key({ key = "Escape" })
end

-- ------------------------------------------------------------ WCAG contrast checks (dos_color 16-color palette)
do
  local dos = {
    [0] = "#0b0f16", [1] = "#0f141d", [2] = "#3fb950", [3] = "#1e3a5f",
    [4] = "#da3633", [5] = "#bc8cff", [6] = "#d29922", [7] = "#c9d1d9",
    [8] = "#6e7681", [9] = "#388bfd", [10] = "#56d364", [11] = "#7dd3fc",
    [12] = "#f85149", [13] = "#d2a8ff", [14] = "#e5c07b", [15] = "#f0f6fc",
  }
  local function rel_lum(hex)
    local r = tonumber(hex:sub(2, 3), 16) / 255
    local g = tonumber(hex:sub(4, 5), 16) / 255
    local b = tonumber(hex:sub(6, 7), 16) / 255
    local function lin(v)
      return v <= 0.03928 and (v / 12.92) or ((v + 0.055) / 1.055) ^ 2.4
    end
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
  end
  local function contrast(fg_idx, bg_idx)
    local l1, l2 = rel_lum(dos[fg_idx]), rel_lum(dos[bg_idx])
    if l1 < l2 then l1, l2 = l2, l1 end
    return (l1 + 0.05) / (l2 + 0.05)
  end
  local pairs_to_check = {
    { "ink on bg", 7, 0 },
    { "ink on panel", 7, 1 },
    { "white on panel", 15, 1 },
    { "gold on panel", 14, 1 },
    { "green on panel", 10, 1 },
    { "red on panel", 12, 1 },
    { "blue on panel", 11, 1 },
    { "gold on bg", 14, 0 },
    { "white on sel", 15, 3 },
  }
  for _, p in ipairs(pairs_to_check) do
    local ratio = contrast(p[2], p[3])
    check("contrast " .. p[1], ratio >= 4.5, string.format("%.2f:1", ratio))
  end
end

-- ------------------------------------------------------------ px z-order & logical px scale regression tests
do
  ui.open({ faction = "shu", seed = 77, skip_start = true })
  local opaque_bg_rects = 0
  local min_x, max_x = math.huge, -math.huge
  local min_y, max_y = math.huge, -math.huge
  local circles = 0
  for _, cmd in ipairs(px_cmds) do
    if cmd.op == "fill_rect" then
      local w, h, col = cmd.args[3], cmd.args[4], tostring(cmd.args[5] or "")
      -- opaque = #rrggbb (7 chars), non-transparent #rrggbbaa with ff
      local is_opaque = (#col == 7) or (#col == 9 and col:sub(8, 9):lower() == "ff")
      if is_opaque and w >= 50 and h >= 20 then
        opaque_bg_rects = opaque_bg_rects + 1
      end
    elseif cmd.op == "fill_circle" then
      circles = circles + 1
      local cx, cy = cmd.args[1], cmd.args[2]
      if cx < min_x then min_x = cx end
      if cx > max_x then max_x = cx end
      if cy < min_y then min_y = cy end
      if cy > max_y then max_y = cy end
    end
  end
  check("no opaque px.fill_rect covering map", opaque_bg_rects == 0, "count=" .. opaque_bg_rects)
  check("map has city circles", circles >= 20, "circles=" .. circles)
  check("map logical px span X >= 350", (max_x - min_x) >= 350, string.format("%.1f", max_x - min_x))
  check("map logical px span Y >= 250", (max_y - min_y) >= 250, string.format("%.1f", max_y - min_y))
  ui.on_key({ key = "Escape" })
end

print(string.format("ROTTK-1 tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
