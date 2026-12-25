-- tests/run_p2_dialogue.lua — P2 (v0.122.1) dialogue library & engine tests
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
local input = require("src.input")
local pers = require("engine.personality")
local dlg_mod = require("engine.dialogue")
local dialogues = require("data.dialogues")

-- 1. Exports & schema integrity
check("engine.dialogue exposed", engine.dialogue == dlg_mod)
check("engine.dialogues exposed", engine.dialogues == dialogues)
check("dialogues count >= 24", #dialogues >= 24, tostring(#dialogues))

local valid_ctx = { turn = true, encounter = true, battle = true, victory = true, domestic = true, crisis = true }
local seen_ids = {}
local generic_axes = {}
for _, d in ipairs(dialogues) do
  check("unique id: " .. tostring(d.id), type(d.id) == "string" and not seen_ids[d.id])
  seen_ids[d.id] = true
  check("valid context: " .. d.id, valid_ctx[d.context] == true, tostring(d.context))
  check("title valid utf8: " .. d.id, is_valid_utf8(d.title))
  check("lines non-empty: " .. d.id, type(d.lines) == "table" and #d.lines >= 1)
  for li, ln in ipairs(d.lines or {}) do
    check("line speaker utf8 " .. d.id .. "[" .. li .. "]", is_valid_utf8(ln.speaker))
    check("line text utf8 " .. d.id .. "[" .. li .. "]", is_valid_utf8(ln.text) and #ln.text > 0)
  end
  if d.speaker == "*" and d.trait_cond and d.trait_cond.axis then
    generic_axes[d.trait_cond.axis] = true
  end
end
for _, axis in ipairs(pers.AXES) do
  check("generic dialogue covers axis: " .. axis, generic_axes[axis] == true)
end

-- 2. Candidate filtering (year, trait_cond, seen deduplication)
local st = engine.new({ seed = 1001, scenario = "s184" })
local cands_184 = dlg_mod.find_candidates(st, "turn")
check("find_candidates returns matches in 184", #cands_184 >= 1, tostring(#cands_184))

-- Verify min_year filters out future dialogues (e.g. dlg_jiangwei_loyalty_01 has min_year=215)
local saw_jiangwei_184 = false
for _, c in ipairs(cands_184) do
  if c.entry.id == "dlg_jiangwei_loyalty_01" then saw_jiangwei_184 = true end
end
check("min_year blocks 215 dialogue in 184", not saw_jiangwei_184)

st.year = 220
local cands_220 = dlg_mod.find_candidates(st, "turn")
local saw_jiangwei_220 = false
for _, c in ipairs(cands_220) do
  if c.entry.id == "dlg_jiangwei_loyalty_01" then saw_jiangwei_220 = true end
end
check("min_year allows 215 dialogue in 220", saw_jiangwei_220)

-- Seen deduplication
st.seen_dialogues = { dlg_jiangwei_loyalty_01 = true }
local cands_seen = dlg_mod.find_candidates(st, "turn")
local saw_after_seen = false
for _, c in ipairs(cands_seen) do
  if c.entry.id == "dlg_jiangwei_loyalty_01" then saw_after_seen = true end
end
check("seen_dialogues prevents repeat", not saw_after_seen)

-- 3. trigger_by_id, advance, choose (trait + loyalty actual change)
local st2 = engine.new({ seed = 2002, scenario = "s190" })
local liubei = nil
for _, g in ipairs(st2.generals) do if g.name == "유비" then liubei = g; break end end
liubei.loyalty = 90
local before_social = liubei.traits.social
local before_loy = liubei.loyalty

local active = dlg_mod.trigger_by_id(st2, "dlg_liubei_benevolence_01")
check("trigger_by_id opens dialogue", active ~= nil and st2.active_dialogue == active)
check("line_idx starts at 1", active.line_idx == 1)
check("advance moves to line 2", dlg_mod.advance(st2) == "next" and active.line_idx == 2)
check("advance at last line returns choices", dlg_mod.advance(st2) == "choices")

local ok_ch, ch = dlg_mod.choose(st2, 1)
check("choose(1) succeeds", ok_ch == true and ch ~= nil)
check("active_dialogue cleared after choose", st2.active_dialogue == nil)
check("seen_dialogues recorded after choose", st2.seen_dialogues["dlg_liubei_benevolence_01"] == true)
check("trait unchanged after choose (read-only)", liubei.traits.social == before_social,
  tostring(liubei.traits.social) .. " vs " .. tostring(before_social))
check("loyalty increased after choose", liubei.loyalty == before_loy + 2,
  liubei.loyalty .. " vs " .. before_loy)

-- 4. dismiss
dlg_mod.trigger_by_id(st2, "dlg_caocao_scheme_01")
check("dismiss closes active dialogue", dlg_mod.dismiss(st2) == true and st2.active_dialogue == nil)
check("dismiss marks seen", st2.seen_dialogues["dlg_caocao_scheme_01"] == true)

-- 5. Deterministic roll_event
local st_a = engine.new({ seed = 77777 })
local st_b = engine.new({ seed = 77777 })
local da = dlg_mod.roll_event(st_a, "turn", 1.0)
local db = dlg_mod.roll_event(st_b, "turn", 1.0)
check("roll_event triggers at chance=1.0", da ~= nil and db ~= nil)
check("roll_event is deterministic", da.id == db.id, tostring(da.id) .. " vs " .. tostring(db.id))

-- 6. input.lua mode="dialogue" integration
local ctx = input.new_ctx({ engine = engine, skip_start = true, seed = 42 })
dlg_mod.trigger_by_id(ctx.st, "dlg_liubei_benevolence_01")
ctx.mode = "dialogue"
input.on_key(ctx, "Enter", {}, true)
check("input dialogue Enter advances line", ctx.mode == "dialogue" and ctx.st.active_dialogue.line_idx == 2)
input.on_key(ctx, "1", {}, true)
check("input dialogue '1' chooses & returns to map", ctx.mode == "map" and ctx.st.active_dialogue == nil)

dlg_mod.trigger_by_id(ctx.st, "dlg_caocao_scheme_01")
ctx.mode = "dialogue"
input.on_key(ctx, "Escape", {}, true)
check("input dialogue Escape dismisses & returns to map", ctx.mode == "map" and ctx.st.active_dialogue == nil)

print(string.format("ROTTK-1 P2 dialogue tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
