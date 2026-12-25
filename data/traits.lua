-- data/traits.lua — MBTI-style 6-axis personality traits for ROTTK-1 (v0.122.7)
-- Completely decoupled from combat/admin stats. Values 0..100 (higher = left pole).
--   social    사교 (외향 ↔ 내향)
--   daring    대담 (모험 ↔ 신중)
--   cold      냉철 (이성 ↔ 감정)
--   principle 원칙 (원칙 ↔ 기회주의)
--   dominance 지배욕 (권력 ↔ 복종)
--   suspicion 의심 (의심 ↔ 신뢰)

local M = {}

M.AXES = {
  "social",
  "daring",
  "cold",
  "principle",
  "dominance",
  "suspicion",
}

M.LABELS = {
  social    = "사교",
  daring    = "대담",
  cold      = "냉철",
  principle = "원칙",
  dominance = "지배욕",
  suspicion = "의심",
}

M.POLES = {
  social    = "외향↔내향",
  daring    = "모험↔신중",
  cold      = "이성↔감정",
  principle = "원칙↔기회주의",
  dominance = "권력↔복종",
  suspicion = "의심↔신뢰",
}

-- All 32 famous historical figures in data/generals.lua (g001..g032), keyed by name.
M.FAMOUS = {
  -- Shu-Han
  ["유비"]   = { social = 92, daring = 58, cold = 30, principle = 88, dominance = 34, suspicion = 24 },
  ["관우"]   = { social = 42, daring = 72, cold = 36, principle = 96, dominance = 78, suspicion = 34 },
  ["장비"]   = { social = 34, daring = 94, cold = 18, principle = 76, dominance = 68, suspicion = 28 },
  ["제갈량"] = { social = 36, daring = 42, cold = 94, principle = 92, dominance = 44, suspicion = 80 },
  ["조운"]   = { social = 52, daring = 76, cold = 56, principle = 94, dominance = 24, suspicion = 36 },
  ["마초"]   = { social = 46, daring = 90, cold = 28, principle = 64, dominance = 76, suspicion = 58 },
  ["황충"]   = { social = 58, daring = 82, cold = 46, principle = 84, dominance = 42, suspicion = 32 },
  ["강유"]   = { social = 44, daring = 78, cold = 68, principle = 90, dominance = 54, suspicion = 52 },
  ["방통"]   = { social = 40, daring = 80, cold = 82, principle = 46, dominance = 58, suspicion = 64 },
  ["서서"]   = { social = 56, daring = 48, cold = 66, principle = 88, dominance = 26, suspicion = 44 },

  -- Wei
  ["조조"]   = { social = 84, daring = 82, cold = 86, principle = 26, dominance = 94, suspicion = 88 },
  ["사마의"] = { social = 38, daring = 34, cold = 96, principle = 22, dominance = 86, suspicion = 95 },
  ["하후돈"] = { social = 48, daring = 78, cold = 44, principle = 82, dominance = 52, suspicion = 38 },
  ["장료"]   = { social = 56, daring = 84, cold = 64, principle = 78, dominance = 58, suspicion = 44 },
  ["순욱"]   = { social = 62, daring = 36, cold = 76, principle = 94, dominance = 28, suspicion = 52 },
  ["곽가"]   = { social = 74, daring = 86, cold = 88, principle = 38, dominance = 42, suspicion = 72 },
  ["가후"]   = { social = 24, daring = 38, cold = 92, principle = 18, dominance = 36, suspicion = 94 },
  ["전위"]   = { social = 30, daring = 88, cold = 22, principle = 86, dominance = 26, suspicion = 24 },
  ["허저"]   = { social = 28, daring = 84, cold = 20, principle = 84, dominance = 24, suspicion = 26 },
  ["장합"]   = { social = 54, daring = 62, cold = 70, principle = 68, dominance = 46, suspicion = 56 },

  -- Wu
  ["손권"]   = { social = 76, daring = 58, cold = 72, principle = 52, dominance = 78, suspicion = 68 },
  ["주유"]   = { social = 78, daring = 74, cold = 80, principle = 72, dominance = 68, suspicion = 58 },
  ["태사자"] = { social = 54, daring = 82, cold = 48, principle = 86, dominance = 44, suspicion = 32 },
  ["감녕"]   = { social = 64, daring = 92, cold = 38, principle = 44, dominance = 66, suspicion = 56 },
  ["육손"]   = { social = 52, daring = 46, cold = 86, principle = 78, dominance = 48, suspicion = 66 },
  ["손책"]   = { social = 86, daring = 94, cold = 42, principle = 66, dominance = 84, suspicion = 36 },

  -- Others
  ["여포"]   = { social = 52, daring = 96, cold = 24, principle = 12, dominance = 92, suspicion = 68 },
  ["초선"]   = { social = 82, daring = 64, cold = 68, principle = 58, dominance = 34, suspicion = 62 },
  ["원소"]   = { social = 80, daring = 42, cold = 38, principle = 54, dominance = 82, suspicion = 64 },
  ["동탁"]   = { social = 44, daring = 86, cold = 32, principle = 10, dominance = 96, suspicion = 86 },
  ["유표"]   = { social = 66, daring = 28, cold = 54, principle = 68, dominance = 56, suspicion = 58 },
  ["마등"]   = { social = 62, daring = 74, cold = 42, principle = 74, dominance = 62, suspicion = 42 },
  -- Supporting historical officer present in data/generals.lua (g501)
  ["악진"]   = { social = 42, daring = 82, cold = 58, principle = 84, dominance = 34, suspicion = 38 },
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

local function rng_val(rng, seed_h, salt)
  if rng and type(rng.int) == "function" then
    return rng:int(12, 88)
  elseif rng and type(rng.float) == "function" then
    return 12 + math.floor(rng:float() * 77)
  end
  return 12 + ((seed_h + salt * 7919) % 77)
end

-- Deterministic trait assignment:
-- Famous officers receive exact FAMOUS values; procedural officers receive seeded MBTI-like profiles.
function M.assign(g, rng)
  local name = g and g.name
  local famous = name and M.FAMOUS[name] or nil
  if famous then
    return {
      social    = clamp(famous.social),
      daring    = clamp(famous.daring),
      cold      = clamp(famous.cold),
      principle = clamp(famous.principle),
      dominance = clamp(famous.dominance),
      suspicion = clamp(famous.suspicion),
    }
  end

  local h = hash_id(g and g.id)
  return {
    social    = clamp(rng_val(rng, h, 1)),
    daring    = clamp(rng_val(rng, h, 2)),
    cold      = clamp(rng_val(rng, h, 3)),
    principle = clamp(rng_val(rng, h, 4)),
    dominance = clamp(rng_val(rng, h, 5)),
    suspicion = clamp(rng_val(rng, h, 6)),
  }
end

return M
