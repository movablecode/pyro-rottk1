# ROTK-1 Scene Art Expansion Proposal (Batch 2 — 30 New Scenes)

This proposal adds **30 new pixel-art scene keys** (`assets/scenes/<key>.png`, target `256×144`, mode `P`, `<=64` colors) that fill thematic gaps not covered by the existing **100** scenes in `/tmp/mgr/rottk1_grand/scene_prompts.txt`. None of the keys below collide with the existing 100 keys.

## Summary of Gaps Targeted
1. **Daily Life, Harvest & Markets** (5) — domestic economy, agriculture, taxation, refugee relief.
2. **Scholars, Schools & Archives** (5) — academy building, Confucian scholarship, diplomacy preparation.
3. **Children, Festivals & Peace** (5) — post-war stability, high-order/loyalty celebrations, morale events.
4. **Naval, Shipyards & River Craft** (5) — Wu river logistics, grain barges, fleet inspections.
5. **Siege Machinery, Logistics & Fortification** (5) — trebuchets, siege towers, wooden-ox convoys, beacon networks.
6. **Medicine, Craftsmanship & Quiet Diplomacy** (5) — plague/wounded recovery, armories, silk trade, calm truces.

---

## 1. Daily Life, Harvest & Markets

| # | New Key | English Prompt | Target Event Types / Examples |
| ---: | --- | --- | --- |
| 1 | `autumn_rice_harvest` | `Dense pixel art scene, golden terraced rice fields at sunset with peasants carrying bundled sheaves and ox carts loaded with grain, distant walled town, 16-bit style, no text` | Domestic `agri` (`nov_caocao_xudu_harvest`, `nov_liubei_hanzhong_harvest`, `nov_sunquan_jiangdong_autumn`) |
| 2 | `ye_bustling_market` | `Dense pixel art scene, vibrant Three Kingdoms city market street with silk stalls, spice baskets, hanging lanterns, merchants weighing copper coins, 16-bit style, no text` | Domestic `commerce`, trade events (`nov_caocao_ye_market`, `nov_sunquan_wu_trade`) |
| 3 | `village_well_gossip` | `Dense pixel art scene, quiet morning around a stone village well under a willow tree, townsfolk drawing water and sharing news, warm dappled sunlight, 16-bit style, no text` | Domestic `order`, rumor/morale emergent events, high-`social` reports |
| 4 | `canal_irrigation_build` | `Dense pixel art scene, laborers digging and reinforcing wooden waterwheels and stone irrigation sluices feeding green paddies, supervisor reading scroll, 16-bit style, no text` | Domestic `agri`/`develop`, `irrigation` infrastructure upgrades (`nov_p101_jiakui_simayi_canal`) |
| 5 | `winter_hearth_refugees` | `Dense pixel art night scene, snowy city gate courtyard where officers ladle steaming porridge to huddled refugees by braziers, compassionate atmosphere, 16-bit style, no text` | Refugee relief, benevolence dialogues, famine/winter events (`dlg_generic_benevolence_01`) |

## 2. Scholars, Schools & Archives

| # | New Key | English Prompt | Target Event Types / Examples |
| ---: | --- | --- | --- |
| 6 | `chengdu_academy_hall` | `Dense pixel art interior, sunlit wooden academy hall with young students seated at low desks reading bamboo slips, senior scholar gesturing calmly, 16-bit style, no text` | Academy upgrades, scholar dialogues (`nov_zhuge_shu_school`, `nov_sunquan_wu_scholars`) |
| 7 | `jianye_poetry_garden` | `Dense pixel art scene, riverside garden pavilion framed by plum blossoms, scholars playing guqin and reciting poetry over tea, calm twilight, 16-bit style, no text` | High-`social`/`principle` banquets, poet encounters (`nov_zhouyu_chaisang_autumn`) |
| 8 | `luoyang_library_restoration` | `Dense pixel art interior, tall wooden shelves being refilled with rolled scrolls and leather-bound records by careful clerks under warm lanterns, 16-bit style, no text` | Archive/history events (`nov_p92_caiyong_wangyun_scrolls`, `nov_p113_caiyong_xunyu_scroll`) |
| 9 | `bamboo_scroll_scribe` | `Dense pixel art close interior, scholar brushing ink onto bamboo strips beside a flickering oil lamp, neat stacks of dispatches and wax seals, 16-bit style, no text` | Domestic reports, diplomatic letter drafting, `intel_plan` emergent events |
| 10 | `astronomer_star_tower` | `Dense pixel art night scene, bronze armillary sphere atop a stone observatory tower under a clear starry sky, two elders studying a faint comet, 16-bit style, no text` | Omen events, succession prophecies, late-campaign reflections |

