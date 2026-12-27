package.path = "./?.lua;./?/init.lua;" .. package.path
local sa = require("data.scene_art")
local nov = require("data.novel_events")
local function esc(s) return tostring(s):gsub('\\','\\\\'):gsub('"','\\"'):gsub('\n','\\n'):gsub('\t','\\t') end
local ev_by_id = {}
for _, e in ipairs(nov) do ev_by_id[e.id] = e end
local U = {}
local function add(key, kind, src, detail)
  if not key then return end
  U[key] = U[key] or {}
  table.insert(U[key], {kind=kind, src=src, detail=detail})
end
for eid, key in pairs(sa.SCENES) do
  local e = ev_by_id[eid]
  local gens = e and e.required_generals and table.concat(e.required_generals, "/") or ""
  add(key, "novel", eid, (e and e.title or "") .. "\t" .. (e and tostring(e.min_year or "") or "") .. "\t" .. (e and tostring(e.max_year or "") or "") .. "\t" .. gens .. "\t" .. (e and (e.speaker or "") or "") .. "\t" .. (e and (e.listener or "") or "") .. "\t" .. (e and (e.context or "") or "") .. "\t" .. (e and e.battle_type == true and (e.battle_require_win == true and "battle_win" or "battle") or ""))
end
for pk, key in pairs(sa.PAIR_SCENES) do add(key, "pair", pk, "") end
for k, key in pairs(sa.DOMESTIC_SCENES) do add(key, "domestic", k, "") end
for k, key in pairs(sa.EMERGENT_SCENES) do add(key, "emergent", k, "") end
local out = {}
local keys = sa.list_keys and sa.list_keys() or {}
table.sort(keys)
for _, key in ipairs(keys) do
  local t = (sa.TITLES or {})[key] or ""
  local b = (sa.BLURBS or {})[key] or ""
  local us = U[key] or {}
  local uarr = {}
  for _, u in ipairs(us) do
    table.insert(uarr, '{"kind":"'..esc(u.kind)..'","src":"'..esc(u.src)..'","detail":"'..esc(u.detail)..'"}')
  end
  table.insert(out, '{"key":"'..esc(key)..'","title":"'..esc(t)..'","blurb":"'..esc(b)..'","uses":['..table.concat(uarr, ",")..']}')
end
local f = io.open("/tmp/scene_meta.json","w"); f:write("[" .. table.concat(out, ",") .. "]"); f:close()
print("keys:", #keys)
