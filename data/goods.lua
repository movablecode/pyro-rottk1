-- data/goods.lua — Victoria-inspired regional specialties, infrastructure, and market base prices (P7, v0.122.6)

local M = {}

M.GOODS = {
  rice  = { id = "rice",  name = "쌀",   base_price = 10 },
  salt  = { id = "salt",  name = "소금", base_price = 16 },
  silk  = { id = "silk",  name = "비단", base_price = 28 },
  iron  = { id = "iron",  name = "철",   base_price = 24 },
  horse = { id = "horse", name = "말",   base_price = 32 },
}

-- Specialty assignment by region (fallback: rice)
M.REGION_GOOD = {
  ["익주"] = "silk",
  ["서량"] = "horse",
  ["관중"] = "iron",
  ["사예"] = "salt",
  ["예주"] = "rice",
  ["연주"] = "rice",
  ["서주"] = "salt",
  ["기주"] = "iron",
  ["청주"] = "salt",
  ["유주"] = "horse",
  ["형주"] = "rice",
  ["형남"] = "rice",
  ["양주"] = "silk",
  ["교주"] = "salt",
}

M.INFRA_TYPES = {
  road = {
    id = "road",
    name = "도로망",
    max_level = 5,
    base_cost = 180,
    desc = "교역 수입과 물류 효율 상승",
  },
  irrigation = {
    id = "irrigation",
    name = "수리시설",
    max_level = 5,
    base_cost = 160,
    desc = "식량 생산과 인구 성장률 상승",
  },
  market = {
    id = "market",
    name = "시장",
    max_level = 5,
    base_cost = 200,
    desc = "상업 수입과 특산품 교역 보너스",
  },
  academy = {
    id = "academy",
    name = "학당",
    max_level = 5,
    base_cost = 220,
    desc = "치안·민심 안정 및 장기 개발 효율 상승",
  },
}

return M
