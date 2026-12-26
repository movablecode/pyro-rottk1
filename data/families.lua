-- data/families.lua — Historical Three Kingdoms clans & bloodline records (C1)
-- Every id matches data/generals.lua (g001..g678).

local M = {}

M.FAMILIES = {
  fam_cao       = { id = "fam_cao",       name = "조씨 가문 (위)",   faction_id = "wei",  founder_id = "g011" },
  fam_sima      = { id = "fam_sima",      name = "사마씨 가문 (진)", faction_id = "wei",  founder_id = "g012" },
  fam_xiahou    = { id = "fam_xiahou",    name = "하후씨 가문",      faction_id = "wei",  founder_id = "g013" },
  fam_sun       = { id = "fam_sun",       name = "손씨 가문 (오)",   faction_id = "wu",   founder_id = "g064" },
  fam_zhou      = { id = "fam_zhou",      name = "주씨 가문 (오)",   faction_id = "wu",   founder_id = "g022" },
  fam_zhuge     = { id = "fam_zhuge",     name = "제갈씨 가문",      faction_id = "shu",  founder_id = "g004" },
  fam_liu_bei   = { id = "fam_liu_bei",   name = "유씨 황실 (촉)",   faction_id = "shu",  founder_id = "g001" },
  fam_guan      = { id = "fam_guan",      name = "관씨 가문",        faction_id = "shu",  founder_id = "g002" },
  fam_zhang_fei = { id = "fam_zhang_fei", name = "장씨 가문",        faction_id = "shu",  founder_id = "g003" },
  fam_ma        = { id = "fam_ma",        name = "마씨 가문 (서량)", faction_id = "ma",   founder_id = "g032" },
  fam_liu_biao  = { id = "fam_liu_biao",  name = "유표 가문 (형주)", faction_id = "liu",  founder_id = "g031" },
  fam_lu_bu     = { id = "fam_lu_bu",     name = "여씨 가문",        faction_id = "dong", founder_id = "g027" },
  fam_yuan      = { id = "fam_yuan",      name = "원씨 명문 (하북)", faction_id = "yuan", founder_id = "g029" },
  fam_dong      = { id = "fam_dong",      name = "동씨 가문",        faction_id = "dong", founder_id = "g030" },
}

