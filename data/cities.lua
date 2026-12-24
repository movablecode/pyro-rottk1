-- ROTTK-1: 36 original reinterpreted cities
-- All neighbors are strictly symmetric and form a single connected component.
-- Coordinates: x in [0.05..0.95], y in [0.08..0.92] (top-left origin).

return {
  -- Shu-Han (서남 분지 / 5 cities)
  { id = "c01", name = "성도분지", region = "익주", x = 0.22, y = 0.68, neighbors = { "c02", "c03", "c04", "c05" }, faction_id = "shu", dev = 62, commerce = 58, agri = 68, gold = 2400, food = 3600, troops = 12000, defense = 70, pop = 48000 },
  { id = "c02", name = "한중관문", region = "익주", x = 0.30, y = 0.50, neighbors = { "c01", "c03", "c07", "c08", "c09" }, faction_id = "shu", dev = 46, commerce = 40, agri = 48, gold = 1400, food = 2200, troops = 9500, defense = 80, pop = 29000 },
  { id = "c03", name = "면양능선", region = "익주", x = 0.24, y = 0.58, neighbors = { "c01", "c02", "c06" }, faction_id = "shu", dev = 44, commerce = 38, agri = 46, gold = 1200, food = 2000, troops = 7500, defense = 58, pop = 26000 },
  { id = "c04", name = "강양나루", region = "익주", x = 0.33, y = 0.76, neighbors = { "c01", "c05", "c26" }, faction_id = "shu", dev = 48, commerce = 52, agri = 50, gold = 1600, food = 2400, troops = 8000, defense = 46, pop = 31000 },
  { id = "c05", name = "영안협곡", region = "익주", x = 0.42, y = 0.70, neighbors = { "c01", "c04", "c23", "c25" }, faction_id = "shu", dev = 42, commerce = 39, agri = 44, gold = 1300, food = 2100, troops = 8500, defense = 62, pop = 27000 },

  -- Ma Teng (서북 변경 / 3 cities)
  { id = "c06", name = "무위초원", region = "서량", x = 0.14, y = 0.28, neighbors = { "c03", "c07", "c08" }, faction_id = "ma", dev = 38, commerce = 36, agri = 42, gold = 1800, food = 2800, troops = 11500, defense = 52, pop = 25000 },
  { id = "c07", name = "안정고원", region = "서량", x = 0.22, y = 0.36, neighbors = { "c02", "c06", "c08", "c09" }, faction_id = "ma", dev = 36, commerce = 32, agri = 38, gold = 1200, food = 2100, troops = 8500, defense = 54, pop = 22000 },
  -- Dong Zhuo (관중·낙양권 / 3 cities)
  { id = "c08", name = "장안성곽", region = "관중", x = 0.34, y = 0.40, neighbors = { "c02", "c06", "c07", "c09", "c10" }, faction_id = "dong", dev = 68, commerce = 66, agri = 56, gold = 3200, food = 3500, troops = 15000, defense = 72, pop = 58000 },
  { id = "c09", name = "완성분지", region = "관중", x = 0.44, y = 0.50, neighbors = { "c02", "c07", "c08", "c10", "c11", "c23" }, faction_id = "dong", dev = 50, commerce = 48, agri = 52, gold = 1800, food = 2600, troops = 10500, defense = 56, pop = 36000 },
  { id = "c10", name = "낙양고성", region = "사예", x = 0.47, y = 0.39, neighbors = { "c08", "c09", "c11", "c12", "c13", "c18" }, faction_id = "dong", dev = 72, commerce = 70, agri = 54, gold = 3600, food = 3300, troops = 13500, defense = 70, pop = 64000 },

  -- Wei (중원·하남·산동 / 8 cities)
  { id = "c11", name = "허창평원", region = "예주", x = 0.56, y = 0.44, neighbors = { "c09", "c10", "c12", "c14", "c15", "c23", "c24" }, faction_id = "wei", dev = 66, commerce = 62, agri = 64, gold = 2900, food = 3900, troops = 14000, defense = 60, pop = 52000 },
  { id = "c12", name = "진류나루", region = "연주", x = 0.58, y = 0.34, neighbors = { "c10", "c11", "c13", "c14", "c19" }, faction_id = "wei", dev = 54, commerce = 56, agri = 52, gold = 2100, food = 2800, troops = 10000, defense = 50, pop = 38000 },
  { id = "c13", name = "하내구릉", region = "사예", x = 0.51, y = 0.28, neighbors = { "c10", "c12", "c18", "c19" }, faction_id = "wei", dev = 48, commerce = 44, agri = 50, gold = 1600, food = 2500, troops = 9000, defense = 55, pop = 31000 },
  { id = "c14", name = "복양하안", region = "연주", x = 0.66, y = 0.38, neighbors = { "c11", "c12", "c15", "c16", "c19" }, faction_id = "wei", dev = 52, commerce = 50, agri = 54, gold = 1800, food = 2700, troops = 9500, defense = 52, pop = 35000 },
  { id = "c15", name = "수춘요새", region = "예주", x = 0.64, y = 0.52, neighbors = { "c11", "c14", "c16", "c17", "c24", "c27" }, faction_id = "wei", dev = 50, commerce = 46, agri = 52, gold = 1900, food = 2800, troops = 11000, defense = 64, pop = 36000 },
  { id = "c16", name = "소패벌판", region = "서주", x = 0.74, y = 0.44, neighbors = { "c14", "c15", "c17", "c21" }, faction_id = "wei", dev = 46, commerce = 48, agri = 48, gold = 1500, food = 2400, troops = 8500, defense = 48, pop = 30000 },
  { id = "c17", name = "하비수로", region = "서주", x = 0.80, y = 0.52, neighbors = { "c15", "c16", "c21", "c27", "c28" }, faction_id = "wei", dev = 52, commerce = 54, agri = 50, gold = 1700, food = 2600, troops = 9500, defense = 56, pop = 34000 },
  { id = "c18", name = "업성외곽", region = "기주", x = 0.44, y = 0.22, neighbors = { "c10", "c13", "c19", "c22" }, faction_id = "wei", dev = 46, commerce = 42, agri = 48, gold = 1500, food = 2300, troops = 9000, defense = 58, pop = 29000 },

  -- Yuan Shao (하북·청주·유주 / 4 cities)
  { id = "c19", name = "업도평야", region = "기주", x = 0.58, y = 0.18, neighbors = { "c12", "c13", "c14", "c18", "c20", "c22" }, faction_id = "yuan", dev = 64, commerce = 60, agri = 66, gold = 2800, food = 4200, troops = 15500, defense = 60, pop = 54000 },
  { id = "c20", name = "남피포구", region = "기주", x = 0.70, y = 0.22, neighbors = { "c19", "c21", "c22" }, faction_id = "yuan", dev = 52, commerce = 54, agri = 56, gold = 2000, food = 3100, troops = 11500, defense = 50, pop = 39000 },
  { id = "c21", name = "북해해안", region = "청주", x = 0.80, y = 0.30, neighbors = { "c16", "c17", "c20" }, faction_id = "yuan", dev = 48, commerce = 58, agri = 46, gold = 1900, food = 2600, troops = 9500, defense = 46, pop = 33000 },
  { id = "c22", name = "계성관문", region = "유주", x = 0.62, y = 0.10, neighbors = { "c18", "c19", "c20" }, faction_id = "yuan", dev = 42, commerce = 44, agri = 42, gold = 1600, food = 2400, troops = 11000, defense = 62, pop = 28000 },

  -- Liu Biao (형주 / 4 cities)
  { id = "c23", name = "양양나루", region = "형주", x = 0.49, y = 0.60, neighbors = { "c05", "c09", "c11", "c24", "c25" }, faction_id = "liu", dev = 62, commerce = 60, agri = 60, gold = 2500, food = 3400, troops = 12500, defense = 64, pop = 47000 },
  { id = "c24", name = "강하진영", region = "형주", x = 0.59, y = 0.64, neighbors = { "c11", "c15", "c23", "c25", "c27", "c29" }, faction_id = "liu", dev = 50, commerce = 52, agri = 48, gold = 1800, food = 2500, troops = 10000, defense = 58, pop = 35000 },
  { id = "c25", name = "강릉습지", region = "형주", x = 0.46, y = 0.76, neighbors = { "c05", "c23", "c24", "c26", "c31" }, faction_id = "liu", dev = 52, commerce = 54, agri = 56, gold = 1900, food = 2900, troops = 9500, defense = 52, pop = 36000 },
  { id = "c26", name = "무릉산록", region = "형주", x = 0.36, y = 0.86, neighbors = { "c04", "c25", "c31" }, faction_id = "liu", dev = 38, commerce = 34, agri = 44, gold = 1200, food = 2200, troops = 7500, defense = 54, pop = 23000 },

  -- Wu (강동·교주·남중 접경 / 10 cities)
  { id = "c27", name = "건업나루", region = "양주", x = 0.74, y = 0.62, neighbors = { "c15", "c17", "c24", "c28", "c29", "c30" }, faction_id = "wu", dev = 68, commerce = 70, agri = 60, gold = 3000, food = 3500, troops = 13500, defense = 64, pop = 56000 },
  { id = "c28", name = "오군수향", region = "양주", x = 0.85, y = 0.60, neighbors = { "c17", "c27", "c30", "c33" }, faction_id = "wu", dev = 58, commerce = 64, agri = 56, gold = 2300, food = 2900, troops = 10000, defense = 50, pop = 42000 },
  { id = "c29", name = "시상호수", region = "양주", x = 0.67, y = 0.72, neighbors = { "c24", "c27", "c30", "c31", "c32" }, faction_id = "wu", dev = 52, commerce = 56, agri = 50, gold = 1900, food = 2600, troops = 11000, defense = 60, pop = 36000 },
  { id = "c30", name = "회계해협", region = "양주", x = 0.84, y = 0.72, neighbors = { "c27", "c28", "c29", "c33", "c34" }, faction_id = "wu", dev = 50, commerce = 58, agri = 48, gold = 1800, food = 2400, troops = 9000, defense = 52, pop = 33000 },
  { id = "c31", name = "장사분지", region = "형남", x = 0.54, y = 0.84, neighbors = { "c25", "c26", "c29", "c32", "c35" }, faction_id = "wu", dev = 50, commerce = 48, agri = 54, gold = 1700, food = 2800, troops = 9500, defense = 50, pop = 34000 },
  { id = "c32", name = "계양구릉", region = "형남", x = 0.66, y = 0.86, neighbors = { "c29", "c31", "c34", "c35", "c36" }, faction_id = "wu", dev = 40, commerce = 42, agri = 42, gold = 1300, food = 2100, troops = 7500, defense = 48, pop = 25000 },
  { id = "c33", name = "동오포구", region = "양주", x = 0.92, y = 0.68, neighbors = { "c28", "c30", "c34" }, faction_id = "wu", dev = 44, commerce = 52, agri = 42, gold = 1500, food = 2000, troops = 7000, defense = 46, pop = 26000 },
  { id = "c34", name = "건안산맥", region = "양주", x = 0.82, y = 0.82, neighbors = { "c30", "c32", "c33", "c36" }, faction_id = "wu", dev = 38, commerce = 40, agri = 40, gold = 1200, food = 1900, troops = 7000, defense = 54, pop = 22000 },
  { id = "c35", name = "영릉남로", region = "교주", x = 0.46, y = 0.90, neighbors = { "c31", "c32", "c36" }, faction_id = "wu", dev = 36, commerce = 36, agri = 42, gold = 1100, food = 2000, troops = 6800, defense = 48, pop = 21000 },
  { id = "c36", name = "남해항구", region = "교주", x = 0.72, y = 0.92, neighbors = { "c32", "c34", "c35" }, faction_id = "wu", dev = 42, commerce = 54, agri = 40, gold = 1600, food = 2000, troops = 7200, defense = 44, pop = 27000 },
}
