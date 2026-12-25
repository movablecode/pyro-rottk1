-- tests/run_p53_plots_alliances.lua — P53 Plots Lifecycle & AI-to-AI Alliances Audit (59th Suite)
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

local engine = require("engine")
local dip = engine.diplomacy
local pers = engine.personality

-- 1. Verify active_plots is rebuilt (not leaking/growing unbounded) over 80 turns
for _, sc in ipairs({ "s190", "s208" }) do
  local st = engine.new({ player_faction = "shu", seed = 5300, scenario = sc })
  local snap = {}
  for i, g in ipairs(st.generals) do
    snap[i] = {}
    for _, ax in ipairs(pers.AXES) do snap[i][ax] = g.traits[ax] end
  end

  local max_plots = 0
  local ally_ever = 0
  local truce_ever = 0
  local min_rel, max_rel = 999, -999
  local turns_run = 0
  for t = 1, 80 do
    if st.status ~= "playing" then break end
    engine.end_turn(st)
    turns_run = t
    local pn = #(st.active_plots or {})
    if pn > max_plots then max_plots = pn end
    for _, d in pairs(st.diplomacy or {}) do
      if type(d) == "table" then
        if d.alliance and (d.alliance_until or 0) >= (st.turn_count or 0) then ally_ever = ally_ever + 1 end
        if (d.truce_until or 0) >= (st.turn_count or 0) then truce_ever = truce_ever + 1 end
      end
    end
    for _, v in pairs(st.relations or {}) do
      if v < min_rel then min_rel = v end
      if v > max_rel then max_rel = v end
    end
  end

  print(string.format("[p53 %s] T%d max_plots=%d end_plots=%d ally_turns=%d truce_turns=%d rel=%d..%d",
    sc, turns_run, max_plots, #(st.active_plots or {}), ally_ever, truce_ever, min_rel, max_rel))

  check(sc .. " active_plots stays bounded (<= #generals)", max_plots <= #st.generals, tostring(max_plots))
  check(sc .. " relations stay bounded -100..100", min_rel >= -100 and max_rel <= 100)
  check(sc .. " natural truces form over 80 turns", truce_ever > 0, tostring(truce_ever))

  local mutated = 0
  for i, g in ipairs(st.generals) do
    for _, ax in ipairs(pers.AXES) do
      if g.traits[ax] ~= snap[i][ax] then mutated = mutated + 1 end
    end
  end
  check(sc .. " traits strictly read-only", mutated == 0, tostring(mutated))
end

-- 2. Verify AI-to-AI alliance forms naturally via dip.tick when truced & friendly
local st_a = engine.new({ player_faction = "shu", seed = 5350, scenario = "s190" })
dip.init(st_a)
dip.add_relation(st_a, "wei", "wu", -dip.get_relation(st_a, "wei", "wu") + 42)
st_a.diplomacy["wei|wu"] = { truce_until = (st_a.turn_count or 0) + 12 }
local formed = false
for _ = 1, 20 do
  dip.tick(st_a)
  if dip.allied(st_a, "wei", "wu") then formed = true; break end
end
check("AI-to-AI alliance forms naturally via dip.tick", formed == true)

print(string.format("ROTTK-1 P53 plots & alliances tests: %d passed, %d failed", pass, fail))
os.exit(fail == 0 and 0 or 1)
