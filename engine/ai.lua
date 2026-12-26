-- engine/ai.lua — Utility-based city AI with difficulty noise

local state = require("engine.state")
local commands = require("engine.commands")
local battle = require("engine.battle")
local policy = require("engine.ai_policy")

local M = {}

local DIFF_NOISE = {
  easy = 25,
  normal = 12,
  hard = 4,
}

local function noise(st)
  local amp = DIFF_NOISE[st.difficulty] or DIFF_NOISE.normal
  return (st.rng:float() * 2 - 1) * amp
end

-- Returns sorted list of candidate actions with utility scores
function M.evaluate_city(st, city_id)
  local city = state.get_city(st, city_id)
  if not city or not city.faction_id or city.acted then
    return {}
  end

  local candidates = {}
  local okd, dip = pcall(require, "engine.diplomacy")
  local tend = policy.faction_tendency and policy.faction_tendency(st, city.faction_id) or nil
  local atk_tend_mult = (tend and tend.attack_mult) or 1.0
  local eco_mult = policy.economy_mult(st, city.faction_id)

  -- Attack candidates (neighbor enemy cities)
  local avail = city.troops - 500
  if avail >= 600 then
    for _, nb in ipairs(state.neighbors(st, city.id)) do
      if nb.faction_id ~= city.faction_id then
        local allowed = true
        if okd and dip.can_attack then
          local okc = dip.can_attack(st, city.faction_id, nb.faction_id)
          allowed = okc
        end
        if not allowed then goto continue_attack end
        local send = math.min(math.floor(city.troops * 0.60), city.troops - 500)
        if send >= 400 then
          local def_eff = math.max(100, nb.troops * (1.0 + nb.defense / 250))
          local ratio = send / def_eff
          local base = (ratio >= 0.72) and (54 + (ratio - 0.65) * 45) or (26 + ratio * 25)
          if nb.faction_id == nil then base = base + 25 end
          if not policy.wants_attack(st, city.faction_id, city, nb) then
            base = base * 0.35
          end
          base = base * policy.profile(st).aggression * atk_tend_mult
          -- M28: prefer attacking factions that threaten our allies
          local at = policy.ally_targets and policy.ally_targets(st, city.faction_id) or {}
          if at[nb.faction_id] then base = base * 1.15 end
          candidates[#candidates + 1] = {
            kind = "attack",
            city_id = city.id,
            target_id = nb.id,
            troops = send,
            score = base + noise(st),
          }
        end
        ::continue_attack::
      end
    end
  end

  -- Recruit candidate
  local troop_cap = math.floor(city.pop * 0.6)
  if city.gold >= 150 and city.food >= 120 and city.troops + 100 < troop_cap then
    local need = math.max(0, 6000 - city.troops) / 100
    local base = 28 + math.min(45, need)
    -- M69: low garrison relative to cap -> higher priority
    if city.troops < troop_cap * 0.6 then base = base + 15 end
    candidates[#candidates + 1] = {
      kind = "recruit",
      city_id = city.id,
      amount = math.min(600, troop_cap - city.troops),
      score = base + noise(st),
    }
  end

  -- M116: fortify when defense is low
  if city.gold >= 150 and (city.defense or 0) < 70 then
    candidates[#candidates + 1] = {
      kind = "fortify",
      city_id = city.id,
      score = 20 + (70 - (city.defense or 0)) * 0.5 + noise(st),
    }
  end

  -- Domestic candidates
  local surplus = math.min(20, math.floor((city.gold or 0) / 500))
  if city.gold >= commands.COSTS.develop.gold and city.dev < 100 then
    candidates[#candidates + 1] = {
      kind = "develop",
      city_id = city.id,
      score = (22 + (100 - city.dev) * 0.45 + surplus) * eco_mult + noise(st),
    }
  end
  if city.gold >= commands.COSTS.commerce.gold and city.commerce < 100 then
    candidates[#candidates + 1] = {
      kind = "commerce",
      city_id = city.id,
      score = (24 + (100 - city.commerce) * 0.45) * eco_mult + noise(st),
    }
  end
  if city.gold >= commands.COSTS.agri.gold and city.agri < 100 then
    local food_pressure = city.food < city.troops * 0.6 and 18 or 0
    candidates[#candidates + 1] = {
      kind = "agri",
      city_id = city.id,
      score = (20 + (100 - city.agri) * 0.40 + food_pressure) * eco_mult + noise(st),
    }
  end

  table.sort(candidates, function(a, b)
    return a.score > b.score
  end)
  return candidates
end

-- Runs one best action per unacted city owned by faction_id (with loop guard)
function M.run_faction(st, faction_id)
  if st.status ~= "playing" or not faction_id then
    return {}
  end

  policy.diplomacy_turn(st, faction_id)
  local cities = state.faction_cities(st, faction_id)
  local actions = {}
  local limit = #cities -- explicit loop guard

  for i = 1, limit do
    local city = cities[i]
    if city and city.faction_id == faction_id and not city.acted then
      local ranked = M.evaluate_city(st, city.id)
      local pick = ranked[1]
      if pick then
        local ok, res
        if pick.kind == "attack" then
          local gen = state.best_general(st, city.id, "ldr")
          ok, res = battle.attack(st, city.id, pick.target_id, pick.troops, gen and gen.id, { faction_id = faction_id })
        elseif pick.kind == "recruit" then
          local gen = state.best_general(st, city.id, "cha")
          ok, res = commands.recruit(st, city.id, gen and gen.id, pick.amount, faction_id)
        elseif pick.kind == "fortify" then
          local gen = state.best_general(st, city.id, "ldr")
          ok, res = commands.fortify(st, city.id, gen and gen.id, faction_id)
        elseif pick.kind == "develop" then
          local gen = state.best_general(st, city.id, "pol")
          ok, res = commands.develop(st, city.id, gen and gen.id, faction_id)
        elseif pick.kind == "commerce" then
          local gen = state.best_general(st, city.id, "pol")
          ok, res = commands.commerce(st, city.id, gen and gen.id, faction_id)
        elseif pick.kind == "agri" then
          local gen = state.best_general(st, city.id, "pol")
          ok, res = commands.agri(st, city.id, gen and gen.id, faction_id)
        end
        if ok then
          actions[#actions + 1] = res
          if pick.kind == "attack" then
            st.last_wars = st.last_wars or {}
            local tc = state.get_city(st, pick.target_id)
            local fname_rec = state.get_faction(st, faction_id)
            st.last_wars[#st.last_wars + 1] = {
              from_city_id = city.id,
              from_name = city.name,
              to_city_id = pick.target_id,
              to_name = tc and tc.name or pick.target_id,
              attacker_faction = faction_id,
              attacker_name = fname_rec and fname_rec.name or faction_id,
              troops = pick.troops or 0,
              captured = (type(res) == "table" and res.captured == true) or false,
              att_loss = (type(res) == "table" and (tonumber(res.att_loss) or tonumber(res.attacker_loss))) or 0,
              def_loss = (type(res) == "table" and (tonumber(res.def_loss) or tonumber(res.defender_loss))) or 0,
            }
          end
        end
      end
    end
  end

  return actions
end

return M