## 3. Children, Festivals & Peace

| # | New Key | English Prompt | Target Event Types / Examples |
| ---: | --- | --- | --- |
| 11 | `chengdu_lantern_festival` | `Dense pixel art night scene, bustling ancient avenue glowing with hundreds of red and gold paper lanterns, joyful crowd admiring lion dancers, 16-bit style, no text` | Peace/festival events (`nov_liubei_chengdu_lanterns`, high-stability celebrations) |
| 12 | `new_year_drum_dance` | `Dense pixel art scene, winter town plaza decorated with red banners, drummers and masked dancers performing in light snow while citizens cheer, 16-bit style, no text` | New-year turn events (January), loyalty/morale boosts |
| 13 | `village_children_kite` | `Dense pixel art scene, bright spring hillside overlooking peaceful farmlands, laughing children flying colorful paper kites beside a gentle breeze river, 16-bit style, no text` | High-`order` peace scenes (`nov_liubei_hanzhong_spring`, `nov_three_kingdoms_peace_hall`) |
| 14 | `spring_peach_market` | `Dense pixel art scene, blooming peach orchard path lined with small flower and tea carts, families strolling beneath falling pink petals, 16-bit style, no text` | Spring turn flavor, `nov_liubei_chengdu_spring`, peaceful reunions |
| 15 | `river_boat_lanterns` | `Dense pixel art night scene, quiet wide river covered in hundreds of drifting lotus candle lanterns reflecting warm gold ripples under a crescent moon, 16-bit style, no text` | Memorial/remembrance scenes (`nov_zhuge_lusu_mourning`, post-war peace) |

## 4. Naval, Shipyards & River Craft

| # | New Key | English Prompt | Target Event Types / Examples |
| ---: | --- | --- | --- |
| 16 | `jiangdong_shipyard_dawn` | `Dense pixel art scene, massive wooden tower ships under construction on timber slipways along the Yangtze at dawn, carpenters and crane ropes active, 16-bit style, no text` | Wu naval buildup (`nov_sunquan_wu_shipyard`), fleet upgrades |
| 17 | `yangtze_fleet_review` | `Dense pixel art scene, disciplined column of crimson-bannered warships sailing across wide sunlit river waves, commander watching from a high bluff, 16-bit style, no text` | Naval parades (`nov_sunquan_chaisang_watch`, `nov_sunquan_jiangling_watch`) |
| 18 | `foggy_river_ferry` | `Dense pixel art scene, humble wooden ferryboat gliding across a misty morning river carrying travelers, horses, and grain sacks, distant shore silhouettes, 16-bit style, no text` | Officer travel/reassignments, quiet river crossings |
| 19 | `canal_grain_barge` | `Dense pixel art scene, line of heavily laden grain barges towed by laborers along a fortified stone canal bank, escort guards keeping watch, 16-bit style, no text` | Logistics/supply events (`nov_sima_wei_granary`, `nov_p101_jiakui_simayi_canal`) |
| 20 | `coastal_lighthouse_watch` | `Dense pixel art night scene, rocky river cliff with a blazing iron beacon brazier guiding distant dark merchant silhouettes safely through mist, 16-bit style, no text` | Night patrol, border watch, coastal trade events |

