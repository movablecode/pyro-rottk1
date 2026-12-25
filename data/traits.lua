-- data/traits.lua — 6-axis personality traits for ROTTK-1 generals (P1, v0.122.0)
-- Axes: ambition (야심), loyalty (충의), valor (무용), cunning (지략), benevolence (인덕), scheme (권모)

local M = {}

M.AXES = {
  "ambition",
  "loyalty",
  "valor",
  "cunning",
  "benevolence",
  "scheme",
}

M.LABELS = {
  ambition    = "야심",
  loyalty     = "충의",
  valor       = "무용",
  cunning     = "지략",
  benevolence = "인덕",
  scheme      = "권모",
}

M.HANJA = {
  ambition    = "野心",
  loyalty     = "忠義",
  valor       = "武勇",
  cunning     = "智略",
  benevolence = "仁德",
  scheme      = "權謀",
}

-- All 32 famous historical figures in data/generals.lua (g001..g032), keyed by name.
M.FAMOUS = {
  ["유비"]   = { ambition = 76, loyalty = 88, valor = 62, cunning = 68, benevolence = 96, scheme = 54 },
  ["관우"]   = { ambition = 58, loyalty = 98, valor = 96, cunning = 72, benevolence = 82, scheme = 38 },
  ["장비"]   = { ambition = 44, loyalty = 92, valor = 95, cunning = 38, benevolence = 64, scheme = 22 },
  ["제갈량"] = { ambition = 52, loyalty = 94, valor = 36, cunning = 99, benevolence = 86, scheme = 84 },
  ["조운"]   = { ambition = 36, loyalty = 96, valor = 94, cunning = 74, benevolence = 84, scheme = 34 },
  ["마초"]   = { ambition = 78, loyalty = 74, valor = 95, cunning = 48, benevolence = 56, scheme = 36 },
  ["황충"]   = { ambition = 42, loyalty = 88, valor = 92, cunning = 58, benevolence = 72, scheme = 28 },
  ["강유"]   = { ambition = 68, loyalty = 92, valor = 86, cunning = 88, benevolence = 70, scheme = 62 },
  ["방통"]   = { ambition = 64, loyalty = 82, valor = 30, cunning = 95, benevolence = 62, scheme = 88 },
  ["서서"]   = { ambition = 38, loyalty = 90, valor = 60, cunning = 90, benevolence = 80, scheme = 52 },

  ["조조"]   = { ambition = 95, loyalty = 42, valor = 70, cunning = 92, benevolence = 48, scheme = 94 },
  ["사마의"] = { ambition = 88, loyalty = 46, valor = 54, cunning = 95, benevolence = 44, scheme = 97 },
  ["하후돈"] = { ambition = 54, loyalty = 94, valor = 88, cunning = 56, benevolence = 68, scheme = 38 },
  ["장료"]   = { ambition = 60, loyalty = 86, valor = 92, cunning = 78, benevolence = 66, scheme = 56 },
  ["순욱"]   = { ambition = 40, loyalty = 92, valor = 24, cunning = 92, benevolence = 86, scheme = 72 },
  ["곽가"]   = { ambition = 56, loyalty = 84, valor = 22, cunning = 97, benevolence = 52, scheme = 91 },
  ["가후"]   = { ambition = 62, loyalty = 54, valor = 38, cunning = 94, benevolence = 36, scheme = 96 },
  ["전위"]   = { ambition = 26, loyalty = 96, valor = 94, cunning = 28, benevolence = 58, scheme = 16 },
  ["허저"]   = { ambition = 28, loyalty = 95, valor = 95, cunning = 26, benevolence = 54, scheme = 18 },
  ["장합"]   = { ambition = 64, loyalty = 76, valor = 88, cunning = 72, benevolence = 58, scheme = 54 },

  ["손권"]   = { ambition = 82, loyalty = 68, valor = 60, cunning = 78, benevolence = 78, scheme = 80 },
  ["주유"]   = { ambition = 74, loyalty = 90, valor = 84, cunning = 94, benevolence = 72, scheme = 82 },
  ["태사자"] = { ambition = 52, loyalty = 88, valor = 92, cunning = 64, benevolence = 70, scheme = 36 },
  ["감녕"]   = { ambition = 72, loyalty = 74, valor = 93, cunning = 66, benevolence = 46, scheme = 52 },
  ["육손"]   = { ambition = 58, loyalty = 88, valor = 62, cunning = 94, benevolence = 78, scheme = 82 },
  ["손책"]   = { ambition = 88, loyalty = 82, valor = 93, cunning = 72, benevolence = 70, scheme = 64 },

  ["여포"]   = { ambition = 90, loyalty = 18, valor = 99, cunning = 32, benevolence = 24, scheme = 42 },
  ["초선"]   = { ambition = 48, loyalty = 84, valor = 20, cunning = 78, benevolence = 74, scheme = 86 },
  ["원소"]   = { ambition = 86, loyalty = 56, valor = 58, cunning = 54, benevolence = 66, scheme = 68 },
  ["동탁"]   = { ambition = 96, loyalty = 14, valor = 78, cunning = 46, benevolence = 12, scheme = 84 },
  ["유표"]   = { ambition = 62, loyalty = 70, valor = 38, cunning = 68, benevolence = 78, scheme = 58 },
  ["마등"]   = { ambition = 66, loyalty = 82, valor = 82, cunning = 50, benevolence = 68, scheme = 40 },
}