-- Explicit historical bloodline links (father_id, mother_id, spouse_id)
M.MEMBERS = {
  -- 조조 가문 (Cao clan)
  g011 = { family_id = "fam_cao", spouse_id = "g543" },                                       -- 조조 ↔ 변부인
  g543 = { family_id = "fam_cao", spouse_id = "g011" },                                       -- 변부인
  g088 = { family_id = "fam_cao", father_id = "g011", mother_id = "g543", spouse_id = "g532" }, -- 조비 ↔ 견씨
  g532 = { family_id = "fam_cao", spouse_id = "g088" },                                       -- 견씨
  g089 = { family_id = "fam_cao", father_id = "g011", mother_id = "g543" },                   -- 조식
  g550 = { family_id = "fam_cao", father_id = "g011", mother_id = "g543" },                   -- 조절
  g090 = { family_id = "fam_cao" },                                                           -- 조인
  g120 = { family_id = "fam_cao" },                                                           -- 조홍

  -- 사마의 가문 (Sima clan)
  g012 = { family_id = "fam_sima", spouse_id = "g544" },                                      -- 사마의 ↔ 장춘화
  g544 = { family_id = "fam_sima", spouse_id = "g012" },                                      -- 장춘화
  g052 = { family_id = "fam_sima", father_id = "g012", mother_id = "g544" },                  -- 사마사
  g053 = { family_id = "fam_sima", father_id = "g012", mother_id = "g544" },                  -- 사마소

  -- 하후씨 가문 (Xiahou clan)
  g013 = { family_id = "fam_xiahou" },                                                        -- 하후돈
  g125 = { family_id = "fam_xiahou" },                                                        -- 하후연
  g539 = { family_id = "fam_xiahou", father_id = "g125" },                                    -- 하후령녀

  -- 손견-손책-손권 가문 (Sun clan)
  g064 = { family_id = "fam_sun", spouse_id = "g535" },                                       -- 손견 ↔ 오국태
  g535 = { family_id = "fam_sun", spouse_id = "g064" },                                       -- 오국태
  g026 = { family_id = "fam_sun", father_id = "g064", mother_id = "g535", spouse_id = "g529" }, -- 손책 ↔ 대교
  g529 = { family_id = "fam_sun", spouse_id = "g026" },                                       -- 대교
  g021 = { family_id = "fam_sun", father_id = "g064", mother_id = "g535", spouse_id = "g542" }, -- 손권 ↔ 보연사
  g542 = { family_id = "fam_sun", spouse_id = "g021" },                                       -- 보연사
  g531 = { family_id = "fam_sun", father_id = "g064", mother_id = "g535", spouse_id = "g001" }, -- 손상향 ↔ 유비
  g555 = { family_id = "fam_sun", father_id = "g021", mother_id = "g542" },                   -- 손노반
  g556 = { family_id = "fam_sun" },                                                           -- 서부인

  -- 주유-소교 (Zhou clan)
  g022 = { family_id = "fam_zhou", spouse_id = "g530" },                                      -- 주유 ↔ 소교
  g530 = { family_id = "fam_zhou", spouse_id = "g022" },                                      -- 소교

  -- 유비 가문 (Liu Bei imperial clan)
  g001 = { family_id = "fam_liu_bei", spouse_id = "g533" },                                   -- 유비 ↔ 감부인
  g533 = { family_id = "fam_liu_bei", spouse_id = "g001" },                                   -- 감부인
  g534 = { family_id = "fam_liu_bei", spouse_id = "g001" },                                   -- 미부인
  g147 = { family_id = "fam_liu_bei", father_id = "g001", mother_id = "g533", spouse_id = "g546" }, -- 유선 ↔ 장성채

  -- 관우 가문 (Guan clan)
  g002 = { family_id = "fam_guan" },                                                          -- 관우
  g038 = { family_id = "fam_guan", father_id = "g002" },                                      -- 관평
  g039 = { family_id = "fam_guan", father_id = "g002" },                                      -- 관흥
  g545 = { family_id = "fam_guan", father_id = "g002" },                                      -- 관은행

  -- 장비 가문 (Zhang Fei clan)
  g003 = { family_id = "fam_zhang_fei" },                                                     -- 장비
  g183 = { family_id = "fam_zhang_fei", father_id = "g003" },                                 -- 장포
  g546 = { family_id = "fam_zhang_fei", father_id = "g003", spouse_id = "g147" },             -- 장성채 ↔ 유선

  -- 제갈량-제갈근-제갈각 가문 (Zhuge clan)
  g004 = { family_id = "fam_zhuge", spouse_id = "g540" },                                     -- 제갈량 ↔ 황월영
  g540 = { family_id = "fam_zhuge", spouse_id = "g004" },                                     -- 황월영
  g072 = { family_id = "fam_zhuge" },                                                         -- 제갈근 (형)
  g071 = { family_id = "fam_zhuge", father_id = "g072" },                                     -- 제갈각

  -- 마등 가문 (Ma clan)
  g032 = { family_id = "fam_ma" },                                                            -- 마등
  g006 = { family_id = "fam_ma", father_id = "g032" },                                        -- 마초
  g041 = { family_id = "fam_ma", father_id = "g032" },                                        -- 마대
  g547 = { family_id = "fam_ma", father_id = "g032" },                                        -- 마운록

  -- 유표 가문 (Liu Biao clan)
  g031 = { family_id = "fam_liu_biao", spouse_id = "g552" },                                  -- 유표 ↔ 채씨
  g552 = { family_id = "fam_liu_biao", spouse_id = "g031" },                                  -- 채씨
  g061 = { family_id = "fam_liu_biao", father_id = "g031" },                                  -- 유기
  g062 = { family_id = "fam_liu_biao", father_id = "g031", mother_id = "g552" },              -- 유종

  -- 여포 가문 (Lu Bu clan)
  g027 = { family_id = "fam_lu_bu", spouse_id = "g551" },                                     -- 여포 ↔ 엄씨
  g551 = { family_id = "fam_lu_bu", spouse_id = "g027" },                                     -- 엄씨
  g541 = { family_id = "fam_lu_bu", father_id = "g027", mother_id = "g551" },                 -- 여령기
  g028 = { family_id = "fam_lu_bu", spouse_id = "g027" },                                     -- 초선

  -- 기타 유명 여성 인물 (소속 가문)
  g536 = { family_id = "fam_cao" },                                                           -- 채문희 (위)
  g537 = { family_id = "fam_cao" },                                                           -- 왕이 (위)
  g538 = { family_id = "fam_cao" },                                                           -- 신헌영 (위)
  g548 = { family_id = "fam_cao" },                                                           -- 추씨 (위)
  g549 = { family_id = "fam_liu_bei" },                                                       -- 번씨 (촉)
  g553 = { family_id = "fam_dong" },                                                          -- 하태후
  g554 = { family_id = "fam_cao" },                                                           -- 복황후
  g029 = { family_id = "fam_yuan" },                                                          -- 원소
  g030 = { family_id = "fam_dong" },                                                          -- 동탁
}

return M
