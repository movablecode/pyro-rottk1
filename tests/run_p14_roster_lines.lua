-- tests/run_p14_roster_lines.lua — P14 Romance Roster Voice Expansion tests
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

local function is_valid_utf8(s)
  if type(s) ~= "string" then return false end
  local i, len = 1, #s
  while i <= len do
    local b = s:byte(i)
    if b < 0x80 then i = i + 1
    elseif b >= 0xC2 and b <= 0xDF then
      local b2 = s:byte(i + 1)
      if not b2 or b2 < 0x80 or b2 > 0xBF then return false end
      i = i + 2
    elseif b >= 0xE0 and b <= 0xEF then
      local b2, b3 = s:byte(i + 1), s:byte(i + 2)
      if not b2 or not b3 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF then return false end
      i = i + 3
    elseif b >= 0xF0 and b <= 0xF4 then
      local b2, b3, b4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
      if not b2 or not b3 or not b4 or b2 < 0x80 or b2 > 0xBF or b3 < 0x80 or b3 > 0xBF or b4 < 0x80 or b4 > 0xBF then return false end
      i = i + 4
    else return false end
  end
  return true
end

local generals = require("data.generals")
local dh = require("data.dialogue_hooks")
local em = require("data.emergent_lines")
local dm = require("data.domestic_lines")

local valid_names = {}
for _, g in ipairs(generals) do
  valid_names[g.name] = true
  valid_names[g.id] = true
end

-- 1. dialogue_hooks.FAMOUS >= 64, zero orphans, >= 3 valid UTF-8 lines each
local dh_cnt, dh_orphans = 0, 0
for name, lines in pairs(dh.FAMOUS) do
  dh_cnt = dh_cnt + 1
  if not valid_names[name] then
    dh_orphans = dh_orphans + 1
    check("dh.FAMOUS exists in generals.lua: " .. name, false)
  end
  check("dh.FAMOUS >= 3 lines: " .. name, type(lines) == "table" and #lines >= 3, tostring(lines and #lines))
  for i, ln in ipairs(lines or {}) do
    check("dh.FAMOUS utf8 " .. name .. "[" .. i .. "]", is_valid_utf8(ln) and #ln > 0)
  end
end
check("dialogue_hooks.FAMOUS >= 64", dh_cnt >= 64, tostring(dh_cnt))
check("dialogue_hooks.FAMOUS zero orphans", dh_orphans == 0, tostring(dh_orphans))

-- 2. emergent_lines.FAMOUS >= 64, zero orphans, valid line/followup/action_label
local em_cnt, em_orphans = 0, 0
for name, entries in pairs(em.FAMOUS) do
  em_cnt = em_cnt + 1
  if not valid_names[name] then
    em_orphans = em_orphans + 1
    check("em.FAMOUS exists in generals.lua: " .. name, false)
  end
  check("em.FAMOUS >= 1 entry: " .. name, type(entries) == "table" and #entries >= 1)
  for i, e in ipairs(entries or {}) do
    check("em.FAMOUS valid entry " .. name .. "[" .. i .. "]",
      type(e) == "table"
      and is_valid_utf8(e.line) and #e.line > 0
      and is_valid_utf8(e.followup) and #e.followup > 0
      and is_valid_utf8(e.action_label) and #e.action_label > 0)
  end
end
check("emergent_lines.FAMOUS >= 64", em_cnt >= 64, tostring(em_cnt))
check("emergent_lines.FAMOUS zero orphans", em_orphans == 0, tostring(em_orphans))

-- 3. domestic_lines.FAMOUS expanded (>= 32 officers, zero orphans)
local dm_cnt, dm_orphans = 0, 0
for name, pool in pairs(dm.FAMOUS) do
  dm_cnt = dm_cnt + 1
  if not valid_names[name] then dm_orphans = dm_orphans + 1 end
  check("dm.FAMOUS utf8 " .. name,
    is_valid_utf8(pool.success) and is_valid_utf8(pool.fail) and is_valid_utf8(pool.followup))
end
check("domestic_lines.FAMOUS >= 32", dm_cnt >= 32, tostring(dm_cnt))
check("domestic_lines.FAMOUS zero orphans", dm_orphans == 0, tostring(dm_orphans))

-- 4. Zero trait mutation calls in data files
for _, path in ipairs({ "data/dialogue_hooks.lua", "data/emergent_lines.lua", "data/domestic_lines.lua" }) do
  local f = assert(io.open(path, "r"))
  local src = f:read("*a")
  f:close()
  check("no adjust() in " .. path, src:find("%.adjust%(") == nil)
end

print(string.format("ROTTK-1 P14 roster lines tests: %d passed, %d failed (dh=%d em=%d dm=%d)",
  pass, fail, dh_cnt, em_cnt, dm_cnt))
os.exit(fail == 0 and 0 or 1)
