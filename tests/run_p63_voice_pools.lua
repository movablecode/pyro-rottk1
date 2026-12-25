-- tests/run_p63_voice_pools.lua — P63 Hooks/Emergent/Domestic Voice Pools Audit (69th Suite)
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

local engine = require("engine")
local traits = require("data.traits")
local dh_data = require("data.dialogue_hooks")
local em_data = require("data.emergent_lines")
local dm_data = require("data.domestic_lines")
local pers = engine.personality
local dh = engine.dialogue_hooks
local em = engine.emergent

local famous = {}
for name in pairs(traits.FAMOUS or {}) do
  famous[#famous + 1] = name
end
table.sort(famous)
check("traits.FAMOUS == 129", #famous == 129, tostring(#famous))

local function scan_pool(pool_name, pool_tbl, expect_set)
  local orphan, empty, bad_utf8, placeholder, lines_n = 0, 0, 0, 0, 0
  local valid_name = {}
  for _, n in ipairs(famous) do valid_name[n] = true end
  for k, v in pairs(pool_tbl or {}) do
    if not valid_name[k] then orphan = orphan + 1 end
    local function check_str(s)
      if type(s) ~= "string" then return end
      lines_n = lines_n + 1
      local trimmed = (s:gsub("^%s+", ""):gsub("%s+$", ""))
      if trimmed == "" then empty = empty + 1 end
      if not is_valid_utf8(s) then bad_utf8 = bad_utf8 + 1 end
      local low = s:lower()
      if low:find("todo", 1, true) or low:find("fixme", 1, true) or s:find("???", 1, true) then
        placeholder = placeholder + 1
      end
    end
    if type(v) == "table" then
      for _, item in pairs(v) do
        if type(item) == "string" then check_str(item)
        elseif type(item) == "table" then
          for _, s2 in pairs(item) do check_str(s2) end
        end
      end
    else
      check_str(v)
    end
  end
  local miss = 0
  for _, n in ipairs(famous) do
    if type(pool_tbl[n]) ~= "table" or next(pool_tbl[n]) == nil then miss = miss + 1 end
  end
  check(pool_name .. " covers 129/129 FAMOUS", miss == 0, tostring(miss))
  check(pool_name .. " zero orphan names", orphan == 0, tostring(orphan))
  check(pool_name .. " zero empty lines", empty == 0, tostring(empty))
  check(pool_name .. " zero broken UTF-8", bad_utf8 == 0, tostring(bad_utf8))
  check(pool_name .. " zero placeholders", placeholder == 0, tostring(placeholder))
  return lines_n
end

local dh_n = scan_pool("dialogue_hooks.FAMOUS", dh_data.FAMOUS)
local em_n = scan_pool("emergent_lines.FAMOUS", em_data.FAMOUS)
local dm_n = scan_pool("domestic_lines.FAMOUS", dm_data.FAMOUS)

-- Live API smoke across all 129 curated officers
local st = engine.new({ player_faction = "shu", seed = 6363, scenario = "s190" })
local snap = {}
for i, g in ipairs(st.generals) do
  snap[i] = {}
  for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
end

local api_bad = 0
local tested = 0
local by_name = {}
for _, g in ipairs(st.generals) do by_name[g.name] = g end
for _, name in ipairs(famous) do
  local g = by_name[name]
  if g then
    tested = tested + 1
    local ok_dh, r_dh = pcall(dh.on_battle, st, g, nil, "win", { record = false })
    if not ok_dh or type(r_dh) ~= "table" or type(r_dh.toast) ~= "string" or r_dh.toast == "" then
      api_bad = api_bad + 1
    end
    local ok_em, r_em = pcall(em.pick_axis, st, g)
    if not ok_em or type(r_em) ~= "string" or r_em == "" then
      api_bad = api_bad + 1
    end
    local ok_cb, r_cb = pcall(em.pick_combo, g)
    if not ok_cb or (r_cb ~= nil and (type(r_cb) ~= "table" or type(r_cb.line) ~= "string" or r_cb.line == "")) then
      api_bad = api_bad + 1
    end
  end
end
check("live APIs succeed for all 129 curated officers", tested == 129 and api_bad == 0,
  string.format("tested=%d bad=%d", tested, api_bad))

local mutated = 0
for i, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only", mutated == 0, tostring(mutated))

print(string.format("[p63] famous=%d dh_lines=%d em_lines=%d dm_lines=%d api_tested=%d",
  #famous, dh_n, em_n, dm_n, tested))
print(string.format("ROTTK-1 P63 voice pools audit tests (69th suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
