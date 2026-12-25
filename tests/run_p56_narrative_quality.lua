-- tests/run_p56_narrative_quality.lua — P56 Comprehensive Narrative Quality & Diversity Audit (62nd Suite)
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

local function is_placeholder(s)
  local l = s:lower()
  if l:find("todo", 1, true) or l:find("fixme", 1, true) or l:find("tbd", 1, true)
     or l:find("lorem", 1, true) or s:find("???", 1, true) then
    return true
  end
  return false
end

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local enc = require("data.encounter_lines")
local nov = require("data.novel_events")
local dlg = require("data.dialogues")
local dh = require("data.dialogue_hooks")
local em = require("data.emergent_lines")
local dm = require("data.domestic_lines")

local empty_n, bad_utf8_n, placeholder_n, short_n = 0, 0, 0, 0
local line_counts = {}
local total_texts = 0

local function scan_text(s, ctx)
  if type(s) ~= "string" then return end
  total_texts = total_texts + 1
  if trim(s) == "" then empty_n = empty_n + 1; return end
  if not is_valid_utf8(s) then bad_utf8_n = bad_utf8_n + 1 end
  if is_placeholder(s) then placeholder_n = placeholder_n + 1 end
  if #s < 3 then short_n = short_n + 1 end
  if #s >= 12 then
    line_counts[s] = (line_counts[s] or 0) + 1
  end
end

local function walk_strings(tbl, ctx, seen)
  if type(tbl) ~= "table" then return end
  seen = seen or {}
  if seen[tbl] then return end
  seen[tbl] = true
  for k, v in pairs(tbl) do
    if type(v) == "string" then
      local ks = tostring(k)
      if ks ~= "id" and ks ~= "kind" and ks ~= "side" and ks ~= "context"
         and ks ~= "hook" and ks ~= "axis" and ks ~= "task" and ks ~= "who"
         and ks ~= "speaker" and ks ~= "actor" and ks ~= "peer" and ks ~= "a" and ks ~= "b" then
        scan_text(v, ctx .. "." .. ks)
      end
    elseif type(v) == "table" then
      walk_strings(v, ctx .. "." .. tostring(k), seen)
    end
  end
end

-- 1. encounter_lines.PAIRS (may be map or array)
local pair_seen, pair_dup, pair_names = {}, 0, {}
local pair_count = 0
for pk, p in pairs(enc.PAIRS or {}) do
  pair_count = pair_count + 1
  local a, b
  if type(pk) == "string" then
    a, b = pk:match("^([^|]+)|([^|]+)$")
    if not a then a, b = pk:match("^([^:]+):([^:]+)$") end
  end
  if not a and type(p) == "table" then
    a = tostring(p.a or p[1] or "")
    b = tostring(p.b or p[2] or "")
  end
  a, b = a or tostring(pk), b or ""
  local k = (a < b) and (a .. "|" .. b) or (b .. "|" .. a)
  if type(pk) == "number" and pair_seen[k] then pair_dup = pair_dup + 1 end
  pair_seen[k] = true
  if a ~= "" then pair_names[a] = true end
  if b ~= "" then pair_names[b] = true end
end
local pair_distinct = 0
for _ in pairs(pair_names) do pair_distinct = pair_distinct + 1 end
check("encounter_lines.PAIRS count > 0", pair_count > 0, tostring(pair_count))
check("encounter_lines.PAIRS zero duplicate pair keys", pair_dup == 0, tostring(pair_dup))

-- 2. novel_events
local nov_list = nov.EVENTS or nov
local nov_ids, nov_dup, nov_names = {}, 0, {}
local nov_count = 0
for _, ev in ipairs(nov_list) do
  if type(ev) == "table" and ev.id then
    nov_count = nov_count + 1
    if nov_ids[ev.id] then nov_dup = nov_dup + 1 end
    nov_ids[ev.id] = true
    for _, ln in ipairs(ev.lines or {}) do
      if type(ln) == "table" and type(ln.speaker) == "string" then
        nov_names[ln.speaker] = true
      end
    end
  end
end
local nov_distinct = 0
for _ in pairs(nov_names) do nov_distinct = nov_distinct + 1 end
check("novel_events count > 0", nov_count > 0, tostring(nov_count))
check("novel_events zero duplicate IDs", nov_dup == 0, tostring(nov_dup))

-- 3. dialogues
local dlg_list = dlg.EVENTS or dlg
local dlg_ids, dlg_dup, dlg_names = {}, 0, {}
local dlg_count = 0
for _, ev in ipairs(dlg_list) do
  if type(ev) == "table" and ev.id then
    dlg_count = dlg_count + 1
    if dlg_ids[ev.id] then dlg_dup = dlg_dup + 1 end
    dlg_ids[ev.id] = true
    for _, ln in ipairs(ev.lines or {}) do
      if type(ln) == "table" and type(ln.speaker) == "string" then
        dlg_names[ln.speaker] = true
      end
    end
  end
end
local dlg_distinct = 0
for _ in pairs(dlg_names) do dlg_distinct = dlg_distinct + 1 end
check("dialogues count > 0", dlg_count > 0, tostring(dlg_count))
check("dialogues zero duplicate IDs", dlg_dup == 0, tostring(dlg_dup))

-- 4. Walk all 6 data files for empties, UTF-8, placeholders, reuse
walk_strings(enc, "enc")
walk_strings(nov, "nov")
walk_strings(dlg, "dlg")
walk_strings(dh, "dh")
walk_strings(em, "em")
walk_strings(dm, "dm")

check("zero empty/whitespace-only text lines", empty_n == 0, tostring(empty_n))
check("zero broken UTF-8 sequences", bad_utf8_n == 0, tostring(bad_utf8_n))
check("zero placeholder strings (TODO/FIXME/TBD/???/lorem)", placeholder_n == 0, tostring(placeholder_n))

local top_dups = {}
for s, cnt in pairs(line_counts) do
  if cnt >= 3 then top_dups[#top_dups + 1] = { s = s, cnt = cnt } end
end
table.sort(top_dups, function(a, b) if a.cnt ~= b.cnt then return a.cnt > b.cnt end; return a.s < b.s end)

print(string.format("[p56] pairs=%d (distinct=%d) novel=%d (distinct=%d) dialogues=%d (distinct=%d)",
  pair_count, pair_distinct, nov_count, nov_distinct, dlg_count, dlg_distinct))
print(string.format("[p56] total_texts=%d empty=%d bad_utf8=%d placeholder=%d short=%d repeated_3plus=%d",
  total_texts, empty_n, bad_utf8_n, placeholder_n, short_n, #top_dups))
for i = 1, math.min(5, #top_dups) do
  print(string.format("  top_dup[%d] x%d: %s", i, top_dups[i].cnt, top_dups[i].s:sub(1, 60)))
end

print(string.format("ROTTK-1 P56 narrative quality audit (62nd suite): %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