local function clamp(v)
  v = math.floor(tonumber(v) or 50)
  if v < 0 then return 0 end
  if v > 100 then return 100 end
  return v
end

local function hash_id(id)
  local s = tostring(id or "g000")
  local h = 5381
  for i = 1, #s do
    h = (h * 33 + string.byte(s, i)) % 2147483647
  end
  return h
end

local function rng_delta(rng, seed_h, salt, span)
  if rng and type(rng.int) == "function" then
    return rng:int(-span, span)
  elseif rng and type(rng.float) == "function" then
    return math.floor(rng:float() * (span * 2 + 1)) - span
  end
  local v = (seed_h + salt * 7919) % (span * 2 + 1)
  return v - span
end

-- Deterministic trait assignment:
-- Famous officers receive exact FAMOUS values; procedural officers combine stat biases + seeded rng.
function M.assign(g, rng)
  local name = g and g.name
  local famous = name and M.FAMOUS[name] or nil
  if famous then
    return {
      ambition    = clamp(famous.ambition),
      loyalty     = clamp(famous.loyalty),
      valor       = clamp(famous.valor),
      cunning     = clamp(famous.cunning),
      benevolence = clamp(famous.benevolence),
      scheme      = clamp(famous.scheme),
    }
  end

  local st = (g and g.stats) or {}
  local war = tonumber(st.war) or 50
  local int = tonumber(st.int) or 50
  local pol = tonumber(st.pol) or 50
  local ldr = tonumber(st.ldr) or 50
  local cha = tonumber(st.cha) or 50
  local loy = tonumber(g and g.loyalty) or 70
  local h = hash_id(g and g.id)

  return {
    ambition    = clamp(ldr * 0.35 + war * 0.25 + (100 - loy) * 0.30 + 10 + rng_delta(rng, h, 1, 16)),
    loyalty     = clamp(loy * 0.70 + cha * 0.20 + rng_delta(rng, h, 2, 12)),
    valor       = clamp(war * 0.78 + ldr * 0.16 + rng_delta(rng, h, 3, 10)),
    cunning     = clamp(int * 0.76 + pol * 0.18 + rng_delta(rng, h, 4, 10)),
    benevolence = clamp(cha * 0.50 + pol * 0.32 + loy * 0.14 + rng_delta(rng, h, 5, 12)),
    scheme      = clamp(int * 0.48 + (100 - loy) * 0.30 + pol * 0.18 + rng_delta(rng, h, 6, 15)),
  }
end

return M
