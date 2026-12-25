-- tests/run_s14_smoke_stage.lua — S14 full-game headless smoke verification for scene art & stage
package.path = "./?.lua;./?/init.lua;" .. package.path

local pass, fail = 0, 0
local function check(cond, msg)
  if cond then
    pass = pass + 1
  else
    fail = fail + 1
    io.stderr:write("FAIL: " .. tostring(msg) .. "\n")
  end
end

local function make_mock_game()
  local next_id = 1
  local handles = {}
  local loads, frees, sprites, texts = 0, 0, 0, 0
  local g = {
    clear = function() end,
    fill = function() end,
    rect = function() end,
    line = function() end,
    clip = function() end,
    blend = function() end,
    alpha = function() end,
    present = function() end,
    text = function() texts = texts + 1 end,
    load_sprite = function(path)
      loads = loads + 1
      local h = next_id; next_id = next_id + 1
      handles[h] = path
      return h, 256, 144
    end,
    free_sprite = function(h)
      frees = frees + 1
      handles[h] = nil
    end,
    sprite = function() sprites = sprites + 1 end,
    tilemap = function() end,
    draw_tilemap = function() end,
    fill_circle = function() end,
    circle = function() end,
    load_tilemap = function() return nil end,
  }
  return g, function() return loads, frees, sprites, texts end
end

local function count_keys(t)
  local n = 0
  if type(t) == "table" then
    for _, v in pairs(t) do
      if v then n = n + 1 end
    end
  end
  return n
end

local engine = require("engine.init")
local input = require("src.input")
local Render = require("src.render")
local sa = require("data.scene_art")
local el = require("data.encounter_lines")
local save = require("engine.save")

local g, stats = make_mock_game()
local r = Render.new({ game = g, engine = engine, asset_root = "." })

-- 1. Boot & start a new game cleanly
local ctx = input.new_ctx({ engine = engine, skip_start = false, start_grace = 0, seed = 20261225 })
check(ctx.mode == "start", "boots into start menu")
local ok_start, err_start = pcall(input.on_key, ctx, "Enter", {}, true) -- scenario
check(ok_start and ctx.start_step == "scenario", "enters scenario select: " .. tostring(err_start))
ok_start, err_start = pcall(input.on_key, ctx, "Enter", {}, true) -- faction
check(ok_start and ctx.start_step == "faction", "enters faction select: " .. tostring(err_start))
ok_start, err_start = pcall(input.on_key, ctx, "Enter", {}, true) -- start game
check(ok_start and ctx.mode == "map" and type(ctx.st) == "table", "new game started on map: " .. tostring(err_start))

ctx.st.seen_scenes = ctx.st.seen_scenes or {}
local initial_seen = count_keys(ctx.st.seen_scenes)

-- 2. Force a sequence of novel, encounter pair, domestic, and emergent events across 40 iterations
local novel_ids = {
  "nov_oath_peach_garden",
  "nov_yellow_turban",
  "nov_dongzhuo_luoyang",
  "nov_sishui_pass",
  "nov_baimen_final",
  "nov_xuchang_move",
  "nov_wancheng_escape",
  "nov_p64_zhuge_wuzhang_lamp",
  "nov_p63_sima_wuzhang_autumn",
  "nov_p67_sunquan_zhugejin_envoy",
}
local pair_samples = {
  { "유비", "관우" },
  { "유비", "제갈량" },
  { "제갈량", "주유" },
  { "제갈량", "사마의" },
  { "관우", "조조" },
  { "원소", "조조" },
  { "손권", "육손" },
  { "맹획", "제갈량" },
  { "마속", "제갈량" },
  { "왕윤", "초선" },
}
local dom_samples = {
  { task = "agri", axis = "principle" },
  { task = "commerce", axis = "social" },
  { task = "develop", axis = "suspicion" },
  { task = "fortify", axis = "daring" },
  { task = "order", axis = "cold" },
  { task = "recruit", axis = "dominance" },
  { task = "agri" },
  { task = "fortify" },
  { task = "commerce" },
  { task = "develop" },
}
local emg_samples = {
  { action_kind = "ambition_move", axis = "dominance" },
  { action_kind = "bold_sortie", axis = "daring" },
  { action_kind = "intel_plan", axis = "cold" },
  { action_kind = "oath_pledge", axis = "principle" },
  { action_kind = "guard_watch", axis = "suspicion" },
  { action_kind = "fellowship", axis = "social" },
  { action_kind = "faction_rally", axis = "dominance" },
  { action_kind = "counter_intel", axis = "cold" },
  { action_kind = "rogue_sortie", axis = "daring" },
  { action_kind = "loyal_sacrifice", axis = "principle" },
}

