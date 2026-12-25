-- tests/run_p91_roster_coverage.lua — P91: Narrative Coverage, Duplicate-Key & Reachability Audit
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
  if type(s) ~= "string" then return true end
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

local traits_data = require("data.traits")
local enc_data = require("data.encounter_lines")
local dh_data = require("data.dialogue_hooks")
local em_data = require("data.emergent_lines")
local dm_data = require("data.domestic_lines")
local nov_data = require("data.novel_events")
local dlg_data = require("data.dialogues")

local engine = require("engine")
local pers = engine.personality
local st = engine.new({ scenario = "s190", player_faction = "shu", seed = 9101 })
local snap = {}
for _, g in ipairs(st.generals) do
  snap[g.id] = {}
  for _, ax in ipairs(pers.AXES) do snap[g.id][ax] = g.traits[ax] end
end

-- Collect the 129 curated officers from data.traits.FAMOUS
local curated = {}
local curated_set = {}
for name in pairs(traits_data.FAMOUS or {}) do
  curated[#curated + 1] = name
  curated_set[name] = true
end
table.sort(curated)
check("curated roster count == 129", #curated == 129, tostring(#curated))

-- 1. Check duplicate symmetric pair keys in data/encounter_lines.lua (table-level + source-level scan)
local enc_pair_count = 0
local seen_canon = {}
local dup_pairs = {}
for k in pairs(enc_data.PAIRS or {}) do
  enc_pair_count = enc_pair_count + 1
  local a, b = tostring(k):match("^([^|]+)|([^|]+)$")
  if a and b then
    local canon = (a < b) and (a .. "|" .. b) or (b .. "|" .. a)
    if seen_canon[canon] then
      dup_pairs[#dup_pairs + 1] = canon
    else
      seen_canon[canon] = true
    end
  end
end
-- Also scan raw source for duplicate pair_key("a", "b") declarations
local src_dups = {}
local fh = io.open("data/encounter_lines.lua", "r")
if fh then
  local src_seen = {}
  local lineno = 0
  for line in fh:lines() do
    lineno = lineno + 1
    local a, b = line:match('pair_key%(%"([^"]+)%"%s*,%s*%"([^"]+)%"%)')
    if a and b then
      local canon = (a < b) and (a .. "|" .. b) or (b .. "|" .. a)
      if src_seen[canon] then
        src_dups[#src_dups + 1] = string.format("%s (L%d vs L%d)", canon, src_seen[canon], lineno)
      else
        src_seen[canon] = lineno
      end
    end
  end
  fh:close()
end
print(string.format("[p91] encounter_lines pairs=%d table_dups=%d source_dups=%d",
  enc_pair_count, #dup_pairs, #src_dups))
if #src_dups > 0 then
  print("[p91] source duplicate symmetric pair_keys:")
  for i = 1, math.min(20, #src_dups) do
    print("  - " .. src_dups[i])
  end
end
check("zero table-level duplicate symmetric keys in encounter_lines", #dup_pairs == 0, tostring(#dup_pairs))
check("zero source-level duplicate symmetric keys in encounter_lines", #src_dups == 0, tostring(#src_dups))

-- 2. Check 129/129 curated officers present in dialogue_hooks, emergent_lines, domestic_lines
local function check_pool(label, tbl)
  local missing = {}
  for _, name in ipairs(curated) do
    if tbl[name] == nil then
      missing[#missing + 1] = name
    end
  end
  check("129/129 curated officers in " .. label, #missing == 0,
    string.format("missing=%d sample=%s", #missing, table.concat(missing, ",", 1, math.min(5, #missing))))
end
check_pool("dialogue_hooks.FAMOUS", dh_data.FAMOUS or {})
check_pool("emergent_lines.FAMOUS", em_data.FAMOUS or {})
check_pool("domestic_lines.FAMOUS", dm_data.FAMOUS or {})

-- 3. Count occurrences per curated officer across encounter_lines, novel_events, dialogues
local counts = {}
for _, name in ipairs(curated) do
  counts[name] = { enc = 0, nov = 0, dlg = 0, total = 0 }
end

for k in pairs(enc_data.PAIRS or {}) do
  local a, b = tostring(k):match("^([^|]+)|([^|]+)$")
  if a and counts[a] then counts[a].enc = counts[a].enc + 1 end
  if b and counts[b] then counts[b].enc = counts[b].enc + 1 end
end

for _, ev in ipairs(nov_data or {}) do
  local seen = {}
  local function bump(n)
    if n and counts[n] and not seen[n] then
      seen[n] = true
      counts[n].nov = counts[n].nov + 1
    end
  end
  bump(ev.speaker)
  bump(ev.listener)
  for _, rn in ipairs(ev.required_generals or {}) do bump(rn) end
  for _, ln in ipairs(ev.lines or {}) do bump(ln.speaker) end
end

for _, dg in ipairs(dlg_data or {}) do
  local seen = {}
  local function bump(n)
    if n and counts[n] and not seen[n] then
      seen[n] = true
      counts[n].dlg = counts[n].dlg + 1
    end
  end
  bump(dg.speaker)
  bump(dg.listener)
  for _, ln in ipairs(dg.lines or {}) do bump(ln.speaker) end
end

local ranked = {}
for _, name in ipairs(curated) do
  local c = counts[name]
  c.total = c.enc + c.nov + c.dlg
  ranked[#ranked + 1] = { name = name, enc = c.enc, nov = c.nov, dlg = c.dlg, total = c.total }
end
table.sort(ranked, function(a, b)
  if a.total ~= b.total then return a.total > b.total end
  return a.name < b.name
end)

print("[p91] TOP 10 covered curated officers:")
for i = 1, math.min(10, #ranked) do
  local r = ranked[i]
  print(string.format("  %2d. %-8s total=%3d (enc=%2d nov=%2d dlg=%2d)", i, r.name, r.total, r.enc, r.nov, r.dlg))
end

print("[p91] BOTTOM 10 covered curated officers:")
for i = math.max(1, #ranked - 9), #ranked do
  local r = ranked[i]
  print(string.format("  %2d. %-8s total=%3d (enc=%2d nov=%2d dlg=%2d)", i, r.name, r.total, r.enc, r.nov, r.dlg))
end

-- 4. Validate UTF-8 across all loaded data modules
local bad_utf8 = 0
local function scan_utf8(v, seen)
  local t = type(v)
  if t == "string" then
    if not is_valid_utf8(v) then bad_utf8 = bad_utf8 + 1 end
  elseif t == "table" then
    seen = seen or {}
    if seen[v] then return end
    seen[v] = true
    for k, val in pairs(v) do
      scan_utf8(k, seen)
      scan_utf8(val, seen)
    end
  end
end
for _, mod in ipairs({ traits_data, enc_data, dh_data, em_data, dm_data, nov_data, dlg_data }) do
  scan_utf8(mod)
end
check("all data/*.lua strings valid UTF-8", bad_utf8 == 0, tostring(bad_utf8))

-- 5. Traits strictly read-only
local mutated = 0
for _, g in ipairs(st.generals) do
  for _, ax in ipairs(pers.AXES) do
    if g.traits[ax] ~= snap[g.id][ax] then mutated = mutated + 1 end
  end
end
check("traits strictly read-only (0 mutations)", mutated == 0, tostring(mutated))

print(string.format("ROTTK-1 P91 roster coverage audit: %d passed, %d failed (curated=%d, pairs=%d, nov=%d, dlg=%d)",
  pass, fail, #curated, enc_pair_count, #(nov_data or {}), #(dlg_data or {})))
os.exit(fail == 0 and 0 or 1)