## 5. Siege Machinery, Logistics & Fortification

| # | New Key | English Prompt | Target Event Types / Examples |
| ---: | --- | --- | --- |
| 21 | `catapult_battery_hill` | `Dense pixel art battle scene, timber counterweight trebuchets lined on a grassy ridge hurling boulders toward a distant stone fortress under smoke, 16-bit style, no text` | Siege pre-battle / artillery events, offensive campaigns |
| 22 | `siege_tower_approach` | `Dense pixel art siege scene, towering armored wooden siege tower rolling across a moat toward crenellated city walls defended by archers and boiling oil, 16-bit style, no text` | Major siege battles (`fortify`, assault debriefs) |
| 23 | `shu_cliff_plank_road` | `Dense pixel art landscape, precarious wooden plank gallery road bolted onto sheer misty mountain cliffs with Shu soldiers marching in single file, 16-bit style, no text` | Hanzhong/Sichuan mountain marches (`nov_zhuge_shu_bridge`, `nov_liubei_mianzhu_road`) |
| 24 | `wooden_ox_supply_train` | `Dense pixel art scene, column of clever timber wheelbarrows and supply carts winding along a muddy mountain pass, engineers checking wooden axles, 16-bit style, no text` | Zhuge Liang logistics, Northern Expedition supply events |
| 25 | `border_beacon_chain` | `Dense pixel art wide landscape, winding stone mountain ridge dotted with five watchtowers lighting consecutive smoke beacons against an amber dusk sky, 16-bit style, no text` | Frontier warnings, `guard_watch` emergent events (`nov_sima_guanzhong_watch`) |

## 6. Medicine, Craftsmanship & Quiet Diplomacy

| # | New Key | English Prompt | Target Event Types / Examples |
| ---: | --- | --- | --- |
| 26 | `huatuo_herb_clinic` | `Dense pixel art interior, serene apothecary clinic filled with hanging dried herb bundles, steaming clay medicine pots, and a gentle physician tending a soldier, 16-bit style, no text` | Plague/recovery, wounded officer events (`nov_p101_huatuo_xunyu_care`) |
| 27 | `blacksmith_forge_night` | `Dense pixel art interior, glowing orange charcoal furnace lighting an armory smithy as blacksmiths hammer steel halberds and lamellar armor plates, sparks flying, 16-bit style, no text` | Domestic `recruit`/`fortify`, equipment upgrades, weapon-craft flavor |
| 28 | `silk_loom_workshop` | `Dense pixel art interior, sunlit Shu brocade weaving hall with wooden looms, crimson and gold silk bolts, and artisans inspecting fine embroidery, 16-bit style, no text` | Specialty goods (`silk`), Victoria regional economy events |
| 29 | `tea_house_truce` | `Dense pixel art interior, quiet wooden border teahouse where two rival envoys share porcelain tea cups beside folded scrolls and warm rain outside the window, 16-bit style, no text` | Calm truce/peace negotiations, diplomatic envoys (`nov_simayi_patience_tea`) |
| 30 | `envoy_gate_welcome` | `Dense pixel art scene, grand arched city gate opening to welcome a visiting diplomatic carriage escorted by ceremonial banners, townsfolk watching respectfully, 16-bit style, no text` | Alliance offers, vassal/tribute visits (`nov_sunquan_wu_diplomacy_hall`) |

---

## Integration Notes (When Generated)
1. Save raw AI PNGs under `/tmp/mgr/rottk1_grand/scenes_raw/<key>.png`.
2. Append the 30 `key|prompt` lines to `/tmp/mgr/rottk1_grand/scene_prompts.txt`.
3. Run `python3 tools/gen_scenes.py`, `python3 tools/audit_scenes.py`, and `python3 tools/audit_scene_quality.py`.
4. Add mappings in `data/scene_art.lua` (`M.SCENES`, `M.DOMESTIC_SCENES`, `M.TITLES`, `M.BLURBS`) and run `luajit tests/run_s1_scene_art.lua`.