local total_iters = 40
local errors = 0
for iter = 1, total_iters do
  local bucket = ((iter - 1) % 4) + 1
  local sub = (math.floor((iter - 1) / 4) % 10) + 1
  local dlg
  if bucket == 1 then
    dlg = {
      id = novel_ids[sub],
      is_novel = true,
      index = 1,
      title = "연의 테스트 " .. iter,
      speaker = { name = "유비" },
      listener = { name = "관우" },
      lines = { { speaker = "유비", text = "연의 테스트 대사 " .. iter } },
    }
  elseif bucket == 2 then
    local p = pair_samples[sub]
    dlg = {
      id = "enc_smoke_" .. iter,
      pair_key = el.pair_key(p[1], p[2]),
      index = 1,
      title = "조우 테스트 " .. iter,
      speaker = { name = p[1] },
      listener = { name = p[2] },
      lines = { { speaker = p[1], text = "조우 테스트 대사 " .. iter } },
    }
  elseif bucket == 3 then
    local d = dom_samples[sub]
    dlg = {
      id = "dom_smoke_" .. iter,
      kind = "domestic",
      task = d.task,
      axis = d.axis,
      index = 1,
      title = "내정 테스트 " .. iter,
      speaker = { name = "미축" },
      lines = { { speaker = "미축", text = "내정 테스트 대사 " .. iter } },
    }
  else
    local e = emg_samples[sub]
    dlg = {
      id = "emg_smoke_" .. iter,
      kind = "emergent",
      action_kind = e.action_kind,
      axis = e.axis,
      index = 1,
      title = "돌발 테스트 " .. iter,
      speaker = { name = "가후" },
      lines = { { speaker = "가후", text = "돌발 테스트 대사 " .. iter } },
    }
  end

  -- Alternate between modal and big-screen stage presentation
  ctx.event_stage = (iter % 2 == 0)
  ctx.dialogue = dlg
  ctx.mode = "dialogue"
  local ok_d, err_d = pcall(function() r:render_dialogue(g, ctx) end)
  if not ok_d then
    errors = errors + 1
    io.stderr:write("ITER " .. iter .. " dialogue error: " .. tostring(err_d) .. "\n")
  end

  -- Also exercise gallery rendering and page navigation
  ctx.mode = "gallery"
  ctx.gallery_idx = ((iter - 1) * 3) % 100 + 1
  local ok_g, err_g = pcall(function() r:render(ctx) end)
  if not ok_g then
    errors = errors + 1
    io.stderr:write("ITER " .. iter .. " gallery error: " .. tostring(err_g) .. "\n")
  end

  -- Also verify lookup() directly returns valid key
  local sk = sa.lookup(dlg.id, dlg.pair_key, {
    kind = dlg.kind, task = dlg.task, axis = dlg.axis, action_kind = dlg.action_kind,
  })
  if not sk then
    errors = errors + 1
    io.stderr:write("ITER " .. iter .. " lookup returned nil for id=" .. tostring(dlg.id) .. "\n")
  end
end

check(errors == 0, "40 smoke iterations completed with 0 Lua errors (errors=" .. tostring(errors) .. ")")

local final_seen = count_keys(ctx.st.seen_scenes)
check(final_seen > initial_seen, "seen_scenes grew during smoke run (" .. initial_seen .. " -> " .. final_seen .. ")")
check(final_seen >= 20, "seen_scenes unlocked at least 20 distinct scenes (got " .. final_seen .. ")")

-- 3. Verify closing gallery clears lazy cache
ctx.mode = "map"
r:render(ctx)
check(next(r.gallery_cache) == nil, "gallery_cache cleared when returning to map")

-- 4. Verify save/load round-trip preserves unlocked scenes
local dumped, d_err = save.dumps(ctx.st)
check(type(dumped) == "string" and not d_err, "save.dumps succeeds after smoke run")
local reloaded, l_err = save.loads(dumped)
check(type(reloaded) == "table" and not l_err, "save.loads succeeds after smoke run")
check(count_keys(reloaded.seen_scenes) == final_seen, "reloaded save preserves exact seen_scenes count (" .. tostring(count_keys(reloaded and reloaded.seen_scenes)) .. ")")

local loads, frees, sprites, texts = stats()
check(sprites > 0 and texts > 0 and loads > 0, "mock renderer recorded live draws/loads")

r:dispose()

print(string.format("ROTTK-1 S14 smoke stage tests: %d passed, %d failed (iters=%d, seen=%d)",
  pass, fail, total_iters, final_seen))
if fail > 0 then os.exit(1) end
