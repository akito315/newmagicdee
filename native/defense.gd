extends "res://battle_types.gd"
# Godot simulation. All catalog entries, callbacks and transient object graphs
# live inside this run. No web runtime or foreign process is loaded.
# Public boundary: v_tick(command packet) returns the frame consumed by Godot.
# v_ names indicate game variables/rules, part_ names are local callbacks.
# p_ arguments are explicit and from_ values are captured by Callable.bind.


const Weave=preload("res://resonance.gd")
const Director=preload("res://director.gd")
const Bazaar=preload("res://bazaar.gd")
var counter=0
var marked=-1
func can_inscribe(i):return Bazaar.allowed(self,i)
func inscribe(_grade,i):Bazaar.acquire(self,i)

var deal = preload("res://deal.gd").new()
var v_CAST_LIMIT
var v_H
var v_LEFT
var v_MAP_FX_EDGE
var v_RIGHT
var v_TAU
var v_W
var v_WALL_BOTTOM
var v_WALL_TOP
var v_academyItems
var v_academyProfile
var v_affinityStep
var v_aimingPC
var v_allowedCards
var v_archerFan
var v_assistSetting
var v_authorAccess
var v_authorEdition
var v_autoRange
var v_baseDeployCharges
var v_baseWalkway
var v_baseWallBottom
var v_baseWallTop
var v_bossFan
var v_breachWindup
var v_cancelHandButton
var v_carryPercent
var v_chapters
var v_characterWidth
var v_chargeCapacity
var v_checkpoint
var v_chosenCards
var v_clamp
var v_cloneOutput
var v_cloneVulnerability
var v_db
var v_deckHint
var v_deviceDesigns
var v_deviceEvolutions
var v_deviceRewards
var v_distance
var v_duoRewards
var v_echoAspects
var v_elementEffects
var v_elementalSets
var v_elements
var v_enemyModels
var v_enemySpecies
var v_enemyZoom
var v_feedbackCap
var v_fieldStyles
var v_findHandButton
var v_finderGroups
var v_fixedSkillButton
var v_floaters
var v_floorProfiles
var v_frontierPlan
var v_frontierSheets
var v_frontierSpecies
var v_fusionChance
var v_fusionCooldown
var v_fusionDelay
var v_fusionRadius
var v_fusionRange
var v_game
var v_gateHalfWidth
var v_gearCatalog
var v_gearColors
var v_ghosts
var v_globalCastMs
var v_handLifetimes
var v_handStickHeld
var v_iceBookDamage
var v_incantations
var v_ingress
var v_invaders
var v_invasion
var v_joystickOrigin
var v_joystickPointer
var v_keys
var v_kitNames
var v_lanes
var v_lastSave
var v_lastSpell
var v_lastTime
var v_legalGroups
var v_legendaryWeapon
var v_loadModel
var v_matchReducedMotion
var v_mode
var v_modelScale
var v_mouseAim
var v_mousePosition
var v_multiplier
var v_muzzleLength
var v_newDevices
var v_now
var v_orientationBlocked
var v_overdriven
var v_padActive
var v_padAim
var v_padCursor
var v_padMove
var v_paid
var v_panel
var v_pendingSave
var v_pendingTrade
var trade_quote={}
var v_phaseActive
var v_pointer
var v_prevRate
var v_previousStage
var v_protecting
var v_puppetAttackRange
var v_puppetEffects
var v_puppetHeroGap
var v_puppetLeash
var v_puppetPeerGap
var v_puppetReach
var v_puppetTechniqueNotes
var v_puppetTempo
var v_random
var v_rangedArts
var v_rankName
var v_rarities
var v_rarityWeights
var v_relativeAimSensitivity
var v_rewardSources
var v_rewards
var v_riteColors
var v_riteDuration
var v_riteHandNames
var v_riteImpact
var v_ritePowers
var v_riteSizes
var v_rivalGuard
var v_roleCost
var v_rolePurchases
var v_roster
var v_royalNames
var v_salvageCoins
var v_sat
var v_selected
var v_selectionMana
var v_shopPrices
var v_shopReturn
var v_shopSlot
var v_shopSlots
var v_signaturePaths
var v_signaturePatterns
var v_signatureRoots
var v_signatureSecondary
var v_slot
var v_slotLabels
var v_slots
var v_snakeSteps
var v_soundTimes
var v_sounds
var v_soundscape
var v_specialTalents
var v_spellMaterials
var v_spellMotion
var v_spells
var v_splitFan
var v_strategyRewards
var v_strongAgainst
var v_studies
var v_sweepDistances
var v_tau
var v_terrainLayout
var v_test
var v_thumbAim
var v_tierPoints
var v_touchMove
var v_towerShotInterval
var v_trapRates
var v_treasuryGear
var v_treasuryRewards
var v_trialActive
var v_trialDigest
var v_trialSessionKey
var v_twinSpacing
var v_vistaSlices
var v_walkableWall
var v_wallAim
var v_wallShift
var v_warning
var v_waves
var v_weaknessOf
var v_weapons
var v_wingIds

func _init():
	v_now = 0
	v_sounds = []
	v_soundTimes = {}
	v_pendingSave = false
	v_panel = []
	v_aimingPC = false
	v_fixedSkillButton = v_byId("clone")
	v_cancelHandButton = v_byId("cancel")
	v_findHandButton = v_byId("find")
	v_ghosts = v_byId("ghosts")
	v_assistSetting = {"checked": true}
	v_matchReducedMotion = {"matches": false}
	v_W = 1280
	v_H = 720
	v_modelScale = 1.1
	v_terrainLayout = {"extra": 0}
	v_loadModel = part_campaign_1659
	v_enemyZoom = part_campaign_1674
	v_checkpoint = {"write": part_campaign_2695, "current": part_campaign_2724, "begin": part_campaign_2738, "close": part_campaign_2764}
	v_soundscape = {"play": part_campaign_3014, "alert": part_campaign_3034, "quiet": part_campaign_3051, "hero": part_campaign_3061, "creature": part_campaign_3107}
	v_floaters = []
	v_roster = [["主角", "元素法師 · 普通操作", "手動選擇開分身的時機，讓幻影與你同步出牌。"], ["女主角", "傀儡召喚師 · 簡易操作", "傀儡自動巡守及救城。普通傀儡可互相合擊；倍化召來的進階傀儡獨立攻敵。"], ["宿敵", "陷阱法師 · 高手向", "充能佈陣，場上不限數量。技 Lv 2／3 每枚可爆兩／三次。以元素牌掃過陷阱，製成灼燒、緩速、定身、擊退或混合地雷。蓄滿或注入元素後，爆風可消除敵彈。"], ["跟班", "魔導器工匠 · 炮台指揮", "可直接用魔導器出牌。先在城牆前緣架塔，再向敵人出牌，可指揮塔芯照射，最多再折射十一敵。"]]
	v_weapons = [{"name": "燼晶杖", "rarity": "精良", "icon": "焰", "effect": "火彈濺射半徑 68 · 火系牌傷害 +15%", "element": 0, "splash": 68}, {"name": "雙弦風弩", "rarity": "稀有", "icon": "羽", "effect": "分射兩敵 · 攻速 +20%", "element": 3}, {"name": "星紋重錘", "rarity": "稀有", "icon": "鎚", "effect": "重擊單體 · 作用範圍 +15%", "element": null}]
	v_legendaryWeapon = {"name": "AK-47", "rarity": "傳說", "icon": "銃", "effect": "連續三發無屬性攻擊 · 選牌時仍會射擊", "element": null, "burst": true}
	v_slotLabels = {"weapon": "武器", "armor": "防具", "charm": "飾品"}
	v_gearColors = {"普通": "#e9dfce", "精良": "#8aebae", "稀有": "#82c8ff", "史詩": "#dfacff", "傳說": "#ffd16b"}
	v_gearCatalog = (_items(_map(v_weapons, part_campaign_4611)) + [{"slot": "weapon", "name": "見習短杖", "rarity": "普通", "icon": "杖", "element": null, "damage": 5, "effect": "每次自動發射一枚無屬性魔彈，基礎傷害 5"}, {"slot": "weapon", "name": "霜晶權杖", "rarity": "史詩", "icon": "霜", "element": 1, "damage": 9, "effect": "水彈基礎傷害 9，命中定身 0.6 秒"}, {"slot": "armor", "name": "守衛皮甲", "rarity": "普通", "icon": "甲", "guard": 1, "effect": "每次受擊減少 1 點傷害"}, {"slot": "armor", "name": "遊俠輕靴", "rarity": "精良", "icon": "靴", "stride": 0.16, "effect": "牆頂移動速度 +16%"}, {"slot": "armor", "name": "守夜鎖甲", "rarity": "稀有", "icon": "鎧", "guard": 3, "effect": "每次受擊減少 3 點傷害"}, {"slot": "armor", "name": "幻影斗篷", "rarity": "史詩", "icon": "影", "guard": 2, "grace": 0.45, "effect": "受擊傷害 −2，受擊後無敵延長 0.45 秒"}, {"slot": "charm", "name": "銅星指環", "rarity": "普通", "icon": "環", "reach": 24, "effect": "手牌施法射程 +24，受最大射程限制"}, {"slot": "charm", "name": "潮汐吊墜", "rarity": "精良", "icon": "潮", "regen": 0.2, "effect": "MP 自然回復速度 +20%"}, {"slot": "charm", "name": "擴散稜鏡", "rarity": "稀有", "icon": "晶", "area": 0.22, "effect": "手牌法術作用範圍 +22%"}, {"slot": "charm", "name": "星潮之印", "rarity": "史詩", "icon": "印", "regen": 0.3, "area": 0.12, "effect": "MP 回復速度 +30%，法術作用範圍 +12%"}] + _items(_map([{"slot": "weapon", "name": "夜紋匕首", "rarity": "普通", "element": null, "damage": 4, "interval": 1.35, "effect": "每 1.35 秒發動 4 點單體攻擊"}, {"slot": "weapon", "name": "巡城短弓", "rarity": "普通", "element": null, "damage": 7, "interval": 2.2, "effect": "每 2.2 秒射出 7 點單體箭矢"}, {"slot": "weapon", "name": "珊瑚潮杖", "rarity": "精良", "element": 1, "damage": 5, "interval": 1.8, "effect": "每 1.8 秒發射水彈，定身 0.6 秒"}, {"slot": "weapon", "name": "玄岩戰錘", "rarity": "精良", "element": 2, "damage": 12, "push": 12, "effect": "土系重擊 12 點，擊退 12 距離"}, {"slot": "weapon", "name": "餘燼香爐", "rarity": "稀有", "element": 0, "damage": 8, "splash": 90, "effect": "火擊濺射半徑 90，火系牌傷害 +15%"}, {"slot": "weapon", "name": "風葉長弓", "rarity": "稀有", "element": 3, "damage": 8, "interval": 1.65, "effect": "每 1.65 秒發射風箭並分射，普攻加速 20%"}, {"slot": "weapon", "name": "冰棘三叉戟", "rarity": "史詩", "element": 1, "damage": 10, "root": 1, "pierce": true, "effect": "水擊 10 點，定身 1 秒，穿透至後方一名敵人"}, {"slot": "weapon", "name": "隕星權杖", "rarity": "史詩", "element": 2, "damage": 18, "push": 22, "interval": 3, "effect": "每 3 秒造成 18 點土傷，擊退 22 距離"}, {"slot": "armor", "name": "哨兵護脛", "rarity": "普通", "stride": 0.08, "effect": "牆上移速 +8%"}, {"slot": "armor", "name": "灰巷斗篷", "rarity": "普通", "grace": 0.12, "effect": "受擊無敵延長 0.12 秒"}, {"slot": "armor", "name": "鐵趾戰靴", "rarity": "精良", "guard": 1, "stride": 0.1, "effect": "受傷 −1，移速 +10%"}, {"slot": "armor", "name": "常春藤肩甲", "rarity": "精良", "pickupHeal": 4, "effect": "吸收裝備時回復 4 HP"}, {"slot": "armor", "name": "荊棘盾", "rarity": "稀有", "guard": 2, "thorns": 8, "effect": "受傷 −2，受擊時對附近敵人造成 8 點反擊"}, {"slot": "armor", "name": "霜絨披肩", "rarity": "稀有", "grace": 0.34, "stride": 0.12, "effect": "受擊無敵延長 0.34 秒，移速 +12%"}, {"slot": "armor", "name": "翠脊胸甲", "rarity": "史詩", "guard": 3, "pickupHeal": 7, "effect": "受傷 −3，吸收裝備時回復 7 HP"}, {"slot": "armor", "name": "金翼盔", "rarity": "史詩", "stride": 0.23, "grace": 0.28, "effect": "移速 +23%，受擊無敵延長 0.28 秒"}, {"slot": "charm", "name": "琥珀單鏡", "rarity": "普通", "reach": 15, "area": 0.04, "effect": "施法距離 +15，範圍 +4%"}, {"slot": "charm", "name": "流沙時計", "rarity": "普通", "haste": 0.1, "effect": "額外出牌回復速度 +10%"}, {"slot": "charm", "name": "汐音貝墜", "rarity": "精良", "regen": 0.14, "reach": 18, "effect": "回魔速度 +14%，施法距離 +18"}, {"slot": "charm", "name": "弦月羅盤", "rarity": "精良", "reach": 35, "linger": 1, "effect": "施法距離 +35，HIT 衰減延後 1 秒"}, {"slot": "charm", "name": "虹晶星儀", "rarity": "稀有", "area": 0.16, "regen": 0.12, "effect": "範圍 +16%，回魔速度 +12%"}, {"slot": "charm", "name": "銀羽胸針", "rarity": "稀有", "haste": 0.25, "linger": 1.5, "effect": "額外出牌回復速度 +25%，HIT 衰減延後 1.5 秒"}, {"slot": "charm", "name": "月石天盤", "rarity": "史詩", "reach": 55, "area": 0.18, "effect": "施法距離 +55，範圍 +18%"}, {"slot": "charm", "name": "風暴聖杯", "rarity": "史詩", "regen": 0.24, "haste": 0.28, "effect": "回魔速度 +24%，額外出牌回復速度 +28%"}], part_campaign_7866)))
	v_legendaryWeapon["slot"] = "weapon"
	v_baseDeployCharges = 3
	v_chargeCapacity = part_campaign_9465
	v_cloneOutput = 0.9
	v_cloneVulnerability = 1.1
	v_characterWidth = 32
	v_twinSpacing = (6.5 * v_characterWidth)
	v_royalNames = ["焚天星雨", "凜冬天幕", "地脈崩裂", "白虎風暴"]
	v_fieldStyles = {"frost": ["暴風雪", 4, 5, 3], "sand": ["沙塵暴", 6, 8, 3], "fire": ["天火雨", 0, 5, 7], "gale": ["逆風嘯", 3, 4, 6], "quake": ["裂地震波", 2, 2.5, 14]}
	v_autoRange = 280
	v_towerShotInterval = 1.45
	v_rangedArts = Ledger.new(false, [16, 17, 19, 20, 22, 23, 24, 25, 29, 30, 31, 32, 33, 36, 37])
	v_salvageCoins = {"普通": 1, "精良": 2, "稀有": 4, "史詩": 6, "傳說": 10}
	v_muzzleLength = 28
	v_echoAspects = [5, 10, 12, 9]
	v_kitNames = ["分身", "傀儡", "陷阱", "箭塔"]
	v_puppetAttackRange = 450
	v_puppetLeash = (18 * v_characterWidth)
	v_puppetHeroGap = 62
	v_puppetPeerGap = 50
	v_spellMaterials = {1: {"name": "火", "tile": 0, "ink": "#ff8641", "motion": "plume"}, 2: {"name": "水", "tile": 1, "ink": "#8cdeff", "motion": "wave"}, 4: {"name": "土", "tile": 2, "ink": "#dfba83", "motion": "spires"}, 8: {"name": "風", "tile": 3, "ink": "#a9fada", "motion": "vortex"}, 3: {"name": "蒸汽", "tile": 4, "ink": "#ffe2ca", "motion": "cloud", "blind": 1.2}, 5: {"name": "熔岩", "tile": 5, "ink": "#ff7834", "motion": "fissure", "scorch": 3}, 9: {"name": "烈焰旋風", "tile": 6, "ink": "#ff9b36", "motion": "vortex", "push": 28, "scorch": 1}, 6: {"name": "泥流", "tile": 7, "ink": "#cf9d69", "motion": "wave", "slow": 2.4}, 10: {"name": "水龍捲", "tile": 8, "ink": "#8fcbff", "motion": "waterspout", "pull": 44, "delay": 1.2}, 12: {"name": "沙塵", "tile": 9, "ink": "#ebc18d", "motion": "gust", "blind": 0.8, "slow": 1.4}, 7: {"name": "火山", "tile": 10, "ink": "#ffa372", "motion": "eruption", "scorch": 2, "delay": 1.6}, 11: {"name": "蒸汽風暴", "tile": 11, "ink": "#d9f4ff", "motion": "burst", "root": 0.95, "blind": 0.65}, 13: {"name": "熔岩風暴", "tile": 12, "ink": "#ffad66", "motion": "meteor", "push": 48, "delay": 1.4}, 14: {"name": "大地洪流", "tile": 13, "ink": "#8ef1da", "motion": "whirlpool", "pull": 52, "slow": 1.8}, 15: {"name": "四象共鳴", "tile": 14, "ink": "#e9b3ff", "motion": "rift", "pull": 32, "root": 1.2, "delay": 1.8}}
	v_handLifetimes = {"single": 0.64, "pair": 0.74, "triple": 0.81, "straight": 0.84, "flush": 0.88, "house": 0.9, "four": 0.87, "royal": 0.94}
	v_enemySpecies = [{"art": "raider", "name": "哥布林突襲兵", "element": 2, "rank": "步兵", "tactics": "第 4 波起，金色箭嘴標記側翼破城兵。到牆前橙圈蓄滿會重擊。蓄力時打掉 15% 最大生命、定身、致盲或推離防線可打斷。"}, {"art": "archer", "name": "骷髏弓手", "element": 0, "rank": "射手", "tactics": "瞄準後射出一箭。見到金色瞄準線先橫移，可以引佢射向舊位置。"}, {"art": "void-bat", "name": "裂縫翼獸", "element": 3, "rank": "飛行近戰", "tactics": "沿戰場飛近防線，貼身攻擊工事。趁佢同前排聚埋，用範圍牌型一齊打。"}, {"art": "void-wolf", "name": "霜脊魔狼", "element": 1, "rank": "稀有敵人", "tactics": "向目標散射三發，第 3 波起每隔 5 波擊倒可揀增幅。拉開距離，從兩發之間穿過。"}, {"art": "siege-ogre", "name": "裂縫守衛", "element": 2, "rank": "第 5、15、25、35 波小王", "tactics": "以三發扇形彈幕掩護攻城。佢耐打，可以先清走兩翼敵人，留空位避彈。"}, {"art": "overlord", "name": "裂縫領主", "element": 3, "rank": "第 10、20 波首領", "tactics": "連成七線嘅彈幕覆蓋城牆。橫移避開正前方，再用弱點元素集中攻擊。"}]
	v_enemyModels = _map(v_enemySpecies, part_campaign_63611)

	v_signaturePaths = [[["鏡步", [["swift-echo", "逐影步", "分身巡邏移速提高 15%。"], ["watchful-echo", "鏡哨", "分身每次重新評估走位提早 0.25 秒。"], ["quick-echo", "殘光先鋒", "新分身可立即嘗試普通攻擊。"], ["long-echo", "遠望鏡", "分身普通攻擊索敵距離增加 36。"], ["keen-echo", "千面之刃", "分身普通攻擊及武器射擊的攻速加成增加 18 個百分點。"]]], ["咒紋", [["mana-well", "燭芯", "主角開局 MP 及上限各增加 1。"], ["long-rune", "延筆", "主角及同步分身的牌型施法距離增加 20，受戰場射程上限約束。"], ["wide-rune", "拓印", "主角及同步分身的牌型作用範圍加成增加 6 個百分點。"], ["steady-rune", "銘心", "HIT 開始衰減前的等候時間延長 2 秒。"], ["mirror-mana", "返照", "每次成功召喚分身回復 1 MP，每次發動計一次。"]]], ["守心", [["blood-seal", "赤心石", "主角生命上限及開局生命增加 8，分身複製召喚時的生命。"], ["mirror-ward", "護影衣", "主角與分身受擊後的無敵時間延長 0.12 秒。"], ["field-balm", "隨身藥", "拾到裝備時回復量增加 2 HP，低血量沿用雙倍規則。"], ["return-banner", "歸陣旗", "完成一波時，主角及存活分身各額外回復 3 HP。"], ["birth-ward", "初現結界", "每個新分身出現時至少有 1.2 秒無敵。"]]]], [["機關", [["quick-feet", "走絲輪", "傀儡巡邏移速提高 15%。"], ["intent", "觀陣目", "傀儡重新選擇附近巡邏位置的間隔由 0.55 減至 0.38 秒。"], ["winding", "預上發條", "新傀儡首次普攻的準備時間縮短 0.35 秒。"], ["rhythm", "雙擒縱輪", "傀儡普通射擊間隔縮短 0.15 秒。"], ["vigil", "守門機心", "傀儡普攻命中正在蓄勢破門的敵人時威力增加 15%。"]]], ["合奏", [["link-span", "延絲", "普通傀儡尋找合擊同伴的半徑由 200 增至 225。"], ["duet", "雙絲和音", "有合適同伴時，合擊機率由 30% 升至 35%。"], ["ensemble", "第三琴弦", "邀請第三、第四名普通傀儡加入合擊的機率由 45% 升至 60%。"], ["encore", "再奏齒輪", "合擊冷卻由 2 秒縮短至 1.5 秒。"], ["chord", "共鳴匣", "普通傀儡合擊的直接傷害增加 15%。"]]], ["導絲", [["quick-thread", "急收線", "元素配對時傀儡準備下一次普攻的時間縮短至最多 0.09 秒。"], ["spool", "長線軸", "每隻傀儡可儲存的急射次數由 6 增至 8。"], ["accelerator", "輕梭", "連續急射之間的間隔由 0.32 減至 0.26 秒。"], ["inlay", "銘線芯", "配對元素牌給予傀儡的永久本局充能增量提高 15%。"], ["thread-blade", "穿梭刃", "傀儡繼承武器的濺射或穿透傷害增加 18%。"]]]], [["佈雷", [["short-fuse", "短引線", "地雷落地至蓄滿的時間由 1.5 秒縮短至 1.25 秒。"], ["fast-throw", "飛星扣", "投擲地雷的飛行時間縮短 20%。"], ["sensitive", "感壓盤", "偵測與爆風共用半徑上限增加 8，成長速度不變。"], ["reset-spring", "復位彈簧", "可重爆地雷再次武裝的等待時間縮短 0.3 秒。"], ["fresh-charge", "輪替彈匣", "技 1 每份陷阱充能的回復時間縮短 0.4 秒。"]]], ["爆芯", [["mine-core", "裂紋爆芯", "每次地雷爆炸基礎威力增加 3。"], ["tuning", "疊刻", "向已有地雷注入手牌時，增幅由 0.35 升至 0.40。"], ["pressure", "雙壓盤", "每次用一對注入地雷，共用半徑上限增加 25，最多增加 50。成長速度不變。"], ["siege-mine", "斷甲釘", "地雷爆炸命中小王或領主時傷害增加 12%。"], ["full-charge", "臨界晶體", "蓄滿地雷的直接爆炸傷害倍率由 1.5 升至 1.65。"]]], ["封鎖", [["cinder", "餘燼彈殼", "火地雷的持續燃燒延長 1 秒。"], ["brine", "寒潮閥", "水地雷的緩速延長 1 秒。"], ["anchor", "地錨", "土地雷的定身額外延長 0.5 秒。"], ["wind-shear", "反衝翼", "風地雷的擊退距離由 48 增至 60。"], ["null-shell", "消彈幕", "已蓄滿或注入元素的地雷，消除敵彈的半徑額外增加 20。"]]]], [["校炮", [["bore", "校準膛線", "元素戰塔首擊基礎威力增加 2。"], ["gears", "快轉齒輪", "受指揮的元素戰塔射擊間隔縮短 0.13 秒。"], ["command-time", "長鳴哨", "每次部署或下令後，元素戰塔的開火時間延長 0.6 秒。"], ["lock", "鷹眼鏡", "指揮落點搜尋敵人的半徑由 80 增至 100。"], ["conductor", "黃銅指揮杖", "每次指令注入戰塔首發的手牌威力加成由 65% 升至 80%。"]]], ["跳電", [["bridge", "弧光橋", "連鎖彈尋找下一目標的距離增加 20。"], ["relay", "瞬導線圈", "連鎖彈跳往下一目標的間隔由 0.10 減至 0.075 秒。"], ["overcoil", "過載線圈", "連鎖彈對遠攻敵人的傷害增加 12%。"], ["breaker", "破陣電弧", "連鎖彈對小王及領主的傷害增加 12%。"], ["endcap", "尾電容", "彈跳強度降至 70% 或以下時，每一跳額外造成 4 點基礎傷害，沿用該跳元素生剋。"]]], ["工事", [["rivets", "鉚釘座", "元素戰塔耐久度額外增加 4 點。"], ["bracing", "斜撐甲", "元素戰塔先減免 1 點傷害（最低 1 點），再計護甲和力場。"], ["field-tools", "修塔扳手", "向元素戰塔成功下令時回復 2 耐久，最高回到上限。"], ["repair-gate", "榫接城門", "每守完一波，額外修復 2 點城門耐久。"], ["quick-rack", "備用炮架", "技 1 每份炮架充能的回復時間縮短 0.4 秒。"]]]]]
	v_signaturePatterns = [[["pair", "雙鏡斬"], ["triple", "三星裂印"], ["straight", "逐光長蛇"], ["house", "赤鏡王冠"], ["royal", "萬象天鏡"]], [["single", "穿針引魂"], ["pair", "雙線繭"], ["flush", "五色織陣"], ["house", "絲庭舞會"], ["royal", "星幕終曲"]], [["pair", "雙生封印"], ["straight", "連環雷脈"], ["flush", "五芒禁地"], ["four", "四鎖葬陣"], ["royal", "封界深淵"]], [["single", "穿甲信標"], ["triple", "三角火網"], ["straight", "磁軌列陣"], ["four", "四柱轟鳴"], ["royal", "天頂主炮"]]]
	v_signatureSecondary = ["隔 0.18 秒再造成半額傷害", "命中時定身 0.6 秒", "命中時延後敵人射擊至少 1.2 秒", "命中時擊退 18 距離，領主只退 5"]
	v_riteHandNames = {"single": "單張", "pair": "對子", "triple": "三條", "straight": "蛇", "flush": "同花", "house": "骷髏", "four": "四條", "royal": "同花順"}
	v_riteSizes = [36, 46, 57, 70, 85]
	v_ritePowers = [8, 11, 14, 18, 24]

	v_riteColors = ["#ffae69", "#ffd579", "#be9aff", "#71e5db"]
	v_riteDuration = 1.02
	v_riteImpact = 0.34
	v_carryPercent = 25
	v_roleCost = 150
	v_rolePurchases = ["", "hero-puppeteer", "hero-trapper", "hero-engineer"]
	v_trialSessionKey = "newmagicdee.authorTrial"
	v_trialDigest = "707bb36a906474b4da9bc8f498314d5273ca1ac50735359f1f4b9d59fd42ff89"
	v_trialActive = false
	v_authorAccess = part_campaign_72604
	v_authorEdition = false
	v_puppetTechniqueNotes = {"ward": "操偶師無敵 3.5 秒，首次擋下反擊 45%。", "frost": "操偶師定身 340 單位內敵人 3 秒，冰環衝擊 25%。", "surge": "操偶師護住前方 165 單位、左右各 260 單位，擊退 120，領主 30，衝擊 35%。", "arc": "操偶師電擊七敵，跳距 220，首擊 95% 波次基準威力，後續 85／70／55／40／30／20%。擊落飛行怪暈眩 1.5 秒。"}
	v_studies = [{"id": "stride", "name": "輕步", "cost": 80, "detail": "四名角色移速 +7%。", "tactic": "遠攻波橫移避彈時，更快穿過兩輪射擊之間的空隙。"}, {"id": "mana", "name": "魔力儲備", "cost": 150, "detail": "開局 MP 與上限各 +1。", "tactic": "同花順消耗 5 MP。留多一點魔力，可以接出一手對子。"}, {"id": "masonry", "name": "城牆修繕", "cost": 200, "detail": "每守完一波，城門回復 2 點耐久，最多回復至 100。", "tactic": "適合守得住攻勢、但每波都有零星敵人摸到城門的打法。"}, {"id": "ward", "name": "星紋護盾", "cost": 300, "cd": 12, "detail": "技 2 · 自身無敵 2 秒。首次擋下攻擊反擊 45% 波次基準威力。冷卻 12 秒。", "tactic": "敵彈交疊、退路被封時啟動。護盾只保護施術者。"}, {"id": "frost", "name": "霜鎖結界", "cost": 400, "cd": 10, "detail": "技 2 · 定身身邊 250 單位內的敵人 2 秒。冰環衝擊 25% 波次基準威力。冷卻 10 秒。", "tactic": "靠近正蓄力破門的敵人再開結界，可以打斷蓄力。"}, {"id": "resonance", "name": "異色共鳴", "cost": 240, "detail": "連續兩手打出不同主元素，第二手回復 1 MP。每 8 秒可觸發一次。", "tactic": "主元素取張數最多的元素，同數依火、水、土、風排序。第一手建立共鳴，免費追擊不會消耗共鳴。"}, {"id": "surge", "name": "退軍號角", "cost": 350, "cd": 11, "detail": "技 2 · 城牆前方 120 單位、你左右各 180 單位內，敵軍被推後 80 單位，領主被推後 20。衝擊 35% 波次基準威力。冷卻 11 秒。", "tactic": "走到被包圍的城段吹響號角，替下一手牌爭取時間。"}, {"id": "rampart", "name": "地脈長垣", "cost": 380, "cd": 12, "detail": "技 2 · 在近城半場築起闊 400 的岩牆。耐久 48，維持 6 秒。攔住陸地怪，空中怪和飛彈可越過。冷卻 12 秒。", "tactic": "拖動圖示選址，放手築牆。手柄按住下方鍵用右搖桿，鍵盤按住 E 配方向鍵，Esc 取消。"}, {"id": "arc", "name": "連星引雷", "cost": 420, "cd": 8, "detail": "技 2 · 擊中最接近城牆的敵人，再跳向 160 單位內的敵人，最多五敵。首擊 80% 波次基準威力，後續 85／70／55／40%。電擊令飛行怪墜地暈眩 1.5 秒，首領另計抗性。冷卻 8 秒。", "tactic": "敵人排成隊時出手。閃電會跳向最近的新目標，每個目標最多受擊一次。"}]
	v_academyProfile = {"gold": 0, "owned": [], "equipped": null, "best": [0, 0, 0, 0]}
	v_signatureRoots = [{"id": "afterimage", "hero": 0, "name": "留影沙漏", "cost": 200, "detail": "主角分身持續時間延長 2 秒，技能冷卻與持續時間的差距維持原值。", "tactic": "在敵群抵達前召喚，讓同一批幻影多跟一手牌。"}, {"id": "silk-core", "hero": 1, "name": "牽絲銘印", "cost": 200, "detail": "女主角傀儡的普通攻擊基礎威力提高 10%。", "tactic": "傀儡會優先狙擊攻城敵人，遠處走位時仍能支援城門。"}, {"id": "blast-ring", "hero": 2, "name": "擴爆刻環", "cost": 200, "detail": "宿敵地雷的爆炸半徑增加 12%。", "tactic": "在敵彈密集的路線部署，蓄滿的地雷可以在更大範圍消除敵彈。"}, {"id": "far-sight", "hero": 3, "name": "遠星瞄鏡", "cost": 200, "detail": "跟班元素戰塔的首次索敵及指揮射程增加 12%。", "tactic": "架塔後瞄準遠處敵人出牌，可以提早指揮戰塔連射。"}]
	v_specialTalents = (_items(v_signatureRoots) + _items(v_createSignatureNodes(v_signatureRoots)))
	v_academyItems = (_items(v_studies) + _items(v_specialTalents) + _items(_map(v_roster, part_campaign_75659)))

	v_deviceDesigns = [["fireSeal", "焰芯火漆", part_campaign_80525], ["waterSeal", "潮汐水印", part_campaign_80582], ["earthSeal", "鎮石印", part_campaign_80632], ["windSeal", "逆風羽印", part_campaign_80690], ["twin", "雙星引線", part_campaign_80747], ["rings", "三環消矢", part_campaign_80808], ["ruler", "蛇紋鐵尺", part_campaign_80867], ["bellows", "棄火風箱", part_campaign_80934], ["wheel", "城巡飛輪", part_campaign_80998], ["toolkit", "戰地工箱", part_campaign_81067], ["bounty", "賞金沙漏", part_campaign_81136], ["prism", "透支稜鏡", part_campaign_81196]]
	v_deviceEvolutions = [{"id": "meteor", "name": "熔爐流星", "parts": ["棄火風箱", "聚能"], "effect": "火炭命中後在 64 距離內造成一半傷害。"}, {"id": "orbit", "name": "巡天星環", "parts": ["城巡飛輪", "遊擊步法"], "effect": "飛輪射程由 220 增至 300，可同時射向三敵。"}, {"id": "glacier", "name": "冰河刻度", "parts": ["蛇紋鐵尺", "冰之書"], "effect": "蛇紋鐵尺另外定身 0.8 秒。"}, {"id": "bastion", "name": "雙星要塞", "parts": ["戰地工箱", "城防工事"], "effect": "Pair 亦能觸發工箱維修。"}]
	v_deviceRewards = _map(v_deviceDesigns, part_campaign_81660)
	v_iceBookDamage = 8

	v_vistaSlices = [0, 280, 540, 740, 1000, 1280]
	v_floorProfiles = [[[24, 174, 1032], [74, 255, 987], [120, 304, 1016], [200, 330, 1042], [250, 273, 1024], [304, 198, 969], [349, 170, 950], [410, 146, 986], [466, 132, 1092], [500, 128, 1152]], [[28, 284, 926], [94, 371, 888], [157, 300, 966], [211, 243, 1032], [278, 208, 967], [332, 174, 1001], [405, 212, 950], [462, 152, 1047], [500, 128, 1115]], [[24, 312, 981], [81, 286, 946], [147, 263, 942], [218, 198, 1035], [280, 168, 1050], [348, 198, 1030], [415, 246, 966], [464, 166, 1080], [500, 128, 1152]], [[159, 449, 831], [181, 310, 965], [213, 207, 1060], [255, 128, 1152], [358, 132, 1148], [423, 128, 1152], [468, 145, 1135], [500, 128, 1152]], [[155, 451, 829], [178, 304, 976], [215, 220, 1060], [268, 148, 1132], [327, 132, 1148], [409, 151, 1129], [465, 224, 1056], [500, 204, 1076]], [[137, 496, 784], [160, 326, 954], [201, 179, 1101], [256, 131, 1149], [327, 156, 1124], [384, 165, 1115], [444, 152, 1128], [500, 138, 1142]]]
	v_gateHalfWidth = 48

	v_sweepDistances = [300, 350, 400, 450]
	v_lanes = [(-0.32), 0, 0.32]
	v_snakeSteps = 32
	v_chapters = ["黑岩前線", "潮痕裂谷", "熔灰荒原", "虛空王座", "迴音晶窟", "日蝕樹冠"]
	v_invaders = _invoke(v_loadModel, ["invaders"])
	v_incantations = _invoke(v_loadModel, ["incantations"])
	v_invasion = [["岩甲先鋒", 2, "第 3 波起 · 前衛", "正面減傷 55%。用土牌破甲，或從側面命中。"], ["潮汐投手", 1, "第 6 波起 · 投擲", "橙圈鎖定舊位置，水球錯時落地。見圈先橫移。"], ["裂縫祭司", 3, "第 9 波起 · 支援", "綠環蓄滿會為附近同伴加盾。蓄力時定身或打掉 12% 生命即可中斷。"], ["焚城甲蟲", 0, "第 21 波起 · 自爆", "接近正中城門或防禦工事後蓄力 1.8 秒。擊倒、擊退或定身阻止爆破。"], ["灰燼刀螳", 0, "第 21 波起 · 突襲", "沿兩翼交叉突進。見赤色預警可提前用控制牌攔截。"], ["深海歌妖", 1, "第 21 波起 · 遠攻", "向舊位置錯時三連射。等第一發鎖定後向同一側移動。"], ["風暴鴉后", 3, "第 30 波首領", "兩輪扇形風刃交錯。半血後第二輪加闊，留意翼尖蓄光。"], ["裂界巨神", 2, "第 40 波首領", "岩拳同時標出落石區及扇形彈道。半血後追加第二排落石。"]]
	for u_97461 in _items(v_invasion):
		var u_97471 = u_97461
		var v_name = _read(u_97471,0)
		var v_element = _read(u_97471,1)
		var v_rank = _read(u_97471,2)
		var v_tactics = _read(u_97471,3)
		_push(v_enemySpecies, [{"name": v_name, "element": v_element, "rank": v_rank, "tactics": v_tactics, "art": "invaders"}])
		_push(v_enemyModels, [v_invaders])
	v_bossFan = [(-0.36), (-0.24), (-0.12), 0, 0.12, 0.24, 0.36]
	v_archerFan = [(-0.17), 0, 0.17]
	v_splitFan = [(-0.51), (-0.38), (-0.25), (-0.12), 0.12, 0.25, 0.38, 0.51]

	v_tierPoints = [0, 1, 2, 4, 5, 6, 8, 12]
	v_elementalSets = [["焰芯火漆", "棄火風箱", "赤焰銘文", "火偶・散焰"], ["潮汐水印", "冰之書", "深潮銘文", "水偶・寒鎖"], ["鎮石印", "城防工事", "磐岩銘文", "土偶・裂片"], ["逆風羽印", "遊擊步法", "嵐風銘文", "風偶・穿雲"]]
	v_elementEffects = ["餘燼 0.45 秒後 6→10 傷害", "緩速 1.4 秒 25→36%", "破甲 1.8 秒增傷 14→22%", "擊退 20→32"]
	v_puppetEffects = ["主擊向 72 內擴散 70% 傷害", "單體減速 60% 持續 1.4 秒", "向附近隨機分裂三枚土彈，每枚 40–70%", "直線貫穿，首敵 100%，其後每敵 80%"]
	v_strategyRewards = ([{"name": "陷阱升級", "purpleOnly": true, "icon": 17, "available": part_campaign_104267, "describe": part_campaign_104323, "apply": part_campaign_104377}, {"name": "沙塵暴", "purpleOnly": true, "icon": 23, "available": part_campaign_104455, "describe": part_campaign_104485, "apply": part_campaign_104533}, {"name": "元素導流器", "legendaryOnly": true, "conduit": true, "icon": 17, "available": part_campaign_104626, "describe": part_campaign_104655, "apply": part_campaign_104700}, {"name": "元素力場發生裝置", "icon": 16, "available": part_campaign_104746, "describe": part_campaign_104798, "apply": part_campaign_104844}] + _items(_map(v_elementalSets, part_campaign_104893)) + _items(_map(v_elementalSets, part_campaign_105076)))

	v_frontierSpecies = [["鋸鐘螺", 2, "厚螺殼排成縱列，沿牆聚到正門才伸出齒盤磨門。趁未散開以一對貫穿。"], ["裂音蛾", 3, "雙翼如缺口音叉。兩翼夾入同一列，交會時用骷髏掃掉。"], ["鏡囊水母", 1, "透明鏡囊掛在細鬚上。借一支晶柱折射短束，亮囊時沿白線反找本體。"], ["窯背蜈蚣", 0, "背甲逐節亮紅，轉身向側方吐出成列熔珠。橫移到暗節對應的空位。"], ["銀漿鰩", 1, "扁翼貼地，在礦脈分岔處橫滑一次。看尾尖指向，在出口截擊。"], ["耙晶鼴", 2, "推動一枚晶球靠城，抬爪才會推出。先殺鼴或打碎已滾動的球。"], ["管風鷺", 3, "長頸有兩排管孔，先後射出兩道平行音刃。站在兩線間或整體避開。"], ["爐心蠹", 0, "接近正中城門或防禦工事才收足倒數。擊退或定身可中止，單次只派一隻。"], ["雙喉洞螈", 1, "左右喉囊各借一柱，輪流點亮。擊破本體可一併取消未發的回聲。"], ["赤瓷窯靈", 0, "窯門開合，將鄰近一具空螺殼燒成投射物。趁開門集火，或避開落點。"], ["懸鐘蛛后", 3, "屈足吊鐘，絲線繃直前選定擺向。看鐘影移到短擺端。"], ["百喉岩鯨", 2, "巨顎、石管列及鰓室佔據礦床。沿發光晶脈破壞當次發聲的鰓室。"], ["木靴果兵", 2, "橡果大足，兩兩踏根前進。到分岔才分開，一對可在分路前打穿。"], ["翼籽鼯", 3, "四肢展成楓籽帆，滑到另一側合翼低飛。先看地上葉形落影。"], ["露壺蝸", 1, "背負透明水壺。壺滿後在前路鋪一條滑道，讓下一隊果兵換根一次。破壺可保留原路。"], ["燭蕊雀", 0, "細喙叼一枚燈蕊，停在枝頭後俯衝投出火種。鳥喙垂下時已鎖位，走出落圈。"], ["纏根獸", 2, "寬肩像兩截枯木。停步把雙根纏向最近工事，拉緊才扣耐久。沿繃緊的根反打本體。"], ["翻葉螳", 3, "葉翅如剪，主動越線後剪向掠過點前方。剪口朝向在半空鎖定，避開尖端。"], ["垂露蘭", 1, "花瓣向下蓄露，沿同一樹枝由遠至近依次滴落。跟在已落完的水滴後走。"], ["炭球豕", 0, "背上松果逐瓣張開，近城時將三枚炭果推向不同工事。可先控場或逐枚攔截。"], ["年輪龜", 2, "背負一截空心樹。果兵在其後排成一列，到岔口同時分道。提早貫穿可拆隊。"], ["織風天蠶", 3, "巨大纖維帆拖着長索，指揮下一支滑翔隊改道。落影鎖定前擊倒本體，隊伍回原路。"], ["燈籠蜂侯", 0, "腰掛雙燈巢，振翅時要將一座蜂巢送到牆前。辨認正在運送的實巢。"], ["倒生花母", 1, "倒懸花冠連接三條盤根。優先斬斷正門前的根，再保護兩側工事。"]]
	v_frontierPlan = [["第一聲", [14, 15, 16], "鋸鐘螺列隊入場，蛾群斜切。第一隻水母單獨借左柱折射，右側留空。可沿脈追殺或先清前排。"], ["冷窯", [14, 15, 16, 17], "蜈蚣橫身封一段走道，熔珠過後才有第二束折射。趁轉身以三條打開兩邊。"], ["雙喉", [14, 15, 16, 17, 22], "首隻稀有洞螈取代一組水母。左柱先響、右柱後響，拉出一條斜向退路。"], ["岔脈", [14, 15, 17, 18, 19], "鰩群橫滑換線，鼴鼠推球靠近。可用蛇掃過兩列，或先攔下距牆較近的球。"], ["鐘擺", [14, 15, 16, 17, 24], "前半段是一列一束。清掉折射手後，蛛后從側壁垂落。擺鐘期間沒有新折射。"], ["窯火", [14, 15, 17, 18, 21], "首隻爐心蠹由中路入場，鰩群先行引開注意。腹部收緊時仍可中斷。"], ["管風", [15, 16, 17, 19, 20], "兩隻鷺指向相鄰走道，沿同一方向錯時開火。音刃過後鼴鼠才放球。"], ["空殼", [14, 15, 18, 20, 23], "螺群在中路留下標記空殼，窯靈在側後開門。先攻側後可阻止投殼，先清前線則要移位。"], ["四脈齊鳴", [14, 15, 16, 17, 18, 19, 20, 21], "前組螺、蛾、水母、蜈蚣。後組鰩、鼴、鷺、蠹。每次只排一項高危攻城招。"], ["礦床醒來", [14, 15, 16, 17, 25], "兩列敵人向外讓路。鯨顎破土，左右鰓室交替亮起。晶柱控制權交給岩鯨。"], ["葉落向東", [26, 27, 28], "果兵走中根，翼籽鼯由左滑向右。首隊的葉影先亮，右側暫無遠攻。"], ["火種", [26, 27, 28, 29], "雀群點名玩家舊位置，翼籽鼯從反方向掠過。把第一圈引離下個守點。"], ["樹洞行軍", [26, 27, 28, 29, 34], "年輪龜帶長列果兵靠近分岔。先用一對沿隊列貫穿，若分散則轉用三條。"], ["雙根絞索", [26, 27, 28, 29, 30], "兩隻纏根獸錯時盯住不同工事。跟班可架交叉火線。無工事時看清落點，只有正門範圍會扣城門耐久。"], ["懸燈入城", [26, 27, 28, 29, 36], "初段滑翔隊逼玩家換線。蜂侯在風停後運巢，照亮真正的載重索。"], ["剪葉", [26, 28, 29, 30, 31], "翻葉螳剪向下風側，纏根獸從原側進場。可先截落點，再回身截根。"], ["枝上雨", [26, 27, 29, 32], "蘭花和雀群交替射擊。水滴由遠到近，火種最後才鎖定，玩家可追着已落完的水滴換位。"], ["逆向風", [26, 27, 28, 29, 31, 35], "天蠶先亮出指揮方向，然後才鎖定新落影。先殺天蠶可減少一次分兵。"], ["百果壓城", [26, 27, 28, 29, 30, 31, 32, 33], "前段炭球豕混在果兵中，後段剪葉隊與垂露蘭掩護纏根獸。兩段中間不追射。"], ["日蝕開花", [26, 27, 29, 32, 37], "清掉第一隊後，花冠倒轉。三根從地表伸向不同城段，最後改由花心吸回種莢。"]]
	v_wingIds = [2, 12, 15, 16, 20, 27, 29, 31, 35, 36, 37]
	v_frontierSheets = _map(["crystal-clan", "crown-clan", "grounded"], v_loadModel)
	for u_113674 in _items(_entries(v_frontierSpecies)):
		var u_113684 = u_113674
		var v_i = _read(u_113684,0)
		var u_113687 = _read(u_113684,1)
		var v_name_loc5 = _read(u_113687,0)
		var v_element_loc6 = _read(u_113687,1)
		var v_tactics_loc7 = _read(u_113687,2)
		var v_skin = _plus(v_i, 14)
		var v_chapter = (5 if _ok((_value(v_i) >= _value(12))) else 4)
		var v_rank_loc10 = (_last if _test(_read(["稀有", "稀有", "小王", "首領"], (_mod(v_i, 12) - 8))) else "主兵")
		var v_debut = _plus(41, _findIndex(v_frontierPlan, part_campaign_113869.bind(v_skin)))
		_push(v_enemySpecies, [{"name": v_name_loc5, "element": v_element_loc6, "tactics": v_tactics_loc7, "rank": _plus(_plus(_plus(_plus(_read(v_chapters, v_chapter), " · 第 "), v_debut), " 波 · "), v_rank_loc10)}])
		_push(v_enemyModels, [_read(v_frontierSheets, (v_chapter - 4))])
	v_wallAim = null
	v_ingress = null
	v_newDevices = [["relay", "借位法陣", "牌型", part_campaign_136151], ["loom", "風眼織機", "攔截", part_campaign_136217], ["masks", "晝夜雙面", "牌型", part_campaign_136291], ["ouro", "銜尾金環", "控場", part_campaign_136367], ["ash", "不死鳥卵", "守護", part_campaign_136439], ["glass", "凝時沙漏", "攔截", part_campaign_136519], ["wing", "踏風輪", "移動", part_campaign_136584], ["codex", "群星手札", "牌型", part_campaign_136660], ["pillar", "熔心界碑", "守城", part_campaign_136739], ["harp", "月弦回音", "回復", part_campaign_136825], ["thorn", "荊棘王冠", "控場", part_campaign_136897], ["bridge", "雙塔金橋", "守城", part_campaign_136977]]
	v_treasuryRewards = _map(v_newDevices, part_campaign_137060)
	v_treasuryGear = _map([["bell", "引路鈴杖", "優先標出射程內蓄力敵人。3 秒內出牌覆蓋標記，打斷普通敵人起手。", {"damage": 7, "interval": 1.7, "element": null}], ["pearl", "回潮螺杖", "水彈命中時回流一顆珍珠，每 4 顆回復 1 MP。", {"damage": 9, "element": 1}], ["vine", "紅棘枝杖", "普攻將地面敵人纏住 0.8 秒，若已被定身則追加一次荊刺。", {"damage": 11, "element": 2}], ["fork", "雷鳴音叉", "優先射程內的飛行怪。每第三擊放電，擊落飛行目標並傳至附近兩敵。", {"damage": 14, "interval": 1.9, "element": null}], ["padded", "蓄棉短襖", "每波擋下首發普通敵彈。", {"guard": 1}], ["boots", "霜羽靴", "移速 +8%。急轉身時踏出冰痕，凍住城前最近一敵 1 秒。冷卻 4 秒。", {"stride": 0.08}], ["cloak", "蛻影披風", "移動中擦身避彈，留下可引開瞄準、擋一發普通敵彈的殘影，持續 2 秒。冷卻 5 秒。", {"guard": 1}], ["plate", "緋晶胸甲", "減傷 2。每失去 20 HP 儲一枚紅晶，下手牌消耗紅晶，在落點擊退一圈敵人。", {"guard": 2}], ["compass", "北辰羅盤", "向正北左右 12° 內施放單張、一對或三條，射程延長 95。", {}], ["beetle", "銀甲蟲戒", "每第 5 手釋出甲蟲，修復最低耐久的塔 8 點。無受損塔則補城門 1 點。", {}], ["dice", "雙焰骰", "出一對時擲兩骰。每顆偶數骰點燃一敵，兩骰同點另回復 1 MP。", {}], ["watch", "逆潮懷錶", "滿 MP 時把每 3 點溢出的自然回魔化為一面護盾，抵擋一發普通敵彈。最多一面。", {}]], part_campaign_138055)
	_push(v_gearCatalog, _items(v_treasuryGear))

	v_duoRewards = [{"name": "萬絲交響曲", "legendaryOnly": true, "icon": 44, "available": part_campaign_148430, "describe": part_campaign_148490, "apply": part_campaign_148547}, {"name": "無限魔雷陣", "legendaryOnly": true, "icon": 45, "available": part_campaign_148639, "describe": part_campaign_148698, "apply": part_campaign_148752}]
	v_fusionRadius = 300
	v_fusionDelay = 0.18
	v_fusionCooldown = part_campaign_148856
	v_fusionRange = part_campaign_148903
	v_fusionChance = part_campaign_148956
	v_protecting = part_campaign_149002
	v_overdriven = part_campaign_149058
	v_puppetReach = part_campaign_149107
	v_puppetTempo = part_campaign_149169
	v_rivalGuard = ({"maxPercent": 35, "perSecond": 14, "perBlast": 4, "decayDelay": 14, "phaseSeconds": 3, "phaseCooldown": 45})
	v_phaseActive = part_campaign_152891
	v_feedbackCap = part_campaign_152965
	v_trapRates = [1.5, 1.35, 1.2, 1.05]
	v_LEFT = (v_W * 0.1)
	v_RIGHT = (v_W * 0.9)
	v_baseWallTop = 493
	v_baseWallBottom = 605
	v_baseWalkway = (v_baseWallBottom - v_baseWallTop)
	v_wallShift = (v_baseWalkway * 0.15)
	v_WALL_TOP = _plus(v_baseWallTop, v_wallShift)
	v_WALL_BOTTOM = _plus(v_WALL_TOP, (v_baseWalkway * 1.125))
	v_MAP_FX_EDGE = floori((v_WALL_TOP - 34))
	v_walkableWall = {"left": _plus(v_LEFT, 24), "right": (v_RIGHT - 24), "top": _plus(v_WALL_TOP, 18), "bottom": (v_WALL_BOTTOM - 14)}
	v_CAST_LIMIT = 685
	v_TAU = (PI * 2)
	v_clamp = part_campaign_157506
	v_distance = part_campaign_157573
	v_random = part_campaign_157632
	v_elements = [{"name": "火", "ink": "#ad301d", "light": "#ff8b54"}, {"name": "水", "ink": "#22608f", "light": "#69caff"}, {"name": "土", "ink": "#725024", "light": "#edc180"}, {"name": "風", "ink": "#216751", "light": "#a1f2cf"}]
	v_strongAgainst = [3, 0, 1, 2]
	v_weaknessOf = part_campaign_158045
	v_affinityStep = 0.5
	v_spells = {"single": {"name": "單張", "cost": 1, "shape": "line", "reach": 370, "size": 20, "power": 22, "pulses": 1}, "pair": {"name": "一對", "cost": 2, "shape": "line", "reach": 365, "size": 42, "power": 24, "pulses": 2}, "triple": {"name": "三條", "cost": 2, "shape": "rays", "reach": 405, "size": 14, "power": 22, "pulses": 3}, "straight": {"name": "蛇", "cost": 3, "shape": "snake", "reach": 500, "size": 38, "power": 41, "pulses": 2}, "flush": {"name": "同花", "cost": 3, "shape": "area", "reach": 425, "size": 116, "power": 31, "pulses": 3}, "house": {"name": "骷髏", "cost": 3, "shape": "cone", "reach": 470, "size": 0.56, "power": 41, "pulses": 3}, "four": {"name": "四條", "cost": 4, "shape": "sweep", "reach": 465, "size": 128, "power": 52, "pulses": 3}, "royal": {"name": "同花順", "cost": 5, "shape": "global", "reach": 500, "size": 0, "power": 63, "pulses": 4}}
	v_waves = _enumerate({"length": 60}, part_campaign_159695)
	v_rarities = [["普通", "#cbd3cf"], ["精良", "#92eab2"], ["稀有", "#8dcfff"], ["史詩", "#d8a7ff"], ["傳說", "#ffd28e"]]
	v_rarityWeights = {"level": [30, 30, 20, 15, 5], "captain": [10, 25, 30, 25, 10], "rare": [5, 20, 30, 30, 15], "boss": [0, 0, 30, 45, 25]}
	v_rewardSources = {"opening": "開局", "milestone": "固定技能強化門檻", "level": "升級", "captain": "擊倒小王", "rare": "擊倒稀有怪", "boss": "擊倒 Boss"}
	v_keys = Ledger.new(false, [])
	v_game = null
	v_mode = "title"
	v_selected = Ledger.new(false, [])
	v_legalGroups = null
	v_finderGroups = null
	v_allowedCards = Ledger.new(false, [])
	v_selectionMana = (-1)
	v_pointer = null
	v_lastTime = v_now
	v_orientationBlocked = false
	v_joystickPointer = null
	v_joystickOrigin = null
	v_touchMove = {"x": 0, "y": 0}
	v_padMove = {"x": 0, "y": 0}
	v_relativeAimSensitivity = 0.8
	v_padAim = null
	v_mouseAim = false
	v_mousePosition = null
	v_thumbAim = null
	v_padCursor = (-1)
	v_handStickHeld = false
	v_padActive = false
	v_multiplier = part_campaign_166159
	v_rankName = part_campaign_166298
	v_chosenCards = part_campaign_166399
	v_globalCastMs = 700
	v_breachWindup = 1.8

	v_rewards = (_items(v_strategyRewards) + [{"name": "倍化術式", "icon": 18, "legendaryOnly": true, "describe": part_campaign_205855, "available": part_campaign_206058, "apply": part_campaign_206101}, {"name": "法術連擊", "icon": 0, "legendaryOnly": true, "describe": part_campaign_206351, "available": part_campaign_206401, "apply": part_campaign_206433}, {"name": "時輪刻印", "icon": 0, "legendaryOnly": true, "describe": part_campaign_206533, "available": part_campaign_206578, "apply": part_campaign_206632}, {"name": "魔力泉源", "icon": 1, "describe": part_campaign_206993, "apply": part_campaign_207062}, {"name": "連詠刻印", "icon": 2, "describe": part_campaign_207213, "apply": part_campaign_207266}, {"name": "護身藥囊", "icon": 6, "describe": part_campaign_207361, "apply": part_campaign_207441}, {"name": "城門補給站", "icon": 5, "describe": part_campaign_207536, "apply": part_campaign_207607}, {"name": "遊擊步法", "icon": 7, "describe": part_campaign_207769, "apply": part_campaign_207817}, {"name": "擴域符", "icon": 16, "describe": part_campaign_207929, "apply": part_campaign_208003}, {"name": "城防工事", "icon": 9, "describe": part_campaign_208131, "apply": part_campaign_208184}, {"name": "冰之書", "icon": 8, "describe": part_campaign_208373, "available": part_campaign_208436, "apply": part_campaign_208462}, {"name": "戰塔", "icon": 10, "describe": part_campaign_208518, "apply": part_campaign_208539}, {"name": "炮塔", "icon": 11, "describe": part_campaign_208593, "apply": part_campaign_208614}, {"name": "聚能", "icon": 17, "describe": part_campaign_208669, "apply": part_campaign_208695}] + _items(v_deviceRewards) + _items(v_treasuryRewards) + _items(v_duoRewards))

	Bazaar.install(self)
	v_shopSlots = _keys(v_slotLabels)
	v_shopPrices = {"普通": 12, "精良": 24, "稀有": 42, "史詩": 70, "傳說": 140}
	v_shopSlot = "weapon"
	v_shopReturn = "playing"
	v_pendingTrade = ""
	v_previousStage = (-1)
	v_lastSpell = (-1)
	v_spellMotion = {"bind": v_bind}
	v_tau = v_TAU
	v_sat = part_campaign_221070
	v_db = {"roster": v_roster, "kitNames": v_kitNames, "enemySpecies": v_enemySpecies, "spells": v_spells, "spellMaterials": v_spellMaterials, "chapters": v_chapters, "studies": v_academyItems, "rolePurchases": v_rolePurchases, "handLifetimes": v_handLifetimes, "fieldStyles": v_fieldStyles, "weaknessOf": _map([0, 1, 2, 3], v_weaknessOf)}
	v_slot = null
	v_lastSave = 0
	v_paid = []
	v_test = false
	v_warning = ""
	v_prevRate = 1
	v_deckHint = null

func part_campaign_1659(p_x):
	return p_x

func part_campaign_1674(p_e):
	return (1.2 if _ok(p_e.get("boss")) else (1.1 if _ok(p_e.get("captain")) else 1))

func v_setGearArt(p_node: Variant = null, p_item: Variant = null):
	var base=p_item.get("base") if p_item.get("base") else p_item
	p_node["icon"] = v_gearCell(base)
	p_node["treasury"] = base.get("treasury",-1)
	p_node["relic"] = base.get("relicCell",-1)

func v_showPanel(p_title: Variant = null, p_sub: Variant = null, p_foot: Variant = null):
	v_panel = [p_title, p_sub, p_foot]
	v_stat("footnote", p_foot)

func v_stat(p_id: Variant = null, p_v: Variant = null):
	_write(v_byId(p_id), "textContent", p_v)

# A wider display may expose scenery, never a second simulation width.
func v_resizeBattlefield():
	v_terrainLayout.extra=0.
	v_LEFT=128.
	v_RIGHT=1152.
	v_walkableWall.left=152.
	v_walkableWall.right=1128.

func v_measureIngress():
	v_ingress = {"left":220,"right":1180,"bottom":186,"foot":630,"store":350}

func v_swapScene(p_index: Variant = null):
	v_game["map"] = p_index

func v_strideArt():
	pass

func v_clearPointer():
	v_pointer = null

func v_clearThumbAim():
	v_thumbAim = null

func v_playClockMs():
	return v_game.get("playElapsedMs")

func v_stopMouseAim():
	v_aimingPC = false

func v_refreshHud():
	if _ok(_read(v_game, "hand")):
		v_refreshSelection()

func v_renderHand():
	v_legalGroups = v_listLegalGroups(v_game.hand)
	v_finderGroups = v_orderFinderGroups(v_legalGroups)
	v_refreshSelection()

func part_animateHandRelease_2513(p_c):
	return p_c.get("id")

func part_animateHandRelease_2537(p_c):
	return p_c.get("id")

func v_animateHandRelease(p_type: Variant = null, p_cards: Variant = null):
	v_game["release"] = {"faces":v_game.hand.map(func(c):return c.get("face",c.id)), "type":p_type, "time": v_game.get("time"), "hand": _map(v_game.get("hand"), part_animateHandRelease_2513), "used": _map(p_cards, part_animateHandRelease_2537)}

func v_setMode(p_m: Variant = null):
	v_mode = p_m
	if (not _same(p_m, "playing")):
		v_aimingPC = false
		v_wallAim = null
		if _ok(v_game):
			_write(v_game.get("siege"), "placing", false)
	v_pendingSave = true

func part_campaign_2695():
	v_pendingSave = true

func part_campaign_2724():
	return true

func part_campaign_2738():
	v_pendingSave = true

func part_campaign_2764():
	pass

func part_campaign_3014(p_k,element=null,weather=null):
	return v_audio(p_k,1,element,weather)

func part_campaign_3034(p_k):
	return v_audio(p_k)

func part_campaign_3051():
	pass

func part_campaign_3061(p_k):
	return v_audio(_plus(_plus(_plus("@h", v_game.get("siege").get("role")), "."), p_k))

func part_campaign_3107(p_e, p_k):
	v_audio(_plus("beast", p_e.get("skin")))
	if (_value(p_e.get("skin")) < _value(14)):
		v_audio(_plus(_plus(_plus("@e", p_e.get("skin")), "."), ("attack" if _ok((_same(p_k, "charge"))) else p_k)))

func v_popNumber(p_x: Variant = null, p_y: Variant = null, p_n: Variant = null, p_color: Variant = null):
	_push(v_floaters, [[p_x, p_y, p_n, p_color, v_game.get("time")]])

func v_liveHandAim():
	return (v_mousePosition if _ok(v_aimingPC) else null)

func part_campaign_4611(p_item):
	return _combine([p_item, {"slot": "weapon"}])

func part_campaign_7866(p_item, p_relicCell):
	return _combine([p_item, {"relicCell": p_relicCell}])

func part_equipmentCarriers_8182(p_i):
	return ((_same(_mod(_plus(p_i, 1), 5), 3)) if _test((_value(p_i) < _value(40))) else _last)

func part_equipmentCarriers_8165(p__, p_i):
	return p_i

func part_equipmentCarriers_8315(p_wave, p_index, from_bonus):
	var v_number = _plus(p_index, 1)
	if (_same(v_number, 1)):
		return (-1)
	if (not _same(p_wave.get("kind"), "normal")):
		return (_value(p_wave.get("count")) - 1)
	if ((_same(_mod(v_number, 5), 3)) and ((_value(p_index) >= _value(40)) or _ok(_has(from_bonus, p_index)))):
		return p_wave.get("rareAt")
	if (not _ok(_has(from_bonus, p_index))):
		return (-1)
	return floori((v_runRandom() * _value(p_wave.get("count"))))

func v_equipmentCarriers():
	var v_optional = _filter(_map(v_waves, part_equipmentCarriers_8165), part_equipmentCarriers_8182)
	v_shuffle(v_optional)
	var v_bonus = Ledger.new(false, _slice(v_optional, 0, floori((v_runRandom() * 4))))
	return _map(v_waves, part_equipmentCarriers_8315.bind(v_bonus))

func part_rollEquipment_9318(p_item, from_slot, from_rarity):
	return ((_same(p_item.get("rarity"), from_rarity)) if _test((_same(p_item.get("slot"), from_slot))) else _last)

func v_rollEquipment(p_enemy: Variant = null, p_defeats: Variant = null):
	var v_starterSlot = _read({1: "weapon", 3: "armor", 6: "charm"}, p_defeats)
	var v_elite = (_last if _test((_last if _test(p_enemy.get("rare")) else p_enemy.get("captain"))) else p_enemy.get("boss"))
	if ((not _ok(v_starterSlot)) and (not _ok(p_enemy.get("carriesEquipment")))):
		return null
	var v_legendaryChance = (0.001 if _ok(p_enemy.get("boss")) else (0.0001 if _ok(p_enemy.get("captain")) else (0.0005 if _ok(p_enemy.get("rare")) else 0)))
	if (((not _ok(v_starterSlot)) or (_same(v_starterSlot, "weapon"))) and (_value(v_runRandom()) < _value(v_legendaryChance))):
		return v_legendaryWeapon
	var v_slot = (_last if _test(v_starterSlot) else _read(_keys(v_slotLabels), floori((v_runRandom() * 3))))
	var v_rank = v_runRandom()
	var v_rarity = ("史詩" if _ok((_value(v_rank) < _value((0.22 if _ok(v_elite) else 0.04)))) else ("稀有" if _ok((_value(v_rank) < _value((0.68 if _ok(v_elite) else 0.2)))) else ("精良" if _ok((_value(v_rank) < _value(0.86))) else "普通")))
	var v_pool = _filter(v_gearCatalog, part_rollEquipment_9318.bind(v_slot, v_rarity))
	return v_equipmentChoice(v_pool, v_slot)

func part_campaign_9465(p_s):
	return (v_baseDeployCharges * _value(p_s.get("summonFactor")))

func v_freshSiege(p_role: Variant = null):
	return {"role": p_role, "summonFactor": 1, "deployCharges": v_baseDeployCharges, "focusEnemy": null, "focusUntil": 0, "units": [], "unitsPlaced": 0, "clones": [], "fadingClones": [], "tier": 0, "cloneReady": 0, "skillStartedAt": 0, "skillCooldownScale": 1, "placing": false, "cursor": null, "landings": [], "chains": [], "shots": [], "falls": [], "spellShows": [], "fields": [], "nextAuto": 3, "attackSpeed": 1, "ice": false, "towers": [], "fence": 0, "chippedFence": Ledger.new(false, []), "wallArmor": 0, "weapon": null, "nextWeapon": 0, "gearCarriers": v_equipmentCarriers(), "gearQueue": [], "armor": null, "charm": null, "lootName": "", "lootUntil": 0}

func v_nearest(p_origin: Variant = null, p_candidates: Variant = null, p_maxDistance: Variant = null):
	if p_maxDistance == null: p_maxDistance = INF
	var v_target = null
	for u_10162 in _items(p_candidates):
		var v_item = u_10162
		var v_gap = _dist(p_origin, v_item)
		if ((_value(v_item.get("hp")) > _value(0)) and (_value(v_gap) <= _value(p_maxDistance))):
			v_target = v_item
			p_maxDistance = v_gap
	return v_target

func part_autoCast_10570(p_e, from_spell):
	return v_aiming(from_spell, p_e).get("legal")

func v_autoCast():
	var v_spell = _read(v_spells, v_handType(v_chosenCards.call()))
	if (not _ok(v_spell)):
		return v_reject("請先砌好合法牌型")
	if (_value(v_game.get("player").get("mana")) < _value(v_spell.get("cost"))):
		return v_reject("MP 不足")
	var v_enemy = v_nearest(v_game.get("player"), _filter(v_game.get("enemies"), part_autoCast_10570.bind(v_spell)))
	if _ok(v_enemy):
		v_castAt({"x": v_enemy.get("x"), "y": v_enemy.get("y")})
	else:
		v_reject("射程內未有敵人")

func v_startFixedCooldown(p_seconds: Variant = null):
	var v_s = v_game.get("siege")
	v_s["skillStartedAt"] = v_game.get("time")
	v_s["cloneReady"] = _plus(v_game.get("time"), (p_seconds * _value(v_s.get("skillCooldownScale"))))

func v_deployCooldown():
	return (2.6 if _ok((_last if _test(v_trained("fresh-charge")) else v_trained("quick-rack"))) else 3)

func v_refillDeployCharges(p_s: Variant = null):
	if (_value(p_s.get("role")) < _value(2)):
		return null
	while ((_value(p_s.get("deployCharges")) < _value(v_chargeCapacity.call(p_s))) and (_value(v_game.get("time")) >= _value(p_s.get("cloneReady")))):
		_bump(p_s, "deployCharges", 1, false)
		p_s["skillStartedAt"] = p_s.get("cloneReady")
		p_s["cloneReady"] = (_plus(p_s.get("skillStartedAt"), (v_deployCooldown() * _value(p_s.get("skillCooldownScale")))) if _ok((_value(p_s.get("deployCharges")) < _value(v_chargeCapacity.call(p_s)))) else 0)

func v_towerEdgePoint(p_x: Variant = null):
	return {"x": clamp(p_x, _plus(v_LEFT, 24), (v_RIGHT - 24)), "y": _plus(v_WALL_TOP, 4)}

func v_towerHintActive(p_s: Variant = null):
	return ((not _ok(v_game.get("transition"))) if _test(((_value(p_s.get("deployCharges")) > _value(0)) if _test(((not _ok(p_s.get("placing"))) if _test((_same(p_s.get("role"), 3))) else _last)) else _last)) else _last)

func v_onTowerEdge(p_point: Variant = null):
	var v_edge = v_towerEdgePoint(p_point.get("x"))
	return ((_value(abs((_value(p_point.get("y")) - _value(v_edge.get("y"))))) <= _value(14)) if _test((_same(p_point.get("x"), v_edge.get("x")))) else _last)

func v_cloneRoom(p_point: Variant = null, p_other: Variant = null):
	return Vector2((_value((_value(p_point.get("x")) - _value(p_other.get("x")))) / float(52)), (_value((_value(p_point.get("y")) - _value(p_other.get("y")))) / float(72))).length()

func part_cloneSite_12154(p_x, p_y, from_player, from_occupied, from_ideal, from_wall, from_best, from_score, from_spare, from_space):
	var v_point = {"x": p_x, "y": p_y}
	if ((((_value(p_x) < _value(from_wall.get("left"))) or (_value(p_x) > _value(from_wall.get("right")))) or (_value(p_y) < _value(from_wall.get("top")))) or (_value(p_y) > _value(from_wall.get("bottom")))):
		return null
	var v_clearance = v_cloneRoom(v_point, from_player)
	for u_12322 in _items(from_occupied):
		var v_c = u_12322
		v_clearance = min(v_clearance, v_cloneRoom(v_point, v_c))
	if (_value(v_clearance) < _value(1)):
		if (_value(v_clearance) > _value(from_space[0])):
			from_space[0] = v_clearance
			from_spare[0] = v_point
		return null
	var v_cost = _plus((_value((p_x - _value(from_ideal.get("x")))) ** 2), (_value((p_y - _value(from_ideal.get("y")))) ** 2))
	if (_value(v_cost) < _value(from_score[0])):
		from_best[0] = v_point
		from_score[0] = v_cost

func v_cloneSite(p_player: Variant = null, p_side: Variant = null, p_rank: Variant = null, p_occupied: Variant = null):
	var v_angle = (_value((_value(p_player.get("facing")) * PI)) / float(4))
	var v_spread = _plus(56, (p_rank * 54))
	var v_back = _plus(42, (p_rank * 5))
	var v_ideal = {"x": (_value(_plus(p_player.get("x"), ((p_side * cos(v_angle)) * v_spread))) - (sin(v_angle) * v_back)), "y": _plus(_plus(p_player.get("y"), ((p_side * sin(v_angle)) * v_spread)), (cos(v_angle) * v_back))}
	var v_wall = v_walkableWall
	var v_best = [null]
	var v_score = [INF]
	var v_spare = [null]
	var v_space = [(-1)]
	var v_consider = part_cloneSite_12154.bind(p_player, p_occupied, v_ideal, v_wall, v_best, v_score, v_spare, v_space)
	_invoke(v_consider, [v_ideal.get("x"), v_ideal.get("y")])
	if _ok(v_best[0]):
		return v_best[0]
	var v_y = v_wall.get("top")
	while (_value(v_y) <= _value(_plus(v_wall.get("bottom"), 11))):
		var v_x = v_wall.get("left")
		while (_value(v_x) <= _value(_plus(v_wall.get("right"), 11))):
			_invoke(v_consider, [min(v_x, v_wall.get("right")), min(v_y, v_wall.get("bottom"))])
			v_x = _plus(v_x, 12)
		v_y = _plus(v_y, 12)
	return (_last if _test(v_best[0]) else v_spare[0])

func v_retireClone(p_c: Variant = null):
	_invoke(v_soundscape.get("play"), ["tail", 1])
	_push(v_game.get("siege").get("fadingClones"), [{"x": p_c.get("x"), "y": p_c.get("y"), "facing": p_c.get("facing"), "walkPhase": p_c.get("walkPhase"), "moving": false, "invulnerable": 0, "castAt": (-10), "fadeAt": v_game.get("time")}])

func v_summonClone(p_end: Variant = null):
	var v_s = v_game.get("siege")
	return _combine([v_game.get("player"), {"end": p_end, "patrolPoint": null, "rethinkAt": 0, "level": v_game.get("level"), "power": v_game.get("power"), "hitMultiplier": v_multiplier.call(), "speed": (_value(v_game.get("player").get("speed")) * (1.15 if _ok(v_trained("swift-echo")) else 1)), "invulnerable": max(v_game.get("player").get("invulnerable"), (1.2 if _ok(v_trained("birth-ward")) else 0)), "attackSpeed": _plus(v_s.get("attackSpeed"), (0.18 if _ok(v_trained("keen-echo")) else 0)), "nextAuto": (v_game.get("time") if _ok(v_trained("quick-echo")) else v_s.get("nextAuto")), "nextWeapon": v_s.get("nextWeapon"), "rangeBonus": v_game.get("rangeBonus"), "areaBonus": v_game.get("areaBonus"), "ward": v_game.get("ward"), "pickupHeal": v_game.get("pickupHeal"), "waveHeal": v_game.get("waveHeal"), "manaRegen": v_game.get("manaRegen"), "manaTimer": v_game.get("manaTimer"), "fatigue": _slice(v_game.get("fatigue")), "ice": v_s.get("ice"), "spellCombo": v_game.get("spellCombo"), "castSpeed": v_game.get("castSpeed"), "hitDelay": v_game.get("hitDelay"), "skillTier": v_s.get("tier"), "skillCooldownScale": v_s.get("skillCooldownScale"), "extraSkill": v_structuredClone(v_game.get("extraSkill")), "talents": _slice(v_game.get("talents")), "deviceLevels": v_game.get("devices").get("levels"), "evolutions": Ledger.new(false, v_game.get("devices").get("evolved")), "weapon": v_structuredClone(v_s.get("weapon")), "armor": v_structuredClone(v_s.get("armor")), "charm": v_structuredClone(v_s.get("charm")), "augments": v_structuredClone(v_game.get("augments"))}])

func v_clonesPerCast(p_s: Variant = null):
	return (_value(_plus(1, p_s.get("tier"))) * _value(p_s.get("summonFactor")))

func v_cloneDuration(p_s: Variant = null):
	return _plus((3 * _value(_plus(5, p_s.get("tier")))), (2 if _ok(_includes(v_game.get("talents"), "afterimage")) else 0))

func v_addClones(p_count: Variant = null):
	var v_s = v_game.get("siege")
	var v_end = _plus(v_game.get("time"), v_cloneDuration(v_s))
	var v_i = 0
	while (_value(v_i) < _value(p_count)):
		var v_side = (1 if _ok(_mod(v_i, 2)) else (-1))
		var v_site = v_cloneSite(v_game.get("player"), v_side, floori((v_i / float(2))), v_s.get("clones"))
		_push(v_s.get("clones"), [_combine([v_summonClone(v_end), v_site, {"bornAt": v_game.get("time"), "idlePhase": _plus(0.75, (_value(_length(v_s.get("clones"))) * 1.618))}])])
		Weave.clone(self,v_s.clones.back(),v_side,v_i)
		v_i += 1
	v_addSparks(v_game.get("player").get("x"), v_game.get("player").get("y"), "#a5f7ff", 18, "star")

# Shared primary skill dispatch for all four roles.
func v_beginClone():
	if ((((not _same(v_mode, "playing")) or _ok(v_orientationBlocked)) or _ok(v_thumbAim)) or _ok(v_game.get("transition"))):
		return null
	var v_s = v_game.get("siege")
	if (_same(v_s.get("role"), 1)):
		return null
	v_refillDeployCharges(v_s)
	if _ok(((_same(v_s.get("deployCharges"), 0)) if _ok((_value(v_s.get("role")) >= _value(2))) else (_value(v_s.get("cloneReady")) > _value(v_game.get("time"))))):
		return v_reject(_plus(_read(v_kitNames, v_s.get("role")), "尚未就緒"))
	if (_same(v_s.get("role"), 0)):
		if _ok(v_castStillCooling()):
			return null
		v_startCastRecovery()
		_invoke(v_soundscape.get("play"), ["field", 0])
		_invoke(v_soundscape.get("hero"), ["skill", 3])
		if v_s.summonFactor>1:Weave.record(v_game,"倍化術式")
		v_addClones(v_clonesPerCast(v_s))
		if _ok(v_trained("mirror-mana")):
			_write(v_game.get("player"), "mana", min(v_game.get("player").get("maxMana"), _plus(v_game.get("player").get("mana"), 1)))
		_write(v_game.get("player"), "castAt", v_game.get("time"))
		_write(v_game.get("player"), "poseKind", "fixed")
		v_startFixedCooldown(_plus(v_cloneDuration(v_s), max(3, (6 - _value(v_s.get("tier"))))))
		return null
	v_s["placing"] = true
	v_s["holdAt"] = v_now
	v_s["cursor"] = (v_towerEdgePoint(v_game.get("player").get("x")) if _ok((_same(v_s.get("role"), 3))) else {"x": v_game.get("player").get("x"), "y": (_value(v_game.get("player").get("y")) - 90)})
	if (_same(v_s.get("role"), 3)):
		v_summon(v_s.get("cursor"))
		v_s["placing"] = false
	else:
		v_s["cursor"] = v_mineCursor()

func part_skillSites_16133(p_dx, from_offset, from_point, from_center):
	var v_x = _plus(_plus(from_center, from_offset), p_dx)
	var v_p = v_game.get("player")
	var v_y = max(from_point.get("y"), (_value(v_p.get("y")) - _value(sqrt(max(0, ((400 ** 2) - _value((_value((v_x - _value(v_p.get("x")))) ** 2))))))))
	return {"x": v_x, "y": v_y}

func part_skillSites_16089(p_offset, from_point, from_spread, from_center):
	return _map(([(-from_spread), 0, from_spread] if _ok(from_spread) else [0]), part_skillSites_16133.bind(p_offset, from_point, from_center))

func part_skillSites_16945(p_a, p_b):
	return (_value(_read(p_a, 0)) - _value(_read(p_b, 0)))

func part_skillSites_16992(p_right, from_aim, from_left, from_best):
	if (_value(from_left[0]) > _value(p_right)):
		return null
	var v_x = clamp(from_aim, from_left[0], p_right)
	if ((_same(from_best[0], null)) or (_value(abs((v_x - from_aim))) < _value(abs((from_best[0] - from_aim))))):
		from_best[0] = v_x

func v_skillSites(p_s: Variant = null, p_point: Variant = null):
	if (_same(p_s.get("role"), 2)):
		var v_half = ((v_twinSpacing / float(2)) if _ok((_same(p_s.get("summonFactor"), 2))) else 0)
		var v_spread = (68 if _ok(p_s.get("trident")) else 0)
		var v_edge = _plus(v_half, v_spread)
		var v_center = clamp(p_point.get("x"), _plus(_plus(v_LEFT, 16), v_edge), ((v_RIGHT - 16) - v_edge))
		return _flatMap(([(-v_half), v_half] if _ok(v_half) else [0]), part_skillSites_16089.bind(p_point, v_spread, v_center))
	if (_same(p_s.get("summonFactor"), 1)):
		return [p_point]
	var v_half_loc4 = (v_twinSpacing / float(2))
	var v_margin = (24 if _ok((_same(p_s.get("role"), 3))) else 16)
	var v_lo = _plus(_plus(v_LEFT, v_margin), v_half_loc4)
	var v_hi = ((v_RIGHT - v_margin) - v_half_loc4)
	var v_aim = clamp(p_point.get("x"), v_lo, v_hi)
	var v_clearance = (44 if _ok((_same(p_s.get("role"), 3))) else 36)
	var v_kept = _slice(p_s.get("units"), max(0, (_value(_plus(_length(p_s.get("units")), 2)) - v_reserveLimit(p_s))))
	var v_blocked = []
	for u_16695 in _items(v_kept):
		var v_u = u_16695
		var v_dy = abs((_value(p_point.get("y")) - _value(v_u.get("y"))))
		if (_value(v_dy) >= _value(v_clearance)):
			continue
		var v_width = sqrt(((v_clearance * v_clearance) - (v_dy * v_dy)))
		for u_16844 in _items([(-v_half_loc4), v_half_loc4]):
			var v_shift = u_16844
			_push(v_blocked, [[(_value(_plus(v_u.get("x"), v_shift)) - v_width), _plus(_plus(v_u.get("x"), v_shift), v_width)]])
	_sort(v_blocked, part_skillSites_16945)
	var v_left = [v_lo]
	var v_best = [null]
	var v_consider = part_skillSites_16992.bind(v_aim, v_left, v_best)
	for u_17152 in _items(v_blocked):
		var u_17162 = u_17152
		var v_from = _read(u_17162,0)
		var v_to = _read(u_17162,1)
		if (_value(v_from) > _value(v_hi)):
			break
		if (_value(v_to) <= _value(v_left[0])):
			continue
		_invoke(v_consider, [v_from])
		v_left[0] = max(v_left[0], v_to)
		if (_value(v_left[0]) > _value(v_hi)):
			break
	_invoke(v_consider, [v_hi])
	return ([] if _ok((_same(v_best[0], null))) else [{"x": (v_best[0] - v_half_loc4), "y": p_point.get("y")}, {"x": _plus(v_best[0], v_half_loc4), "y": p_point.get("y")}])

func part_towerBlocked_17550(p_u, from_p):
	return (_value(_dist(from_p, p_u)) < _value(40))

func part_towerBlocked_17537(p_p, from_kept):
	return _some(from_kept, part_towerBlocked_17550.bind(p_p))

func v_towerBlocked(p_s: Variant = null, p_sites: Variant = null):
	var v_kept = _slice(p_s.get("units"), max(0, (_value(_plus(_length(p_s.get("units")), _length(p_sites))) - v_reserveLimit(p_s))))
	return _some(p_sites, part_towerBlocked_17537.bind(v_kept))

func v_summon(p_point: Variant = null):
	var v_s = v_game.get("siege")
	if _ok(v_game.get("transition")):
		return null
	if ((not _ok(v_s.get("placing"))) or (not _same(v_mode, "playing"))):
		return null
	if ((((_value(p_point.get("x")) < _value(v_LEFT)) or (_value(p_point.get("x")) > _value(v_RIGHT))) or (_value(p_point.get("y")) < _value(24))) or (_value(p_point.get("y")) > _value(v_WALL_BOTTOM))):
		return v_reject("請指定戰場位置")
	if (_same(v_s.get("role"), 3)):
		if (not _ok(v_onTowerEdge(p_point))):
			return v_reject("元素箭塔只可架設於城牆前緣")
		p_point = v_towerEdgePoint(p_point.get("x"))
	var v_sites = v_skillSites(v_s, p_point)
	if ((_same(v_s.get("role"), 3)) and _ok(v_towerBlocked(v_s, v_sites))):
		return v_reject("前方已有戰塔，請橫移")
	if (not _ok(_length(v_sites))):
		return v_reject("這段位置放不下兩個召喚物")
	if _ok(v_castStillCooling()):
		return null
	if (_value(v_s.get("role")) >= _value(2)):
		v_refillDeployCharges(v_s)
		if (_same(v_s.get("deployCharges"), 0)):
			return null
		if (_same(v_s.get("deployCharges"), v_chargeCapacity.call(v_s))):
			v_startFixedCooldown(v_deployCooldown())
		_bump(v_s, "deployCharges", -1, false)
	else:
		v_startFixedCooldown(3)
	v_startCastRecovery()
	_write(v_game.get("player"), "castAt", v_game.get("time"))
	_write(v_game.get("player"), "poseKind", "fixed")
	v_faceDirection(v_game.get("player"), 0, (-1))
	_invoke(v_soundscape.get("hero"), ["skill", 3])
	if v_s.role==2 and v_s.get("trident"):Weave.record(v_game,"陷阱升級")
	if v_s.summonFactor>1:Weave.record(v_game,"倍化術式")
	for u_18499 in _items(v_sites):
		var v_site = u_18499
		_invoke(v_soundscape.get("play"), ["field", v_s.get("role")])
		if (_same(v_s.get("role"), 3)):
			_invoke(v_soundscape.get("play"), ["land"])
		v_deployReserve(v_site)
		v_addSparks(v_site.get("x"), v_site.get("y"), "#a5f7ff", 12, "star")
	v_s["placing"] = false

func part_fieldType_19126(p_c):
	return (_value(p_c.get("element")) >= _value(2))

func part_fieldType_19181(p_c):
	return (_same(p_c.get("element"), 2))

func v_fieldType(p_type: Variant = null, p_cards: Variant = null):
	var v_element = _read(_read(p_cards, 0), "element")
	if p_type in ["flush","royal"]:
		return _read(["fire", "frost", "quake", "gale"], v_element)
	if ((_same(p_type, "straight")) and _ok(_every(p_cards, part_fieldType_19126))):
		var v_earth = _length(_filter(p_cards, part_fieldType_19181))
		if (_ok(v_game.get("siege").get("sand")) and ((_same(v_earth, 2)) or (_same(v_earth, 3)))):
			return "sand"
	return null

func v_applyEnemyDamage(p_enemy: Variant = null, p_amount: Variant = null, p_source: Variant = null):
	if p_enemy.get("breachUntil",0)>v_game.time:p_amount*=1.32
	elif p_enemy.get("signal") and p_enemy.get("mantle"):p_amount*=.75
	if (_value(p_enemy.get("crackUntil")) > _value(v_game.get("time"))):
		p_amount *= p_enemy.get("fracture")
	if (_value(p_enemy.get("shield")) > _value(0)):
		var v_blocked = min(p_amount, p_enemy.get("shield"))
		_change(p_enemy, "shield", "-=", v_blocked)
		p_amount -= v_blocked
		_invoke(v_soundscape.get("play"), ["block"])
	_invoke(v_soundscape.get("play"), [("impact" if _ok(p_amount) else "armor"), p_enemy.get("element")])
	var v_dealt = min(p_enemy.get("hp"), p_amount)
	# A contact may be visual only. Drive the actual body reaction here,
	# after absorption, and never add a gameplay stun or change coordinates.
	if v_dealt>0 and not p_enemy.get("part"):
		var contact=p_enemy.get("contact")
		var fresh=contact and v_game.time-contact.get("pulse",-2.)<.06
		var mask=p_enemy.get("lastInk",0)
		if not mask and fresh:mask=contact.mask
		var bearing=contact.get("dir") if fresh else null
		if bearing==null:bearing=atan2(p_enemy.y-v_game.player.y,p_enemy.x-v_game.player.x)
		var force=clampf(v_dealt/maxf(1.,p_enemy.maxHp)*2.+.13,.18,1.)
		if v_game.time-p_enemy.get("joltAt",-1.)>.095 or force>p_enemy.get("jolt",0.) or v_dealt>=p_enemy.hp:
			p_enemy.joltAt=v_game.time
			p_enemy.jolt=force
			p_enemy.joltAngle=bearing
			p_enemy.joltMask=mask
	_record(v_game.get("damageTotals"), p_source, _plus((_last if _test(_lookup(v_game.get("damageTotals"), p_source)) else 0), v_dealt))
	var v_phase = (_value(p_enemy.get("hp")) >= _value((_value(p_enemy.get("maxHp")) * 0.5)))
	_change(p_enemy, "hp", "-=", p_amount)
	Weave.impact(self,p_enemy,v_dealt,p_source)
	if ((_value(p_enemy.get("hp")) > _value(0)) and (_value(p_amount) > _value(0))):
		_invoke(v_soundscape.get("creature"), [p_enemy, "hurt"])
	if (((_ok(p_enemy.get("boss")) and _ok(v_phase)) and (_value(p_enemy.get("hp")) > _value(0))) and (_value(p_enemy.get("hp")) < _value((_value(p_enemy.get("maxHp")) * 0.5)))):
		p_enemy["phaseShift"] = v_game.get("time")
		_invoke(v_soundscape.get("creature"), [p_enemy, "phase"])
		_invoke(v_soundscape.get("play"), ["phase"])

func v_strike(p_enemy: Variant = null, p_amount: Variant = null, p_color: Variant = null, p_hit: Variant = null, p_source: Variant = null, p_mapOnly: Variant = null):
	if p_hit == null: p_hit = 1
	if p_source == null: p_source = "普通攻擊"
	if p_mapOnly == null: p_mapOnly = false
	if (_value(p_enemy.get("hp")) <= _value(0)):
		return null
	v_applyEnemyDamage(p_enemy, p_amount, p_source)
	p_enemy["flash"] = 0.12
	if _ok(p_enemy.get("part")):
		if (_value(p_enemy.get("hp")) <= _value(0)):
			v_defeat(p_enemy)
		return null
	_change(v_game, "hit", "+=", p_hit)
	v_game["missTimer"] = 0
	v_addSparks(p_enemy.get("x"), p_enemy.get("y"), p_color, 4, "ember", p_mapOnly)
	if (_value(p_enemy.get("hp")) <= _value(0)):
		v_defeat(p_enemy)

func v_maskAffinity(p_mask: Variant = null, p_targetElement: Variant = null, p_weights: Variant = null):
	if _ok(p_weights):
		return (v_spellAffinity(p_weights, p_targetElement) - 1)
	var v_sum = 0
	var v_count = 0
	var v_i = 0
	while (_value(v_i) < _value(_length(v_elements))):
		if _ok((_bits(p_mask) & _bits((_bits(1) << _bits(v_i))))):
			v_sum = _plus(v_sum, v_affinityFor(v_i, p_targetElement))
			v_count += 1
		v_i += 1
	return (v_sum / float((_last if _test(v_count) else 1)))

func v_bolt(p_origin: Variant = null, p_enemy: Variant = null, p_damage: Variant = null, p_art: Variant = null, p_element: Variant = null, p_source: Variant = null, p_mask: Variant = null, p_weights: Variant = null, p_beam: Variant = null):
	if p_element == null: p_element = null
	if p_source == null: p_source = "普通攻擊"
	if p_mask == null: p_mask = 0
	if p_weights == null: p_weights = null
	if p_beam == null: p_beam = null
	var v_shot = {"mask": (_last if _test(p_mask) else (0 if _ok((_same(p_element, null))) else (_bits(1) << _bits(p_element)))), "from": {"x": p_origin.get("x"), "y": p_origin.get("y")}, "to": {"x": p_enemy.get("x"), "y": p_enemy.get("y")}, "start": v_game.get("time"), "art": p_art}
	_invoke(v_soundscape.get("play"), ["bolt", (_last if _defined(p_element) else 0)])
	if _ok(p_beam):
		_push(p_beam.get("links"), [{"target": p_enemy, "at": v_game.get("time")}])
		_push(_ensure(v_game, "beamTraces", []), [{"a": v_shot.get("from"), "b": v_shot.get("to"), "mask": p_beam.get("mask"), "at": v_game.get("time"), "jump": (_value(_length(p_beam.get("links"))) > _value(1))}])
	else:
		_push(v_game.get("siege").get("shots"), [v_shot])
	if (_ok(p_mask) or (not _same(p_element, null))):
		v_markImpact(p_enemy, (_last if _test(p_mask) else (_bits(1) << _bits(p_element))))
		if (_same(p_enemy.get("contact").get("dir"), null)):
			_write(p_enemy.get("contact"), "dir", atan2((_value(p_enemy.get("y")) - _value(p_origin.get("y"))), (_value(p_enemy.get("x")) - _value(p_origin.get("x")))))
			_write(p_enemy.get("contact"), "travel", (0.09 if _ok(p_beam) else 0.22))
	var v_factor = (_plus(1, v_maskAffinity(p_mask, p_enemy, p_weights)) if _ok(p_mask) else (1 if _ok((_same(p_element, null))) else _plus(1, v_affinityFor(p_element, p_enemy))))
	p_enemy.lastInk=int(v_shot.mask)
	v_strike(p_enemy, (p_damage * v_factor), (_last if _test(_read(_read(v_elements, p_element), "light")) else "#c9deef"), 0.35, p_source)
	return v_shot

func v_towerRange():
	return (_value(_plus(442, (16 * _value(v_game.get("siege").get("tier"))))) * _value((1.12 if _ok(_includes(v_game.get("talents"), "far-sight")) else 1)))

func v_refractionRange():
	return _plus(156, (20 if _ok(v_trained("bridge")) else 0))

func v_towerSpecs(p_s: Variant = null):
	return {"hp": _plus(_plus(16, p_s.get("tier")), (4 if _ok(v_trained("rivets")) else 0)), "armor": p_s.get("tier"), "radius": _read([0, 38, 46, 54], p_s.get("tier")), "spread": _read([0, 15, 20, 25], p_s.get("tier")), "power": _plus(_plus(13, (4 * _value(p_s.get("tier")))), (2 if _ok(v_trained("bore")) else 0))}

func v_fitTower(p_tower: Variant = null, p_s: Variant = null):
	var v_spec = v_towerSpecs(p_s)
	_change(p_tower, "hp", "+=", (_value(v_spec.get("hp")) - _value(p_tower.get("maxHp"))))
	p_tower["maxHp"] = v_spec.get("hp")
	if ((_value(p_s.get("tier")) >= _value(1)) and (_same(p_tower.get("shieldPct"), null))):
		p_tower["shieldPct"] = _plus(60, floori((v_runRandom() * 21)))

func v_upgradeTowers(p_s: Variant = null):
	if (_same(p_s.get("role"), 3)):
		for u_22394 in _items(p_s.get("units")):
			var v_tower = u_22394
			v_fitTower(v_tower, p_s)

func part_towerBurst_22803(p_e, from_target, from_radius):
	return ((_value(_dist(from_target, p_e)) <= _value(_plus(from_radius, p_e.get("radius")))) if _test(((_value(p_e.get("hp")) > _value(0)) if _test((not _same(p_e, from_target))) else _last)) else _last)

func part_towerBurst_22882(p_a, p_b, from_target):
	return (_dist(from_target, p_a) - _dist(from_target, p_b))

func v_towerBurst(p_tower: Variant = null, p_target: Variant = null, p_element: Variant = null, p_mask: Variant = null, p_weights: Variant = null, p_power: Variant = null):
	var u_22512 = v_towerSpecs(v_game.get("siege"))
	var v_radius = _read(u_22512, "radius")
	var v_spread = _read(u_22512, "spread")
	if (not _ok(v_radius)):
		return null
	p_tower["burst"] = {"x": p_target.get("x"), "y": p_target.get("y"), "start": v_game.get("time"), "radius": v_radius, "ink": _read(v_spellMaterials, (_last if _test(p_mask) else (_bits(1) << _bits(p_element)))).get("ink")}
	var v_nearby = _filter(v_game.get("enemies"), part_towerBurst_22803.bind(p_target, v_radius))
	_sort(v_nearby, part_towerBurst_22882.bind(p_target))
	for u_22931 in _items(_slice(v_nearby, 0, 3)):
		var v_e = u_22931
		var v_factor = (_plus(1, v_maskAffinity(p_mask, v_e, p_weights)) if _ok(p_mask) else _plus(1, v_affinityFor(p_element, v_e)))
		v_markImpact(v_e, (_last if _test(p_mask) else (_bits(1) << _bits(p_element))))
		v_strike(v_e, (((p_power * v_spread) / float(100)) * v_factor), p_tower.get("burst").get("ink"), 0, _read(v_kitNames, 3))

func v_towerInterval(p_s: Variant = null):
	return (_value(_read([v_towerShotInterval, 1.35, 1.25, 1.15], p_s.get("tier"))) - (0.13 if _ok(v_trained("gears")) else 0))

func v_towerJumpTime():
	return (0.075 if _ok(v_trained("relay")) else 0.1)

func part_advanceTowerChains_23686(p_e, from_chain):
	return (not _ok(_has(from_chain.get("struck"), p_e)))

func part_advanceTowerChains_24582(p_chain):
	return (_value(p_chain.get("percent")) >= _value(50))

func v_advanceTowerChains(p_s: Variant = null):
	for u_23391 in _items(p_s.get("chains")):
		var v_chain = u_23391
		if (_ok(v_chain.get("tower")) and (((not _ok(_includes(p_s.get("units"), v_chain.get("tower")))) or (_value(v_chain.get("tower").get("hp")) <= _value(0))) or (_value(v_game.get("time")) >= _value(v_chain.get("tower").get("commandUntil"))))):
			v_chain["percent"] = 0
			continue
		while ((_value(v_chain.get("percent")) >= _value(50)) and (_value(v_chain.get("due")) <= _value(v_game.get("time")))):
			var v_next = v_nearest(v_chain.get("last"), _filter(v_game.get("enemies"), part_advanceTowerChains_23686.bind(v_chain)), v_refractionRange())
			if (not _ok(v_next)):
				v_chain["percent"] = 0
				break
			var v_strength = (_value(v_chain.get("percent")) / float(100))
			var v_damage = (_value((_value(_plus((_value(v_chain.get("power")) * v_strength), (4 if _ok((v_trained("endcap") if _test((_value(v_chain.get("percent")) <= _value(70))) else _last)) else 0))) * _value((1.12 if _ok((v_trained("overcoil") if _test(v_next.get("shooter")) else _last)) else 1)))) * _value((1.12 if _ok((v_trained("breaker") if _test((_last if _test(v_next.get("boss")) else v_next.get("captain"))) else _last)) else 1)))
			var v_shot = v_bolt(v_chain.get("last"), v_next, v_damage, v_chain.get("element"), v_chain.get("element"), "箭塔", v_chain.get("mask"), v_chain.get("weights"), v_chain.get("beam"))
			v_shot["flight"] = v_towerJumpTime()
			v_shot["scale"] = sqrt(v_strength)
			if _ok(v_chain.get("mask")):
				v_applyFusion(v_chain.get("mask"), v_next, (_last if _test(v_chain.get("focus")) else v_next), null, v_chain.get("weights"))
				_write(v_queueBattleSpell(v_chain.get("last"), v_next, "single", v_chain.get("element"), v_chain.get("mask"), true, (22 * _value(v_shot.get("scale")))), "target", v_next)
			_add(v_chain.get("struck"), v_next)
			v_chain["last"] = v_next
			_change(v_chain, "percent", "-=", 10)
			_change(v_chain, "due", "+=", v_towerJumpTime())
	p_s["chains"] = _filter(p_s.get("chains"), part_advanceTowerChains_24582)

func v_weaponImpact(p_weapon: Variant = null, p_origin: Variant = null, p_target: Variant = null, p_damage: Variant = null, p_element: Variant = null, p_maxRange: Variant = null, p_source: Variant = null, p_mask: Variant = null, p_weights: Variant = null):
	if p_mask == null: p_mask = 0
	if p_weights == null: p_weights = null
	if _ok(_read(p_weapon, "splash")):
		for u_24746 in _items(v_game.get("enemies")):
			var v_other = u_24746
			if (((_same(v_other, p_target)) or (_value(v_other.get("hp")) <= _value(0))) or (_value(_dist(p_target, v_other)) >= _value(p_weapon.get("splash")))):
				continue
			if (_ok(p_mask) or (not _same(p_element, null))):
				v_registerContact(v_other, (_last if _test(p_mask) else (_bits(1) << _bits(p_element))))
			v_strike(v_other, (p_damage * _plus(1, (v_maskAffinity(p_mask, v_other, p_weights) if _ok(p_mask) else v_affinityFor(p_element, v_other)))), (_last if _test(_read(_read(v_elements, p_element), "light")) else "#c9deef"), 1, p_source)
	if (not _ok(_read(p_weapon, "pierce"))):
		return null
	var v_length = _dist(p_origin, p_target)
	if (not _ok(v_length)):
		return null
	var v_dx = (_value((_value(p_target.get("x")) - _value(p_origin.get("x")))) / float(v_length))
	var v_dy = (_value((_value(p_target.get("y")) - _value(p_origin.get("y")))) / float(v_length))
	var v_next = null
	var v_nearestDepth = INF
	for u_25316 in _items(v_game.get("enemies")):
		var v_other_loc6 = u_25316
		if (((_same(v_other_loc6, p_target)) or (_value(v_other_loc6.get("hp")) <= _value(0))) or (_value(_dist(p_origin, v_other_loc6)) > _value(p_maxRange))):
			continue
		var v_x = (_value(v_other_loc6.get("x")) - _value(p_target.get("x")))
		var v_y = (_value(v_other_loc6.get("y")) - _value(p_target.get("y")))
		var v_depth = _plus((v_x * v_dx), (v_y * v_dy))
		if (((_value(v_depth) <= _value(0)) or (_value(v_depth) >= _value(v_nearestDepth))) or (_value(abs(((v_x * v_dy) - (v_y * v_dx)))) > _value(_plus(v_other_loc6.get("radius"), 4)))):
			continue
		v_next = v_other_loc6
		v_nearestDepth = v_depth
	if _ok(v_next):
		v_bolt(p_target, v_next, p_damage, p_element, p_element, p_source, p_mask, p_weights)
		if (not _same(p_element, null)):
			var v_burst = v_queueBattleSpell(p_origin, v_next, "single", p_element, p_mask, true)
			v_burst["geometry"] = {"spell": v_spells.get("single"), "origin": {"x": p_origin.get("x"), "y": p_origin.get("y")}, "reach": _dist(p_origin, v_next), "size": 12, "angle": atan2(v_dy, v_dx)}

func part_weaponFire_26714(p_e, from_origin, from_enemy):
	return ((_value(_dist(from_origin, p_e)) <= _value(v_autoRange)) if _test((not _same(p_e, from_enemy))) else _last)

func v_weaponFire(p_weapon: Variant = null, p_origin: Variant = null, p_enemy: Variant = null, p_power: Variant = null, p_source: Variant = null):
	if p_power == null: p_power = (_value(v_game.get("power")) * v_multiplier.call())
	if p_source == null: p_source = p_weapon.get("name")
	if _ok(p_weapon.get("passive")):
		v_weaponTrick(p_weapon, p_origin, p_enemy, p_power, p_source)
	v_bolt(p_origin, p_enemy, (_value((_last if _defined(p_weapon.get("damage")) else (10 if _ok((_same(p_weapon.get("element"), null))) else 6))) * p_power), (_last if _defined(p_weapon.get("element")) else 2), p_weapon.get("element"), p_source)
	if (_same(p_weapon.get("element"), 1)):
		p_enemy["rootUntil"] = max((_last if _test(p_enemy.get("rootUntil")) else 0), _plus(v_game.get("time"), (v_controlScale(p_enemy) * _value((_last if _defined(p_weapon.get("root")) else 0.6)))))
	if _ok(p_weapon.get("push")):
		p_enemy["y"] = max(24, (_value(p_enemy.get("y")) - _value((_value(p_weapon.get("push")) * v_controlScale(p_enemy)))))
	if _ok(p_weapon.get("burst")):
		var v_i = 0
		while (_value(v_i) < _value(2)):
			var v_next = v_nearest(p_origin, v_game.get("enemies"), v_autoRange)
			if _ok(v_next):
				v_bolt(p_origin, v_next, (4 * p_power), 7, null, p_source)
			v_i += 1
	else:
		if (_same(p_weapon.get("element"), 3)):
			var v_other = v_nearest(p_enemy, _filter(v_game.get("enemies"), part_weaponFire_26714.bind(p_origin, p_enemy)), 240)
			if _ok(v_other):
				v_bolt(p_origin, v_other, (5 * p_power), 3, 3, p_source)
	v_weaponImpact(p_weapon, p_origin, p_enemy, ((_value((_value(p_weapon.get("damage")) * 0.65)) * p_power) if _ok(p_weapon.get("pierce")) else (3 * p_power)), p_weapon.get("element"), v_autoRange, p_source)

func part_dispelBarrage_27263(p_b, from_t):
	return {"x": p_b.get("x"), "y": p_b.get("y"), "start": from_t}

func part_dispelBarrage_27656(p_f):
	return (not _ok(p_f.get("hostileShot")))

func part_dispelBarrage_27730(p_f):
	return p_f.get("melee")

func part_dispelBarrage_27788(p_f):
	if (not _ok(p_f.get("hostileShot"))):
		return true
	if (_same(p_f.get("target").get("contact"), p_f)):
		p_f.get("target").erase("contact")
	return false

func part_dispelBarrage_28553(p_e):
	return (_last if _test((_value(p_e.get("hp")) > _value(0))) else (not _ok(p_e.get("part"))))

func v_dispelBarrage():
	Director.dispel(self)
	var v_t = v_game.get("time")
	var v_shards = _map(_slice(v_game.get("bullets"), 0, 48), part_dispelBarrage_27263.bind(v_t))
	_write(v_game.get("bullets"), "length", _write(v_game.get("mortars"), "length", _write(v_game.get("volley"), "length", 0)))
	if _ok(v_game.get("rays")):
		_write(v_game.get("rays"), "length", 0)
	var v_s = v_game.get("siege")
	v_s["spellShows"] = _filter(v_s.get("spellShows"), part_dispelBarrage_27656)
	if _ok(v_game.get("shotEnds")):
		v_game["shotEnds"] = _filter(v_game.get("shotEnds"), part_dispelBarrage_27730)
	if _ok(v_s.get("contacts")):
		v_s["contacts"] = _filter(v_s.get("contacts"), part_dispelBarrage_27788)
	for u_27907 in _items(v_game.get("enemies")):
		var v_e = u_27907
		if (_value(v_e.get("hp")) <= _value(0)):
			continue
		if _ok(v_e.get("part")):
			if _ok(_includes(["ball", "coal", "pod", "hive", "root"], v_e.get("part"))):
				v_e["hp"] = 0
				if (_value(_length(v_shards)) < _value(48)):
					_push(v_shards, [{"x": v_e.get("x"), "y": v_e.get("y"), "start": v_t}])
			continue
		if (_ok(v_e.get("shooter")) and (((not _same(v_e.get("aimAngle"), null)) or _ok(v_e.get("lockedFan"))) or (_value(v_e.get("shot")) <= _value((0.72 if _ok(v_e.get("boss")) else 0.55))))):
			v_e["aimAngle"] = null
			v_e["gateShot"]=false
			v_e["lockedFan"] = null
			v_e["shot"] = (1.2 if _ok(v_e.get("boss")) else (2.5 if _ok((_value(v_game.get("wave")) < _value(3))) else 1.6))
		if ((_ok(v_e.get("telegraph")) and _ok(_has(v_rangedArts, v_e.get("skin")))) and (not _ok(v_e.get("telegraph").get("bite")))):
			v_e["telegraph"] = null
			v_e["nextArt"] = _plus(v_t, 3.4)
	v_game["dispel"]=v_shards
	v_game["clearedAt"]=v_t
	v_game["enemies"] = _filter(v_game.get("enemies"), part_dispelBarrage_28553)
	return v_shards

const SKY_ORDER = ["fire","frost","quake","gale"]

func field_name(kind,royal: bool):
	return v_royalNames[SKY_ORDER.find(kind)] if royal and kind in SKY_ORDER else v_fieldStyles[kind][0]

func field_duration(kind,royal: bool):
	return v_fieldStyles[kind][2] * (2 if royal else 1)

func active_field(kind):
	for field in v_game.siege.fields:
		if field.kind==kind and field.end>v_game.time:return field
	return null

func protected_field(kind):
	var current=active_field(kind)
	return current!=null and current.get("royal",false)

func field_hit(kind: String, royal: bool, pulse: int) -> float:
	var power: float=v_fieldStyles[kind][3]
	if kind=="quake":
		# Same 14 -> 30 curve, sampled three or five times.
		return (28. if royal else 14.)+8.*pulse
	if kind=="fire":
		power *= 1.+.8*pulse/maxf(1.,field_duration(kind,royal)-1.)
	return power*(2. if royal else 1.)

func wind_step(e: Dictionary):
	# One move per field pulse, never per tornado sprite. Clip the segment
	# at the first blocked footprint instead of pushing through a ridge.
	var flying = v_airborne(e)
	var distance = 20. * v_controlScale(e) * (.35 if e.get("boss") else 1.)
	var dest = maxf(24. if flying else v_groundStart(e),e.y-distance)
	if dest >= e.y: return
	if flying:
		e.y = dest
		return
	var pad = v_footRadius(e)
	var y: float = e.y
	while y>dest:
		e.y = maxf(dest,y-2.)
		var lane = v_terrainLane(v_mapChapter(),e.y,pad)
		if e.x<lane.lo or e.x>lane.hi or v_avoidRidge(e,e.x,lane.lo,lane.hi)!=e.x:
			e.y = y
			break
		y = e.y

func v_pulseField(p_field: Variant = null, damage_only: bool = false):
	var u_28632 = _read(v_fieldStyles, p_field.get("kind"))
	var v_art = _read(u_28632,1)
	var pulse = int(p_field.get("pulsesDone",0))
	var v_power = field_hit(p_field.kind,p_field.get("royal",false),pulse)
	# Finish a PC5/PC6 quake using its original damage on resume.
	if p_field.kind=="quake" and not p_field.get("rising"):
		v_power=68. if p_field.get("royal") else 34.
	if p_field.kind=="fire" and p_field.get("legacy"):
		v_power=7.*(1.+.2*(v_game.time-p_field.start))
	p_field.pulsesDone = pulse+1
	_invoke(v_soundscape.get("play"), [_plus("element", _read({"frost": 2, "sand": 12, "fire": 1, "gale": 8, "quake": 4}, p_field.get("kind")))])
	# The cast itself dispels once in v_castAt. Re-use its full hostile
	# attack filter on every later wind beat, including scheduled attacks.
	if p_field.kind=="gale" and pulse>0:
		p_field.shards=v_dispelBarrage()
	for u_28924 in _items(v_game.get("enemies")):
		var v_enemy = u_28924
		if (_value(v_enemy.get("hp")) <= _value(0)):
			continue
		if (_same(p_field.get("kind"), "quake")):
			v_enemy["shot"] = max(v_enemy.get("shot"), (1.5 * v_controlScale(v_enemy)))
			v_enemy.siegeTime = maxf(_value(v_enemy.get("siegeTime")),v_game.time+2.*v_controlScale(v_enemy))
		if p_field.kind=="gale" and not damage_only and not p_field.get("legacy"):
			wind_step(v_enemy)
		var v_contactMask = _read({"frost": 2, "sand": 12, "fire": 1, "gale": 8, "quake": 4}, p_field.get("kind"))
		v_registerContact(v_enemy, v_contactMask, false, p_field.get("kind"))
		_write(v_enemy.get("contact"), "seed", _plus((_value(p_field.get("turn")) * v_TAU), (_value(v_enemy.get("x")) * 0.028)))
		var v_hp = v_enemy.get("hp")
		Weave.activate(self,v_enemy,v_contactMask,p_field.get("form","flush"),p_field.get("critical",false))
		v_strike(v_enemy, (_value((v_power * _value(p_field.get("power")))) * _value(v_spellAffinity(p_field.get("weights"), v_enemy))), (_last if _test(_read(_read(v_elements, v_art), "light")) else "#d1dffe"), p_field.get("hit"), field_name(p_field.kind,p_field.get("royal",false)), true)
		for u_29582 in _items((_last if _test(_read(v_enemy.get("telegraph"), "gills")) else [])):
			var v_gill = u_29582
			if (not _ok(v_gill.get("done"))):
				_change(v_gill, "charge", "+=", (v_hp - _value(v_enemy.get("hp"))))

func part_prepareEchoes_29786(p_clone, from_type, from_cards, from_weights):
	var v_rates = v_cardRates(from_weights, p_clone.get("fatigue"), p_clone.get("weapon"))
	p_clone["fatigue"] = v_nextFatigue(p_clone.get("fatigue"), from_weights)
	return {"clone": p_clone, "rates": v_rates, "weather": v_fieldType(from_type, from_cards)}

func part_prepareEchoes_29752(p_c):
	return ((_value(p_c.get("end")) > _value(v_game.get("time"))) if _test((_value(p_c.get("hp")) > _value(0))) else _last)

func v_prepareEchoes(p_type: Variant = null, p_cards: Variant = null, p_weights: Variant = null):
	return _map(_filter(v_game.get("siege").get("clones"), part_prepareEchoes_29752), part_prepareEchoes_29786.bind(p_type, p_cards, p_weights))

func part_launchMagic_32585(p_f, from_weather):
	return (not _same(p_f.get("kind"), from_weather))

func v_launchMagic(p_cast: Variant = null, p_type: Variant = null, p_cards: Variant = null, p_echoes: Variant = null, follow_up: bool = false):
	if p_echoes == null: p_echoes = v_prepareEchoes(p_type, p_cards, p_cast.get("weights"))
	var v_kind = v_fieldType(p_type, p_cards)
	var v_s = v_game.get("siege")
	if (_same(p_type, "four")):
		p_cast["next"] = _plus(v_game.get("time"), 0.14)
		p_cast["sweepTimes"] = []
	v_chargeFields(p_cast, v_kind)
	var v_global = (_same(p_type, "royal"))
	var v_directTool = ((_last if _test(v_global) else (not _ok(v_nearest(p_cast.get("point"), v_s.get("units"), 30)))) if _test((_same(v_s.get("role"), 3))) else _last)
	# A copied gale gets its own visible impact, never a new storm clock.
	var wind_echo: bool = follow_up and v_kind=="gale"
	if wind_echo or v_global or (not _ok(v_kind) and (v_s.role != 3 or _ok(v_directTool))):
		var v_event = v_queueBattleSpell(p_cast.get("origin"), p_cast.get("point"), p_type, p_cast.get("element"), p_cast.get("elementMask"))
		p_cast["fxSeed"] = v_event.get("turn")
		v_event["geometry"] = p_cast
	if (((_same(v_s.get("role"), 1)) or ((_same(v_s.get("role"), 2)) and (not _same(p_type, "four")))) or ((_same(v_s.get("role"), 3)) and _ok(_length(v_s.get("units"))))):
		v_reserveCast(p_cast, p_type, p_cards, (_last if _test(v_kind) else ((not _same(v_s.get("role"), 3)) if _test(v_global) else _last)))
	var v_weatherPower = Ledger.new(true, [])
	if _ok(v_kind):
		_record(v_weatherPower, v_kind, (_value((_value(v_game.get("power")) * _value(p_cast.get("damageRate")))) * v_multiplier.call()))
	else:
		if (_ok(v_directTool) or ((_same(v_s.get("role"), 1)) and _ok(p_cast.get("relayed")))):
			_push(v_game.get("casts"), [_combine([p_cast, {"damageRate": (_value(p_cast.get("damageRate")) * 0.65)}])])
		else:
			if ((_ok(v_global) or (_same(v_s.get("role"), 0))) or (_same(v_s.get("role"), 2))):
				_push(v_game.get("casts"), [p_cast])
	if _ok(_length(p_echoes)):
		p_cast["fusedTargets"] = Ledger.new(false, [])
	for u_31124 in _items(p_echoes):
		var u_31135 = u_31124
		var v_clone = _read(u_31135, "clone")
		var v_rates = _read(u_31135, "rates")
		var v_weather = _read(u_31135, "weather")
		if (((_value(v_clone.get("hp")) <= _value(0)) or (_value(v_game.get("time")) >= _value(v_clone.get("end")))) or (not _ok(_includes(v_s.get("clones"), v_clone)))):
			continue
		v_clone["castAt"] = v_game.get("time")
		v_clone["poseKind"] = "card"
		v_clone["castMask"] = p_cast.get("elementMask")
		v_clone["castMapOnly"] = p_cast.get("mapOnly")
		if _ok(v_weather):
			var v_power = (_value((_value((_value(v_clone.get("power")) * _value(v_clone.get("hitMultiplier")))) * _value(v_rates.get("damageRate")))) * v_cloneOutput)
			_record(v_weatherPower, v_weather, _plus((_last if _test(_lookup(v_weatherPower, v_weather)) else 0), v_power))
			v_addSparks(v_clone.get("x"), v_clone.get("y"), "#b9faff", 12, "star")
			continue
		var v_aim = v_aiming(p_cast.get("spell"), p_cast.get("point"), v_clone)
		var v_target = v_nearest(v_clone, v_game.get("enemies"), v_aim.get("reach"))
		var v_span = min(v_aim.get("reach"), _dist(v_clone, p_cast.get("point")))
		var v_point = ({"x": v_target.get("x"), "y": v_target.get("y")} if _ok(v_target) else {"x": _plus(v_clone.get("x"), (v_span * _value(cos(v_aim.get("angle"))))), "y": _plus(v_clone.get("y"), (v_span * _value(sin(v_aim.get("angle")))))})
		if (_same(p_type, "four")):
			v_faceDirection(v_clone, 0, (-1))
		else:
			v_faceDirection(v_clone, (_value(v_point.get("x")) - _value(v_clone.get("x"))), (_value(v_point.get("y")) - _value(v_clone.get("y"))))
		var v_show = v_queueBattleSpell(v_clone, v_point, p_type, p_cast.get("element"), p_cast.get("elementMask"), true)
		v_show["geometry"] = _combine([v_aim, {"sweepTimes": p_cast.get("sweepTimes"), "angle": atan2((_value(v_point.get("y")) - _value(v_clone.get("y"))), (_value(v_point.get("x")) - _value(v_clone.get("x"))))}])
		_push(v_game.get("casts"), [_combine([p_cast, v_aim, v_rates, {"fxSeed": v_show.get("turn"), "origin": {"x": v_clone.get("x"), "y": v_clone.get("y")}, "point": v_point, "angle": atan2((_value(v_point.get("y")) - _value(v_clone.get("y"))), (_value(v_point.get("x")) - _value(v_clone.get("x")))), "echo": true, "echoPower": v_clone.get("power"), "echoMultiplier": v_clone.get("hitMultiplier")}])])
	for u_32511 in _items(v_weatherPower):
		var u_32521 = u_32511
		var v_weather_loc15 = _read(u_32521,0)
		var v_power_loc16 = _read(u_32521,1)
		var bonus = wind_echo or (not v_global and (protected_field(v_weather_loc15) or p_cast.get("instantField",false)))
		var v_field = {"critical":p_cast.get("critical",false),"form":p_cast.get("form","flush"),"kind":v_weather_loc15, "turn":v_runRandom(), "weights":p_cast.weights,
			"start":v_game.time,"end":v_game.time+field_duration(v_weather_loc15,v_global),
			"next":v_game.time+1., "royal":v_global, "pulsesDone":0, "rising":true,
			"power":v_rankedPower(p_cast,v_power_loc16),"hit":p_cast.hitRate}
		if (_same(v_weather_loc15, "gale")):
			v_field["shards"] = (_last if _test(p_cast.get("dispelled")) else [])
		if not bonus:
			v_s["fields"] = _filter(v_s.get("fields"), part_launchMagic_32585.bind(v_weather_loc15))
			_push(v_s.get("fields"), [v_field])
		_invoke(v_soundscape.get("play"), ["field", p_cast.get("element"), v_weather_loc15])
		_invoke(v_soundscape.get("play"), ["drum", 2])
		v_pulseField(v_field,wind_echo)
		v_showNotice(field_name(v_weather_loc15,v_global)+("  ·  追擊一次" if bonus else ""))

func v_addTower(p_kind: Variant = null):
	var v_towers = v_game.get("siege").get("towers")
	var v_i = _length(v_towers)
	var v_x = _read([390, 890, 490, 790, 565, 715], _mod(v_i, 6))
	_push(v_towers, [{"kind": p_kind, "x": v_x, "hp": (24 if _ok((_same(p_kind, "cannon"))) else 18), "maxHp": (24 if _ok((_same(p_kind, "cannon"))) else 18), "y": _plus(_plus(v_WALL_TOP, 6), (floori((v_i / float(6))) * 10)), "next": v_game.get("time")}])

func v_nearestFort(p_enemy: Variant = null, p_reach: Variant = null):
	var v_s = v_game.get("siege")
	var v_targets = (_concat(v_s.get("towers"), [v_s.get("units")]) if _ok((_same(v_s.get("role"), 3))) else _slice(v_s.get("towers")))
	if ((_value(v_s.get("fence")) > _value(0)) and (not _ok(v_airborne(p_enemy)))):
		_push(v_targets, [{"kind": "fence", "hp": v_s.get("fence"), "x": p_enemy.get("x"), "y": (v_WALL_TOP - 47)}])
	return v_nearest(p_enemy, v_targets, p_reach)

func part_damageFort_34482(p_t, from_fort):
	return (not _same(p_t, from_fort))

func part_damageFort_34527(p_u, from_fort):
	return (not _same(p_u, from_fort))

func v_damageFort(p_fort: Variant = null, p_power: Variant = null):
	_invoke(v_soundscape.get("play"), ["armor"])
	var v_s = v_game.get("siege")
	if (_same(p_fort.get("kind"), "fence")):
		v_s["fence"] = max(0, (_value(v_s.get("fence")) - max(1, ceili((p_power * 0.65)))))
		v_s["fenceHitAt"] = v_game.get("time")
		v_s["fenceHitX"] = p_fort.get("x")
		var v_count = ceili(((v_RIGHT - v_LEFT) / float(96)))
		_add(v_s.get("chippedFence"), clamp(floori((_value((_value((_value(p_fort.get("x")) - v_LEFT)) * v_count)) / float((v_RIGHT - v_LEFT)))), 0, (v_count - 1)))
		if (not _ok(v_s.get("fence"))):
			v_s["fenceFellAt"] = v_game.get("time")
			_invoke(v_soundscape.get("play"), ["collapse"])
	else:
		if ((_same(v_s.get("role"), 3)) and _ok(_includes(v_s.get("units"), p_fort))):
			var v_raw = (max(1, (p_power - 1)) if _ok(v_trained("bracing")) else p_power)
			var v_damage = (_value((_value((_value((v_raw * _value((100 - _value(v_towerSpecs(v_s).get("armor")))))) / float(100))) * _value((100 - _value((_last if _test(p_fort.get("shieldPct")) else 0)))))) / float(100))
			p_fort["hp"] = (_value(roundi((_value((_value(p_fort.get("hp")) - v_damage)) * 1000000))) / float(1000000))
		else:
			_change(p_fort, "hp", "-=", p_power)
		p_fort["hitAt"] = v_game.get("time")
		if (_value(p_fort.get("hp")) <= _value(0)):
			_invoke(v_soundscape.get("play"), ["collapse"])
			v_rememberFall((_last if _test(p_fort.get("kind")) else "arrow"), p_fort)
			v_s["towers"] = _filter(v_s.get("towers"), part_damageFort_34482.bind(p_fort))
			v_s["units"] = _filter(v_s.get("units"), part_damageFort_34527.bind(p_fort))
	v_addSparks(p_fort.get("x"), p_fort.get("y"), "#dfb184", 8, "shard")

func part_fireAutoAttacks_34719(from_actor, from_echo):
	return ((_value((_value(from_actor.get("power")) * _value(from_actor.get("hitMultiplier")))) * v_cloneOutput) if _ok(from_echo) else (_value(v_game.get("power")) * v_multiplier.call()))

func v_fireAutoAttacks(p_actor: Variant = null, p_stats: Variant = null, p_enemy: Variant = null):
	if (not _ok(p_enemy)):
		return null
	var v_echo = (not _same(p_actor, v_game.get("player")))
	var v_power = part_fireAutoAttacks_34719.bind(p_actor, v_echo)
	var v_speed = _plus(p_stats.get("attackSpeed"), (0.2 if _ok((_same(_read(p_stats.get("weapon"), "element"), 3))) else 0))
	if (_value(v_game.get("time")) >= _value(p_stats.get("nextAuto"))):
		if (not _ok(v_echo)):
			_invoke(v_soundscape.get("hero"), ["attack", 1])
		v_bolt(p_actor, p_enemy, (4 * _invoke(v_power, [])), 7, null, ("分身" if _ok(v_echo) else "普通攻擊"))
		p_stats["nextAuto"] = _plus(v_game.get("time"), (3.4 / float(v_speed)))
		v_faceDirection(p_actor, (_value(p_enemy.get("x")) - _value(p_actor.get("x"))), (_value(p_enemy.get("y")) - _value(p_actor.get("y"))))
		p_actor["castAt"] = v_game.get("time")
		p_actor["poseKind"] = "auto"
	if (_ok(p_stats.get("weapon")) and (_value(v_game.get("time")) >= _value(p_stats.get("nextWeapon")))):
		v_weaponFire(p_stats.get("weapon"), p_actor, p_enemy, _invoke(v_power, []), ("分身" if _ok(v_echo) else p_stats.get("weapon").get("name")))
		p_stats["nextWeapon"] = _plus(v_game.get("time"), (_value((_last if _defined(p_stats.get("weapon").get("interval")) else (1.9 if _ok((_same(p_stats.get("weapon").get("element"), 3))) else 2.6))) / float(v_speed)))
		if _ok(v_echo):
			p_actor["castAt"] = v_game.get("time")
			p_actor["poseKind"] = "auto"

func v_chooseClonePosition(p_clone: Variant = null, p_enemy: Variant = null):
	var v_wall = v_walkableWall
	var v_columns = max(2, ceili((_value((_value(v_wall.get("right")) - _value(v_wall.get("left")))) / float(48))))
	var v_best = null
	var v_bestCost = INF
	var v_col = 0
	while (_value(v_col) <= _value(v_columns)):
		for u_35851 in _items([0.12, 0.52, 0.9]):
			var v_depth = u_35851
			var v_spot = {"x": _plus(v_wall.get("left"), (_value((_value((_value(v_wall.get("right")) - _value(v_wall.get("left")))) * v_col)) / float(v_columns))), "y": _plus(v_wall.get("top"), (_value((_value(v_wall.get("bottom")) - _value(v_wall.get("top")))) * v_depth))}
			var v_travel = _dist(v_spot, p_clone)
			var v_cost = (_plus((v_travel * 0.18), max(0, (_dist(v_spot, p_enemy) - (v_autoRange * 0.78)))) if _ok(p_enemy) else (abs((v_travel - 190)) * 0.5))
			v_cost = _plus(v_cost, (4 * _value(max(0, (125 - _value(_dist(v_spot, v_game.get("player"))))))))
			for u_36261 in _items(v_game.get("siege").get("clones")):
				var v_peer = u_36261
				if (_same(v_peer, p_clone)):
					continue
				v_cost = _plus(v_cost, (2 * max(0, (90 - _dist(v_spot, v_peer)))))
				if _ok(v_peer.get("patrolPoint")):
					v_cost = _plus(v_cost, (4 * _value(max(0, (110 - _value(_dist(v_spot, v_peer.get("patrolPoint"))))))))
			v_cost = _plus(v_cost, (v_runRandom() * 12))
			if (_value(v_cost) < _value(v_bestCost)):
				v_bestCost = v_cost
				v_best = v_spot
		v_col += 1
	return v_best

func v_moveClone(p_clone: Variant = null, p_dt: Variant = null):
	var v_enemy = v_nearest(p_clone, v_game.get("enemies"))
	if ((not _ok(p_clone.get("patrolPoint"))) or (_value(v_game.get("time")) >= _value(p_clone.get("rethinkAt")))):
		p_clone["patrolPoint"] = v_chooseClonePosition(p_clone, v_enemy)
		p_clone["rethinkAt"] = _plus(_plus(v_game.get("time"), (0.85 if _ok(v_trained("watchful-echo")) else 1.1)), (v_runRandom() * 0.45))
	var v_dx = (_value(p_clone.get("patrolPoint").get("x")) - _value(p_clone.get("x")))
	var v_dy = (_value(p_clone.get("patrolPoint").get("y")) - _value(p_clone.get("y")))
	var v_remaining = Vector2(v_dx, v_dy).length()
	var v_step = min(v_remaining, (_value((_value(p_clone.get("speed")) * _value(_plus(1, (_last if _test(_read(p_clone.get("armor"), "stride")) else 0))))) * p_dt))
	p_clone["moving"] = (_value(v_step) > _value(0.01))
	if _ok(p_clone.get("moving")):
		p_clone["x"] = clamp(_plus(p_clone.get("x"), ((v_dx / float(v_remaining)) * v_step)), v_walkableWall.get("left"), v_walkableWall.get("right"))
		p_clone["y"] = clamp(_plus(p_clone.get("y"), ((v_dy / float(v_remaining)) * v_step)), v_walkableWall.get("top"), v_walkableWall.get("bottom"))
		v_advanceStride(p_clone, ((v_dx / float(v_remaining)) * v_step), ((v_dy / float(v_remaining)) * v_step))
		if (_value((_value(v_game.get("time")) - _value((_last if _defined(p_clone.get("castAt")) else (-1))))) >= _value(0.36)):
			v_faceDirection(p_clone, v_dx, v_dy)
	else:
		if (_ok(v_enemy) and (_value((_value(v_game.get("time")) - _value((_last if _defined(p_clone.get("castAt")) else (-1))))) >= _value(0.36))):
			v_faceDirection(p_clone, (_value(v_enemy.get("x")) - _value(p_clone.get("x"))), (_value(v_enemy.get("y")) - _value(p_clone.get("y"))))
	if (_ok(v_enemy) and (_value(_dist(p_clone, v_enemy)) <= _value(_plus(v_autoRange, (36 if _ok(v_trained("long-echo")) else 0))))):
		v_fireAutoAttacks(p_clone, p_clone, v_enemy)
		if (_same(p_clone.get("castAt"), v_game.get("time"))):
			v_faceDirection(p_clone, (_value(v_enemy.get("x")) - _value(p_clone.get("x"))), (_value(v_enemy.get("y")) - _value(p_clone.get("y"))))

func part_tickSiege_37859(p_f, from_time):
	return (_value(from_time) >= _value(p_f.get("end")))

func part_tickSiege_37929(p_f, from_time):
	return (_value(from_time) < _value(p_f.get("end")))

func part_tickSiege_38076(p_c, from_time):
	if (_value((from_time - _value(p_c.get("start")))) < _value(0.8)):
		return true
	if (_same(p_c.get("target").get("contact"), p_c)):
		p_c.get("target").erase("contact")
	return false

func part_tickSiege_38219(p_f, from_time):
	return (_value((from_time - _value(p_f.get("start")))) < _value(0.6))

func part_tickSiege_38277(p_effect, from_time):
	return (_value((from_time - _value(p_effect.get("start")))) < _value((1.14 if _ok(p_effect.get("contributors")) else 0.96)))

func part_tickSiege_38363(p_shot, from_time):
	return (_value((from_time - _value(p_shot.get("start")))) < _value(0.32))

func part_tickSiege_38430(p_c, from_time):
	return (_value((from_time - _value(p_c.get("fadeAt")))) < _value(1))

func part_tickSiege_38548(p_c, from_time):
	return ((_value(from_time) < _value(p_c.get("end"))) if _test((_value(p_c.get("hp")) > _value(0))) else _last)

func part_tickSiege_38607(p_impact, from_time):
	return (_value((from_time - _value(p_impact.get("start")))) < _value(0.36))

func v_tickSiege(p_dt: Variant = null):
	var v_s = v_game.get("siege")
	var v_time = v_game.get("time")
	if _ok(_some(v_s.get("fields"), part_tickSiege_37859.bind(v_time))):
		_invoke(v_soundscape.get("play"), ["tail"])
	v_s["fields"] = _filter(v_s.get("fields"), part_tickSiege_37929.bind(v_time))
	for u_37947 in _items(v_s.get("fields")):
		var v_f = u_37947
		while v_f.next < v_f.end-.000001 and v_time+.000001>=v_f.next:
			v_pulseField(v_f)
			v_f.next += 1.
	if _ok(v_s.get("contacts")):
		v_s["contacts"] = _filter(v_s.get("contacts"), part_tickSiege_38076.bind(v_time))
	v_s["falls"] = _filter(v_s.get("falls"), part_tickSiege_38219.bind(v_time))
	v_s["spellShows"] = _filter(v_s.get("spellShows"), part_tickSiege_38277.bind(v_time))
	v_s["shots"] = _filter(v_s.get("shots"), part_tickSiege_38363.bind(v_time))
	v_s["fadingClones"] = _filter(v_s.get("fadingClones"), part_tickSiege_38430.bind(v_time))
	for u_38453 in _items(v_s.get("clones")):
		var v_c = u_38453
		if ((_value(v_c.get("hp")) <= _value(0)) or (_value(v_time) >= _value(v_c.get("end")))):
			v_retireClone(v_c)
	v_s["clones"] = _filter(v_s.get("clones"), part_tickSiege_38548.bind(v_time))
	v_s["landings"] = _filter(v_s.get("landings"), part_tickSiege_38607.bind(v_time))
	v_refillDeployCharges(v_s)
	v_tickReserve(p_dt)
	if (_same(v_s.get("role"), 2)):
		for u_38705 in _items(v_game.get("enemies")):
			var v_enemy = u_38705
			var v_burn = v_enemy.get("mineBurn")
			if (not _ok(v_burn)):
				continue
			while (((_value(v_enemy.get("hp")) > _value(0)) and (_value(v_burn.get("next")) <= _value(v_game.get("time")))) and (_value(v_burn.get("next")) <= _value(v_burn.get("end")))):
				v_strike(v_enemy, v_burn.get("damage"), _read(v_elements, 0).get("light"), 0, "陷阱")
				_change(v_burn, "next", "+=", 1)
			if (_value(v_burn.get("next")) > _value(v_burn.get("end"))):
				v_enemy["mineBurn"] = null
	v_fireAutoAttacks(v_game.get("player"), v_s, v_relicEnemy(v_game.get("player"), v_s, v_nearest(v_game.get("player"), v_game.get("enemies"), v_autoRange)))
	for u_39108 in _items(v_s.get("clones")):
		var v_c_loc6 = u_39108
		v_recoverActor(v_c_loc6, v_c_loc6, v_c_loc6, p_dt)
		v_moveClone(v_c_loc6, p_dt)
	for u_39191 in _items(v_s.get("towers")):
		var v_t = u_39191
		var v_e = v_nearest(v_t, v_game.get("enemies"), (260 if _ok((_same(v_t.get("kind"), "cannon"))) else 320))
		v_t["aiming"] = (not _ok((not _ok(v_e))))
		if ((not _ok(v_e)) or (_value(v_time) < _value(v_t.get("next")))):
			continue
		v_t["firedAt"] = v_time
		var v_cannon = (_same(v_t.get("kind"), "cannon"))
		var v_origin = (v_aimTurret(v_t, v_e) if _ok(v_cannon) else v_t)
		v_bolt(v_origin, v_e, (10 if _ok(v_cannon) else 6), (0 if _ok(v_cannon) else 7), null, ("炮塔" if _ok(v_cannon) else "戰塔"))
		if _ok(v_cannon):
			for u_39522 in _items(v_game.get("enemies")):
				var v_other = u_39522
				if ((not _same(v_other, v_e)) and (_value(_dist(v_e, v_other)) < _value(45))):
					v_strike(v_other, 4, "#ffbc80", 1, "炮塔")
		v_t["next"] = _plus(v_time, (4.4 if _ok(v_cannon) else 2.6))

func part_equipLoot_39854(p_item, from_s):
	_write(from_s, p_item.get("slot"), p_item)
	from_s["lootName"] = _plus(_plus(_plus("已裝備 · ", p_item.get("rarity")), " "), p_item.get("name"))
	from_s["lootUntil"] = _plus(v_game.get("time"), 5)
	v_refreshHud()

func part_equipLoot_40855(from_item, from_equip, from_coins, from_button):
	if ((not _same(v_mode, "equipment")) or (not _ok(from_button.get("isConnected")))):
		return null
	v_game.erase("offerGear")
	_invoke(from_equip, [from_item])
	_change(v_game, "gold", "+=", from_coins)
	_bump(v_game, "shards", 1, false)
	v_setMode("playing")

func part_equipLoot_40320(p_item, p_i, from_next, from_current, from_equip):
	var v_coins = _read(v_salvageCoins, (from_current if _ok(p_i) else from_next).get("rarity"))
	var v_button = _choice()
	_write(v_button, "tint", _read(v_gearColors, p_item.get("rarity")))
	v_button.textContent = "%s\n%s · %s\n%s\n分解另一件得 %d 金"%[v_gearName(p_item),"新拾取" if p_i else "已裝備",p_item.rarity,p_item.effect,v_coins]
	var v_icon = _choice()
	_skip()
	v_setGearArt(v_icon, p_item)
	_prepend(v_button, [v_icon])
	v_button["onclick"] = part_equipLoot_40855.bind(p_item, from_equip, v_coins, v_button)
	return v_button

func v_equipLoot():
	var v_s = v_game.get("siege")
	var v_next = (_last if _defined(v_game.get("offerGear")) else _shift(v_s.get("gearQueue")))
	var v_current = _read(v_s, v_next.get("slot"))
	var v_equip = part_equipLoot_39854.bind(v_s)
	if (not _ok(v_current)):
		_invoke(v_equip, [v_next])
		return null
	v_game["offerGear"] = v_next
	v_setMode("equipment")
	_invoke(v_checkpoint.get("write"), [])
	v_showPanel(_plus("比較", _read(v_slotLabels, v_next.get("slot"))), "選一件保留，另一件按稀有度分解成金幣及 1 符鐵", "裝備效果僅在穿戴期間生效")
	var v_actions = v_byId("actions")
	v_actions["className"] = "choices"
	_replaceChildren(v_actions, _items(_map([v_current, v_next], part_equipLoot_40320.bind(v_next, v_current, v_equip))))
	_skip()

func v_aimTurret(p_unit: Variant = null, p_enemy: Variant = null):
	var v_dx = (_value(p_enemy.get("x")) - _value(p_unit.get("x")))
	var v_dy = (_value(p_enemy.get("y")) - _value((_value(p_unit.get("y")) - 9)))
	var v_gap = Vector2(v_dx, v_dy).length()
	p_unit["bearing"] = atan2(v_dx, (-v_dy))
	p_unit["firedAt"] = v_game.get("time")
	var v_reach = min(v_gap, v_muzzleLength)
	return {"x": _plus(p_unit.get("x"), (_value(sin(p_unit.get("bearing"))) * v_reach)), "y": (_value((_value(p_unit.get("y")) - 9)) - _value((_value(cos(p_unit.get("bearing"))) * v_reach)))}

func v_isOrdinaryPuppet(p_u: Variant = null):
	return (_same((_bits(p_u.get("aspect")) & _bits((_value(p_u.get("aspect")) - 1))), 0))

func v_reserveLimit(p_s: Variant = null):
	if (_same(p_s.get("role"), 1)):
		return (_value(min(_plus(2, p_s.get("tier")), _length(v_elements))) * _value(p_s.get("summonFactor")))
	if (_same(p_s.get("role"), 3)):
		return (3 * _value(p_s.get("summonFactor")))
	return INF

func part_deployReserve_42354(p_u, from_mask):
	return (_same(p_u.get("aspect"), from_mask))

func part_deployReserve_42334(p_mask, from_s):
	return (not _ok(_some(from_s.get("units"), part_deployReserve_42354.bind(p_mask))))

func v_deployReserve(p_point: Variant = null):
	var v_s = v_game.get("siege")
	if (_same(v_s.get("role"), 3)):
		if (not _ok(v_onTowerEdge(p_point))):
			return null
		p_point = v_towerEdgePoint(p_point.get("x"))
	if (_value(_length(v_s.get("units"))) >= _value(v_reserveLimit(v_s))):
		_shift(v_s.get("units"))
	var v_element = _mod(_bump(v_s, "unitsPlaced", 1, false), _length(v_elements))
	var v_aspect = (_bits(1) << _bits(v_element))
	if (_same(v_s.get("role"), 1)):
		var v_n = min(_plus(2, v_s.get("tier")), _length(v_elements))
		var v_allowed = _slice([1, 2, 4, 8], 0, v_n)
		if (_same(v_s.get("summonFactor"), 2)):
			_push(v_allowed, _items(_slice(v_echoAspects, 0, v_n)))
		v_aspect = _find(v_allowed, part_deployReserve_42334.bind(v_s))
		v_element = (_indexOf(v_echoAspects, v_aspect) if _ok((_bits(v_aspect) & _bits((v_aspect - 1)))) else (log(v_aspect) / log(2.0)))
	var v_towerHp = (v_towerSpecs(v_s).get("hp") if _ok((_same(v_s.get("role"), 3))) else null)
	var v_warmup = ((0.35 if _ok(v_trained("winding")) else 0.7) / float(_value((v_puppetAttackRate(v_game.get("level")) if _ok((_same(v_s.get("role"), 1))) else 1))))
	var v_unit = _combine([p_point, {"element": v_element, "aspect": v_aspect, "next": _plus(v_game.get("time"), v_warmup), "placed": v_game.get("time"), "size": 46, "blastBonus": 0, "boost": 1, "hp": (v_towerHp if _ok((_same(v_s.get("role"), 3))) else null), "maxHp": (v_towerHp if _ok((_same(v_s.get("role"), 3))) else null)}])
	if (_same(v_s.get("role"), 3)):
		v_fitTower(v_unit, v_s)
		v_unit["toss"]={"x":v_game.player.x,"y":v_game.player.y-28.}
		v_unit["commandUntil"] = _plus(v_game.get("time"), (3.6 if _ok(v_trained("command-time")) else 3))
	if (_same(v_s.get("role"), 2)):
		var v_p = v_game.get("player")
		v_faceDirection(v_p, (_value(p_point.get("x")) - _value(v_p.get("x"))), (_value(p_point.get("y")) - _value(v_p.get("y"))))
		v_p["castAt"] = _write(v_p, "throwAt", v_game.get("time"))
		v_p["throwSide"] = (1 if _ok((_value(p_point.get("x")) >= _value(v_p.get("x")))) else (-1))
		v_unit["flight"] = v_mineFlight(p_point)
		v_unit["placed"] = _plus(v_unit.get("flight").get("release"), v_unit.get("flight").get("duration"))
		v_unit["blastsUsed"] = 0
	_push(v_s.get("units"), [v_unit])

func v_mineFlight(p_point: Variant = null):
	var v_p = v_game.get("player")
	var v_angle = atan2((_value(p_point.get("y")) - _value(v_p.get("y"))), (_value(p_point.get("x")) - _value(v_p.get("x"))))
	var v_duration = (clamp(_plus(0.28, (_dist(v_p, p_point) / float(1250))), 0.28, 0.76) * (0.8 if _ok(v_trained("fast-throw")) else 1))
	return {"x": _plus(v_p.get("x"), ((15 * v_modelScale) * cos(v_angle))), "y": _plus(_plus(v_p.get("y"), 12), (((7 * sin(v_angle)) - 12) * v_modelScale)), "lift": (26 * v_modelScale), "release": _plus(v_game.get("time"), 0.09), "duration": v_duration, "height": _plus(26, (v_duration * 64)), "spin": (1 if _ok((_value(p_point.get("x")) >= _value(v_p.get("x")))) else (-1))}

func v_mineCharged(p_trap: Variant = null):
	return (_value((_value(v_game.get("time")) - _value(p_trap.get("placed")))) >= _value((1.25 if _ok(v_trained("short-fuse")) else 1.5)))

func v_blastRadius(p_trap: Variant = null):
	var v_base = (_value((_value(_plus(46, (10 * _value(v_game.get("siege").get("tier"))))) * 1.8)) * _value((1.12 if _ok(_includes(v_game.get("talents"), "blast-ring")) else 1)))
	var v_cap = _plus(_plus(v_base, (8 if _ok(v_trained("sensitive")) else 0)), (clamp(((_last if _defined(_read(p_trap, "size")) else 46) - 46), 0, 50) if _ok(v_trained("pressure")) else 0))
	var v_age = max(0, (_value(v_game.get("time")) - _value((_last if _defined(p_trap.get("landedAt")) else p_trap.get("placed")))))
	return min(v_cap, (v_base * _plus(0.5, (0.1 * v_age))))

func v_trapTriggered(p_trap: Variant = null):
	if ((_ok(p_trap.get("flight")) or _ok(p_trap.get("link"))) or (_value(v_game.get("time")) < _value(p_trap.get("rearmAt")))):
		return null
	return v_nearest(p_trap, v_game.get("enemies"), v_blastRadius(p_trap))

func v_trapBlastLimit(p_s: Variant = null, p_tier: Variant = null):
	if p_tier == null: p_tier = p_s.get("tier")
	return (_plus(1, min(2, p_tier)) * _value(p_s.get("summonFactor")))

func part_triggerTrap_44892(p_b, from_unit, from_radius):
	return (_value(_dist(from_unit, p_b)) > _value(_plus(_plus(from_radius, p_b.get("r")), (20 if _ok(v_trained("null-shell")) else 0))))

func v_triggerTrap(p_unit: Variant = null):
	var v_s = v_game.get("siege")
	if ((((not _ok(_includes(v_s.get("units"), p_unit))) or _ok(p_unit.get("flight"))) or (_value(v_game.get("time")) < _value(p_unit.get("rearmAt")))) or (_value(_read(p_unit.get("link"), "at")) > _value(v_game.get("time")))):
		return null
	var v_index = (_last if _test(_read(p_unit.get("link"), "index")) else 0)
	p_unit.erase("link")
	if (not _ok(v_index)):
		v_linkMines(p_unit)
	var v_hitEnemy = false
	_invoke(v_soundscape.get("play"), ["trigger", p_unit.get("element")])
	var v_charged = v_mineCharged(p_unit)
	var v_radius = v_blastRadius(p_unit)
	v_queueBattleSpell(p_unit, p_unit, (_last if _test(p_unit.get("spellType")) else "single"), p_unit.get("element"), (_last if _test(p_unit.get("spellMask")) else (_bits(1) << _bits(p_unit.get("element")))), false, v_radius)
	if (_ok(v_charged) or _ok(p_unit.get("spellMask"))):
		v_game["bullets"] = _filter(v_game.get("bullets"), part_triggerTrap_44892.bind(p_unit, v_radius))
	for u_44964 in _items(v_game.get("enemies")):
		var v_e = u_44964
		if ((_value(v_e.get("hp")) <= _value(0)) or (_value(_dist(p_unit, v_e)) > _value(_plus(v_radius, v_e.get("radius"))))):
			continue
		if (not _ok(v_e.get("part"))):
			v_hitEnemy = true
		var v_power = (_value((_value((_value((_value(_read(v_trapRates, v_index)) * _value(_plus(_plus((29 if _ok(v_trained("mine-core")) else 26), (6 * _value(v_game.get("siege").get("tier")))), (_last if _test(p_unit.get("castPower")) else 0))))) * _value(p_unit.get("boost")))) * _value(v_game.get("power")))) * v_multiplier.call())
		v_e.lastInk=p_unit.get("spellMask",0) if p_unit.get("spellMask") else 0
		v_strike(v_e, (_value((_value((_value(_plus(1, v_maskAffinity(p_unit.get("spellMask"), v_e, p_unit.get("elementCounts")))) * v_power)) * ((1.65 if _ok(v_trained("full-charge")) else 1.5) if _ok(v_charged) else 1))) * _value((1.12 if _ok((v_trained("siege-mine") if _test((_last if _test(v_e.get("boss")) else v_e.get("captain"))) else _last)) else 1))), _read(v_elements, p_unit.get("element")).get("light"), 1, "陷阱")
		if (_value(v_e.get("hp")) <= _value(0)):
			continue
		var v_mask = (_last if _test(p_unit.get("spellMask")) else 0)
		if _ok(v_mask):
			v_markImpact(v_e, v_mask)
		v_applyFusion(v_mask, v_e, p_unit, null, p_unit.get("elementCounts"))
		var v_control = (v_controlScale(v_e) * _value((0.35 if _ok(v_e.get("boss")) else 1)))
		if (not _ok((_bits(v_mask) & _bits((v_mask - 1))))):
			if _ok((_bits(v_mask) & _bits(1))):
				if ((not _ok(v_e.get("mineBurn"))) or (_value(v_e.get("mineBurn").get("end")) <= _value(v_game.get("time")))):
					v_e["mineBurn"] = {"next": _plus(v_game.get("time"), 1)}
				_write(v_e.get("mineBurn"), "end", _plus(v_game.get("time"), (4 if _ok(v_trained("cinder")) else 3)))
				_write(v_e.get("mineBurn"), "damage", (_value((4 * _value(v_game.get("power")))) * _plus(1, v_affinityFor(0, v_e))))
			if (_ok((_bits(v_mask) & _bits(2))) and (not _ok(v_airborne(v_e)))):
				v_e["mineSlowUntil"] = _plus(v_game.get("time"), ((4 if _ok(v_trained("brine")) else 3) * v_control))
			if (_ok(v_charged) or _ok((_bits(v_mask) & _bits(4)))):
				v_e["rootUntil"] = max((_last if _test(v_e.get("rootUntil")) else 0), _plus(v_game.get("time"), (v_control * (_plus((3 if _ok(v_charged) else 1.5), (0.5 if _ok(v_trained("anchor")) else 0)) if _ok((_bits(v_mask) & _bits(4))) else 2))))
			if _ok((_bits(v_mask) & _bits(8))):
				v_e["y"] = max(24, (_value(v_e.get("y")) - (v_control * (60 if _ok(v_trained("wind-shear")) else 48))))
		v_e["siegeTime"] = _plus(v_game.get("time"), (2.7 * v_controlScale(v_e)))
		v_e["shot"] = max(v_e.get("shot"), ((3.5 if _ok(v_charged) else 1.8) * v_controlScale(v_e)))
		v_e["aimAngle"] = null
	if _ok(v_hitEnemy):
		v_feedback()
	_bump(p_unit, "blastsUsed", 1, false)
	if (_value(p_unit.get("blastsUsed")) < _value(v_trapBlastLimit(v_game.get("siege")))):
		p_unit["placed"] = v_game.get("time")
		p_unit["rearmAt"] = _plus(v_game.get("time"), (1.2 if _ok(v_trained("reset-spring")) else 1.5))
	else:
		v_finishMine(p_unit)

func part_reserveCast_46892(p_c, from_u):
	return (_bits(from_u.get("aspect")) & _bits((_bits(1) << _bits(p_c.get("element")))))

func part_reserveCast_47587(p_trap, from_cast, from_field):
	return ((_last if _test(from_field) else v_spellOverlaps(from_cast, _combine([p_trap, {"radius": v_blastRadius(p_trap)}]))) if _test(((not _ok(_has(from_cast.get("infused"), p_trap))) if _test((not _ok(p_trap.get("flight")))) else _last)) else _last)

func v_reserveCast(p_cast: Variant = null, p_type: Variant = null, p_cards: Variant = null, p_field: Variant = null):
	var v_s = v_game.get("siege")
	var v_charge = v_rankedPower(p_cast, (_value((_value(p_cast.get("spell").get("power")) * _plus(1, (0.3 * (_length(p_cards) - 1))))) * _value(p_cast.get("damageRate"))))
	if (_same(v_s.get("role"), 1)):
		for u_46831 in _items(v_s.get("units")):
			var v_u = u_46831
			var v_matches = _length(_filter(p_cards, part_reserveCast_46892.bind(v_u)))
			_change(v_u, "boost", "+=", (((v_matches * 0.18) * (1.15 if _ok(v_trained("inlay")) else 1)) / float(_value(v_u.get("boost")))))
			if _ok(v_matches):
				if (_same(_length(p_cards), 5)):
					v_u["overdriveUntil"] = _plus(v_game.get("time"), 3)
					v_adjustTempo(v_u)
				v_u["nextFusion"] = p_cast.get("elementMask")
				v_u["nextWeights"] = p_cast.get("weights")
				v_u["chargedPattern"] = p_type
				v_u["chargedRank"] = p_cast.get("rankFactor")
				v_u["fusionPoint"] = p_cast.get("point")
				v_u["rapidShots"] = min((8 if _ok(v_trained("spool")) else 6), _plus((_last if _test(v_u.get("rapidShots")) else 0), (2 * v_matches)))
				v_u["next"] = min(v_u.get("next"), _plus(v_game.get("time"), (0.09 if _ok(v_trained("quick-thread")) else 0.18)))
	else:
		if (_same(v_s.get("role"), 2)):
			_ensure(p_cast, "infused", Ledger.new(false, []))
			var v_targets = _filter(v_s.get("units"), part_reserveCast_47587.bind(p_cast, p_field))
			if (not _ok(_length(v_targets))):
				return null
			for u_47739 in _items(v_targets):
				var v_u_loc5 = u_47739
				_add(p_cast.get("infused"), v_u_loc5)
				_change(v_u_loc5, "boost", "+=", (0.4 if _ok(v_trained("tuning")) else 0.35))
				if (_same(p_type, "pair")):
					v_u_loc5["size"] = min((96 if _ok(v_trained("pressure")) else 86), _plus(_read(v_u_loc5, "size"), (25 if _ok(v_trained("pressure")) else 20)))
				v_u_loc5["blastBonus"] = min(100, _plus(_plus(v_u_loc5.get("blastBonus"), 16), (4 * (_length(p_cards) - 1))))
				v_u_loc5["element"] = p_cast.get("element")
				v_u_loc5["spellType"] = p_type
				_ensure(v_u_loc5, "elementCounts", [0, 0, 0, 0])
				for u_48137 in _items(p_cards):
					var v_card = u_48137
					_bump(v_u_loc5.get("elementCounts"), v_card.get("element"), 1, false)
				v_u_loc5["spellMask"] = (_bits((_last if _test(v_u_loc5.get("spellMask")) else 0)) | _bits(p_cast.get("elementMask")))
				v_u_loc5["castPower"] = v_charge
				if (not _ok(p_field)):
					v_queueBattleSpell(p_cast.get("origin"), v_u_loc5, p_type, p_cast.get("element"), v_u_loc5.get("spellMask"), true, v_blastRadius(v_u_loc5))
			var v_names = _read(v_spellMaterials, _read(v_targets, 0).get("spellMask")).get("name")
			v_showNotice((_plus(_plus(v_names, "地雷 · 爆炸半徑 "), roundi(v_blastRadius(_read(v_targets, 0)))) if _ok((_same(_length(v_targets), 1))) else _plus(_plus("元素注入 · ", _length(v_targets)), " 枚地雷")))
			for u_48574 in _items(v_targets):
				var v_u_loc8 = u_48574
				if _ok(v_trapTriggered(v_u_loc8)):
					v_triggerTrap(v_u_loc8)
		else:
			v_s["focusEnemy"] = v_nearest(p_cast.get("point"), v_game.get("enemies"), (100 if _ok(v_trained("lock")) else 80))
			v_s["focusUntil"] = _plus(v_game.get("time"), 3)
			v_s["focusPoint"] = p_cast.get("point")
			v_s["laneOrder"] = ((not _ok(v_nearest(p_cast.get("point"), v_s.get("units"), 30))) if _test(((not _ok(p_field)) if _test((not _ok(v_s.get("focusEnemy")))) else _last)) else _last)
			var v_aimedTower = (v_nearest(p_cast.get("point"), v_s.get("units"), 30) if _test((not _ok(p_field))) else _last)
			var v_mixed = (_bits(p_cast.get("elementMask")) & _bits((_value(p_cast.get("elementMask")) - 1)))
			for u_49002 in _items(([v_aimedTower] if _ok(v_aimedTower) else v_s.get("units"))):
				var v_tower = u_49002
				if _ok(v_mixed):
					v_tower["enchantment"] = p_cast.get("elementMask")
					v_tower["enchantWeights"] = p_cast.get("weights")
				v_tower["element"] = p_cast.get("element")
				v_tower["spellType"] = p_type
				v_tower["spellMask"] = (_last if _test(v_tower.get("enchantment")) else p_cast.get("elementMask"))
				v_tower["guardLane"] = ((_value(_dist(v_tower, p_cast.get("point"))) <= _value(v_towerRange())) if _test(v_s.get("laneOrder")) else _last)
				if ((_ok(v_aimedTower) or _ok(v_tower.get("guardLane"))) or (_ok(v_s.get("focusEnemy")) and (_value(_dist(v_tower, v_s.get("focusEnemy"))) <= _value(v_towerRange())))):
					v_tower["commandUntil"] = _plus(v_game.get("time"), (3.6 if _ok(v_trained("command-time")) else 3))
					if _ok(v_trained("field-tools")):
						v_tower["hp"] = min(v_tower.get("maxHp"), _plus(v_tower.get("hp"), 2))
					v_tower["castPower"] = (v_charge * (0.8 if _ok(v_trained("conductor")) else 0.65))
					v_tower["next"] = v_game.get("time")
				if ((not _ok(p_field)) and (not _same(p_type, "royal"))):
					v_queueBattleSpell(p_cast.get("origin"), v_tower, p_type, p_cast.get("element"), v_tower.get("spellMask"), true)
			if (_ok(v_mixed) and (not _ok(p_field))):
				v_showNotice(_plus(_plus(_read(v_spellMaterials, p_cast.get("elementMask")).get("name"), "附魔 · "), ("指定箭塔" if _ok(v_aimedTower) else "全體箭塔")))

func v_puppetAttackRate(p_level: Variant = null):
	return _plus(1, ((p_level - 1) * 0.01))

func v_puppetLevelUp():
	var v_ratio = (_value(v_puppetAttackRate((_value(v_game.get("level")) - 1))) / float(_value(v_puppetAttackRate(v_game.get("level")))))
	for u_50178 in _items(v_game.get("siege").get("units")):
		var v_puppet = u_50178
		if (_value(v_puppet.get("next")) > _value(v_game.get("time"))):
			v_puppet["next"] = _plus(v_game.get("time"), (_value((_value(v_puppet.get("next")) - _value(v_game.get("time")))) * v_ratio))

func v_wallLeashPoint(p_x: Variant = null, p_y: Variant = null):
	var v_p = v_game.get("player")
	p_x = clamp(p_x, v_walkableWall.get("left"), v_walkableWall.get("right"))
	p_y = clamp(p_y, v_walkableWall.get("top"), v_walkableWall.get("bottom"))
	var v_scale = min(1, (v_puppetLeash / float(_value((_last if _test(Vector2((p_x - _value(v_p.get("x"))), (p_y - _value(v_p.get("y")))).length()) else 1)))))
	return {"x": _plus(v_p.get("x"), (_value((p_x - _value(v_p.get("x")))) * v_scale)), "y": _plus(v_p.get("y"), (_value((p_y - _value(v_p.get("y")))) * v_scale))}

func part_puppetSpotFree_50754(p_u, from_point, from_self):
	return (_last if _test((_same(p_u, from_self))) else (_value(_dist(from_point, p_u)) >= _value(v_puppetPeerGap)))

func v_puppetSpotFree(p_point: Variant = null, p_self: Variant = null):
	return (_every(v_game.get("siege").get("units"), part_puppetSpotFree_50754.bind(p_point, p_self)) if _test((_value(_dist(p_point, v_game.get("player"))) >= _value(v_puppetHeroGap))) else _last)

func v_nearestPuppetSpace(p_unit: Variant = null, p_x: Variant = null, p_y: Variant = null):
	var v_anchor = v_wallLeashPoint(p_x, p_y)
	if _ok(v_puppetSpotFree(v_anchor, p_unit)):
		return v_anchor
	for u_51032 in _items([3, 6, 12, 20, 32, 48, 64, 82, 104, 130, 162, 200, 240, 280, 330, 400, 480, 560]):
		var v_r = u_51032
		var v_i = 0
		while (_value(v_i) < _value(24)):
			var v_angle = ((v_i * v_TAU) / float(24))
			var v_point = v_wallLeashPoint(_plus(v_anchor.get("x"), (cos(v_angle) * v_r)), _plus(v_anchor.get("y"), (sin(v_angle) * v_r)))
			if _ok(v_puppetSpotFree(v_point, p_unit)):
				return v_point
			v_i += 1
	return null

func v_moveToClearSpot(p_u: Variant = null, p_point: Variant = null):
	if ((_value(_dist(p_u, p_point)) > _value(18)) and (_value(v_game.get("time")) > _value(_plus(p_u.get("placed"), 0.1)))):
		p_u["recalledAt"] = v_game.get("time")
		v_addSparks(p_u.get("x"), (_value(p_u.get("y")) - 10), _read(v_spellMaterials, p_u.get("aspect")).get("ink"), 5, "star")
	p_u["x"] = p_point.get("x")
	p_u["y"] = p_point.get("y")

func part_settlePuppets_52199(p_a, p_b, from_member):
	return (p_a if _ok((_value(_dist(from_member, p_a)) <= _value(_dist(from_member, p_b)))) else p_b)

func v_settlePuppets():
	var v_p = v_game.get("player")
	var v_units = v_game.get("siege").get("units")
	for u_51708 in _items(v_units):
		var v_u = u_51708
		var v_point = v_nearestPuppetSpace(v_u, v_u.get("x"), v_u.get("y"))
		if _ok(v_point):
			v_moveToClearSpot(v_u, v_point)
			continue
		var v_side = (1 if _ok((_value(v_p.get("x")) < _value((_value(_plus(v_walkableWall.get("left"), v_walkableWall.get("right"))) / float(2))))) else (-1))
		var v_slots = []
		var v_col = 0
		while (_value(v_col) < _value(4)):
			for u_52029 in _items([v_walkableWall.get("top"), v_walkableWall.get("bottom")]):
				var v_y = u_52029
				_push(v_slots, [{"x": _plus(v_p.get("x"), (v_side * _plus(68, (v_col * 57)))), "y": v_y}])
			v_col += 1
		for u_52141 in _items(v_units):
			var v_member = u_52141
			var v_best = _reduce(v_slots, part_settlePuppets_52199.bind(v_member))
			v_moveToClearSpot(v_member, v_best)
			_splice(v_slots, _indexOf(v_slots, v_best), 1)
		break

func v_patrolPuppet(p_u: Variant = null, p_slot: Variant = null, p_dt: Variant = null):
	var v_player = v_game.get("player")
	if ((not _ok(p_u.get("patrol"))) or (_value(v_game.get("time")) >= _value(p_u.get("patrol").get("next")))):
		var v_threat = v_nearest(p_u, v_game.get("enemies"))
		var v_angle = _plus((_value(v_game.get("time")) * 0.85), (p_slot * 2.4))
		var v_flank = (clamp((_value(v_threat.get("x")) - _value(v_player.get("x"))), (-v_puppetLeash), v_puppetLeash) if _ok(v_threat) else 0)
		p_u["patrol"] = {"dx": _plus(v_flank, (cos(v_angle) * (64 if _ok(v_threat) else (v_puppetLeash * 0.94)))), "dy": ((sin(v_angle) * 32) - (12 if _ok(v_threat) else 0)), "next": _plus(v_game.get("time"), (0.38 if _ok(v_trained("intent")) else 0.55))}
	var v_goal = v_wallLeashPoint(_plus(v_player.get("x"), p_u.get("patrol").get("dx")), _plus(v_player.get("y"), p_u.get("patrol").get("dy")))
	var v_dx = (_value(v_goal.get("x")) - _value(p_u.get("x")))
	var v_dy = (_value(v_goal.get("y")) - _value(p_u.get("y")))
	var v_length = min(Vector2(v_dx, v_dy).length(), (_value((_value((_value((_value(v_player.get("speed")) * 1.2)) * _value(_plus(1, (_value((_value(v_game.get("level")) - 1)) * 0.005))))) * (1.15 if _ok(v_trained("quick-feet")) else 1))) * p_dt))
	var v_direction = atan2(v_dy, v_dx)
	var v_side = ((-1) if _ok(_mod(p_slot, 2)) else 1)
	p_u["moving"] = false
	if (_value(v_length) <= _value(0.02)):
		return null
	for u_53129 in _items([0, 0.52, (-0.52), 1.05, (-1.05), 1.52, (-1.52)]):
		var v_turn = u_53129
		var v_angle_loc11 = _plus(v_direction, (v_turn * v_side))
		var v_point = v_wallLeashPoint(_plus(p_u.get("x"), (v_length * cos(v_angle_loc11))), _plus(p_u.get("y"), (v_length * sin(v_angle_loc11))))
		var v_moved = _dist(p_u, v_point)
		if ((_value(v_moved) < _value((v_length * 0.2))) or (not _ok(v_puppetSpotFree(v_point, p_u)))):
			continue
		p_u["moving"] = true
		var v_oldStride = (_last if _test(p_u.get("stride")) else 0)
		p_u["stride"] = _mod(_plus(v_oldStride, (v_moved / float(8))), 4)
		if (not _same(floori((v_oldStride / float(2))), floori((_value(p_u.get("stride")) / float(2))))):
			_invoke(v_soundscape.get("play"), ["servo", p_u.get("element")])
		if (_value((_value(v_game.get("time")) - _value((_last if _defined(p_u.get("firedAt")) else (-1))))) > _value(0.3)):
			v_faceDirection(p_u, (_value(v_point.get("x")) - _value(p_u.get("x"))), (_value(v_point.get("y")) - _value(p_u.get("y"))))
		p_u["x"] = v_point.get("x")
		p_u["y"] = v_point.get("y")
		break

func v_musterPuppets():
	var v_s = v_game.get("siege")
	if (not _same(v_s.get("role"), 1)):
		return null
	while (_value(_length(v_s.get("units"))) < _value(v_reserveLimit(v_s))):
		var v_i = _length(v_s.get("units"))
		var v_x = _plus(v_game.get("player").get("x"), (((-1) if _ok((_value(_mod(v_i, 4)) < _value(2))) else 1) * _plus(_plus(v_puppetHeroGap, 6), (floori((v_i / float(4))) * 58))))
		var v_y = (v_walkableWall.get("bottom") if _ok(_mod(v_i, 2)) else v_walkableWall.get("top"))
		_write(v_game.get("player"), "puppetPoseAt", v_game.get("time"))
		v_deployReserve((_last if _test(v_nearestPuppetSpace(null, v_x, v_y)) else v_wallLeashPoint(v_x, v_y)))
		v_settlePuppets()
		var v_unit = _at(v_s.get("units"), (-1))
		v_unit["facing"] = 0
		_invoke(v_soundscape.get("play"), ["summon", v_unit.get("element")])
		if _ok(v_game.get("introduced")):
			_invoke(v_soundscape.get("hero"), ["skill", 3])
		v_addSparks(v_unit.get("x"), (_value(v_unit.get("y")) - 12), _read(v_elements, v_unit.get("element")).get("light"), 6, "star")

func part_tryPuppetFusion_54527(p_u, from_leader, from_target):
	return ((_value(_dist(from_leader, p_u)) <= _value(v_fusionRange.call())) if _test(((_value(_dist(p_u, from_target)) <= _value(v_puppetReach.call(p_u))) if _test(((not _same(p_u.get("aspect"), from_leader.get("aspect"))) if _test(v_isOrdinaryPuppet(p_u)) else _last)) else _last)) else _last)

func part_tryPuppetFusion_54921(p_value, p_u):
	return (_bits(p_value) | _bits(p_u.get("aspect")))

func v_tryPuppetFusion(p_leader: Variant = null, p_target: Variant = null, p_power: Variant = null):
	var v_s = v_game.get("siege")
	if ((not _ok(v_isOrdinaryPuppet(p_leader))) or (_value(v_game.get("time")) < _value((_last if _test(v_s.get("fusionReady")) else 0)))):
		return null
	var v_partners = _filter(v_s.get("units"), part_tryPuppetFusion_54527.bind(p_leader, p_target))
	if ((not _ok(_length(v_partners))) or (_value(v_runRandom()) >= _value(v_fusionChance.call()))):
		return null
	v_shuffle(v_partners)
	var v_team = [p_leader, _pop(v_partners)]
	while ((_ok(_length(v_partners)) and (_value(_length(v_team)) < _value(4))) and (_value(v_runRandom()) < _value((0.6 if _ok(v_trained("ensemble")) else 0.45)))):
		_push(v_team, [_pop(v_partners)])
	var v_mask = _reduce(v_team, part_tryPuppetFusion_54921, 0)
	var v_center = {"x": 0, "y": 0}
	for u_54981 in _items(v_team):
		var v_u = u_54981
		_change(v_center, "x", "+=", (_value(v_u.get("x")) / float(_length(v_team))))
		_change(v_center, "y", "+=", (_value((_value(v_u.get("y")) - 28)) / float(_length(v_team))))
		v_u["firedAt"] = v_game.get("time")
		v_faceDirection(v_u, (_value(p_target.get("x")) - _value(v_u.get("x"))), (_value(p_target.get("y")) - _value(v_u.get("y"))))
	_invoke(v_soundscape.get("hero"), ["skill", 3])
	v_s["fusionReady"] = _plus(v_game.get("time"), v_fusionCooldown.call())
	v_startDuet(v_team, v_center, p_target, p_power, v_mask)

func part_tickReserve_56645(p_a, from_s):
	return (_value(abs((_value(p_a.get("x")) - _value(from_s.get("focusPoint").get("x"))))) <= _value(52))

func v_tickReserve(p_dt: Variant = null):
	var v_s = v_game.get("siege")
	if ((_same(v_s.get("role"), 3)) and _ok(_length(v_s.get("chains")))):
		v_advanceTowerChains(v_s)
	if (_same(v_s.get("role"), 1)):
		v_settlePuppets()
	var v_assigned = (Ledger.new(false, []) if _ok((_same(v_s.get("role"), 1))) else null)
	for u_55458 in _items(_items(v_s.get("units"))):
		var v_u = u_55458
		if (_same(v_s.get("role"), 2)):
			if (_ok(v_u.get("flight")) and (_value(v_game.get("time")) >= _value(v_u.get("placed")))):
				if _ok(v_bounceMine(v_u)):
					continue
				v_u["landedAt"] = v_u.get("placed")
				v_u.erase("flight")
				_push(v_s.get("landings"), [{"x": v_u.get("x"), "y": v_u.get("y"), "start": v_u.get("placed")}])
				_invoke(v_soundscape.get("play"), ["mine-land"])
			if _ok(((_value(v_game.get("time")) >= _value(v_u.get("link").get("at"))) if _ok(v_u.get("link")) else v_trapTriggered(v_u))):
				v_triggerTrap(v_u)
			continue
		if (_same(v_s.get("role"), 1)):
			v_patrolPuppet(v_u, _indexOf(v_s.get("units"), v_u), p_dt)
			v_u["charging"] = ((_value(_length(v_game.get("enemies"))) > _value(0)) if _test(((_value((_value(v_u.get("next")) - _value(v_game.get("time")))) < _value(0.2)) if _test((_value(v_u.get("next")) > _value(v_game.get("time")))) else _last)) else _last)
		var v_attackRange = (v_puppetReach.call(v_u) if _ok((_same(v_s.get("role"), 1))) else v_towerRange())
		if ((_same(v_s.get("role"), 3)) and _ok(v_u.get("beam"))):
			var v_target = _read(_read(v_u.get("beam").get("links"), 0), "target")
			if ((_value(v_game.get("time")) >= _value(v_u.get("commandUntil"))) or (_value(v_game.get("time")) >= _value(v_u.get("next")))):
				v_u.erase("beam")
			else:
				if ((_value(_read(v_target, "hp")) > _value(0)) and (_value(_dist(v_u, v_target)) <= _value(v_attackRange))):
					v_u["bearing"] = atan2((_value(v_target.get("x")) - _value(v_u.get("x"))), (_value((_value(v_u.get("y")) - 9)) - _value(v_target.get("y"))))
		if ((_value(v_game.get("time")) < _value(v_u.get("next"))) or ((_same(v_s.get("role"), 3)) and (_value(v_game.get("time")) >= _value(v_u.get("commandUntil"))))):
			continue
		var v_focus = (v_s.get("focusEnemy") if _ok(((_value(v_game.get("time")) < _value(v_s.get("focusUntil"))) if _test((_same(v_s.get("role"), 3))) else _last)) else null)
		var v_puppetAim = (v_puppetTarget(v_u, v_attackRange, v_assigned) if _ok((_same(v_s.get("role"), 1))) else null)
		var v_intruder = (v_nearest(v_u, _filter(v_game.get("enemies"), part_tickReserve_56645.bind(v_s)), v_attackRange) if _test(((_value(v_game.get("time")) < _value(v_s.get("focusUntil"))) if _test(v_u.get("guardLane")) else _last)) else _last)
		var v_e = (_last if _test((_last if _test(v_intruder) else v_puppetAim)) else (v_focus if _ok(((_value(_dist(v_u, v_focus)) <= _value(v_attackRange)) if _test(((_value(v_focus.get("hp")) > _value(0)) if _test(v_focus) else _last)) else _last)) else v_nearest(v_u, v_game.get("enemies"), v_attackRange)))
		if (not _ok(v_e)):
			continue
		var v_chargedShot = ((_last if _test(v_u.get("castPower")) else 0) if _ok((_same(v_s.get("role"), 3))) else 0)
		var v_basePower = ((_value(_plus(8, (2 * _value(v_s.get("tier"))))) * _value(_plus(1, (_value((_value(v_game.get("level")) - 1)) * 0.015)))) if _ok((_same(v_s.get("role"), 1))) else _plus(v_towerSpecs(v_s).get("power"), v_chargedShot))
		var v_hitMultiplier = (_plus(1, ((v_multiplier.call() - 1) * 0.5)) if _ok((_same(v_s.get("role"), 1))) else v_multiplier.call())
		var v_rank = ((_last if _defined(v_u.get("chargedRank")) else 1) if _ok((v_u.get("chargedPattern") if _test((_same(v_s.get("role"), 1))) else _last)) else 1)
		var v_power = (_value((_value((_value((v_basePower * _value(v_u.get("boost")))) * _value(v_game.get("power")))) * v_hitMultiplier)) * v_rank)
		if (_ok(v_chargedShot) or _ok(v_u.get("enchantment"))):
			if (not _same(v_s.get("role"), 3)):
				v_queueBattleSpell(v_u, v_e, v_u.get("spellType"), v_u.get("element"), v_u.get("spellMask"))
			v_u["castPower"] = 0
		if (_same(v_s.get("role"), 1)):
			v_u["firedAt"] = v_game.get("time")
			v_faceDirection(v_u, (_value(v_e.get("x")) - _value(v_u.get("x"))), (_value(v_e.get("y")) - _value(v_u.get("y"))))
		var v_origin = (v_aimTurret(v_u, v_e) if _ok((_same(v_s.get("role"), 3))) else v_u)
		var v_mask = ((_bits(v_u.get("aspect")) | _bits((_last if _test(v_u.get("nextFusion")) else 0))) if _ok((_same(v_s.get("role"), 1))) else (_last if _test(v_u.get("enchantment")) else v_u.get("spellMask")))
		var v_weights = (v_u.get("nextWeights") if _ok((_same(v_s.get("role"), 1))) else v_u.get("enchantWeights"))
		var v_basicPower = (_value((v_power * _value((1.15 if _ok((v_trained("vigil") if _test((not _same(v_e.get("breachStart"), null))) else _last)) else 1)))) * _value((1.1 if _ok((_includes(v_game.get("talents"), "silk-core") if _test((_same(v_s.get("role"), 1))) else _last)) else 1)))
		var v_beam = ({"mask": (_last if _test(v_mask) else (_bits(1) << _bits(v_u.get("element")))), "links": []} if _ok((_same(v_s.get("role"), 3))) else null)
		var v_shot = v_bolt(v_origin, v_e, v_basicPower, v_u.get("element"), v_u.get("element"), _read(v_kitNames, v_s.get("role")), v_mask, v_weights, v_beam)
		if ((_ok(v_mask) and (not _ok((_bits(v_mask) & _bits((v_mask - 1)))))) and (_value(_plus((_last if _defined(v_e.get("lastBasicSummon")) else (-5)), 1)) <= _value(v_game.get("time")))):
			v_baseEffect(v_e, (log(v_mask) / log(2.0)))
			v_e["lastBasicSummon"] = v_game.get("time")
		if (_same(v_s.get("role"), 1)):
			v_guardSplash(v_e, v_basicPower, v_mask, v_weights)
			v_improvedPuppet(v_u, v_e, v_basicPower)
			var v_impact = v_queueBattleSpell(v_origin, v_e, (_last if _test(v_u.get("chargedPattern")) else "single"), v_u.get("element"), v_mask, true, (38 if _ok(v_u.get("chargedPattern")) else 24))
			v_impact["target"] = v_e
			if _ok((_bits(v_mask) & _bits((v_mask - 1)))):
				v_applyFusion(v_mask, v_e, (v_u.get("fusionPoint") if _ok(v_u.get("nextFusion")) else {"x": v_u.get("x"), "y": (_value(v_e.get("y")) - 24)}), null, v_weights)
			v_u["nextFusion"] = 0
			v_u["nextWeights"] = null
			v_u["chargedPattern"] = null
			v_u["chargedRank"] = 1
		if _ok(v_u.get("enchantment")):
			v_applyFusion(v_u.get("enchantment"), v_e, (_last if _test(v_s.get("focusPoint")) else v_e), null, v_weights)
		if (_same(v_s.get("role"), 1)):
			v_weaponImpact(v_s.get("weapon"), v_origin, v_e, ((v_basicPower * (1.18 if _ok(v_trained("thread-blade")) else 1)) * _value((0.65 if _ok(_read(v_s.get("weapon"), "pierce")) else 0.5))), v_u.get("element"), v_attackRange, _read(v_kitNames, v_s.get("role")), v_mask, v_weights)
		if (_same(v_s.get("role"), 3)):
			v_shot["flight"] = v_towerJumpTime()
			v_u["beam"] = v_beam
			if _ok(v_s.get("tier")):
				v_towerBurst(v_u, v_e, v_u.get("element"), v_mask, v_weights, (_value((_value((_value(v_towerSpecs(v_s).get("power")) * _value(v_u.get("boost")))) * _value(v_game.get("power")))) * v_hitMultiplier))
			_push(v_s.get("chains"), [{"tower": v_u, "beam": v_beam, "last": v_e, "struck": Ledger.new(false, [v_e]), "power": v_power, "element": v_u.get("element"), "mask": v_u.get("enchantment"), "weights": v_weights, "focus": v_s.get("focusPoint"), "percent": 150, "due": _plus(v_game.get("time"), v_towerJumpTime())}])
		if ((_same(v_s.get("role"), 1)) and (_value(v_e.get("hp")) > _value(0))):
			v_tryPuppetFusion(v_u, v_e, v_power)
		if (_same(v_s.get("role"), 1)):
			if (_value(v_u.get("rapidShots")) > _value(0)):
				_bump(v_u, "rapidShots", -1, false)
			var v_interval = ((0.26 if _ok(v_trained("accelerator")) else 0.32) if _ok((_value(v_u.get("rapidShots")) > _value(0))) else (1.85 if _ok(v_trained("rhythm")) else 2))
			v_u["next"] = _plus(v_game.get("time"), (v_interval / float(_value((_value(v_puppetAttackRate(v_game.get("level"))) * v_puppetTempo.call(v_u))))))
		else:
			v_u["next"] = _plus(v_game.get("time"), v_towerInterval(v_s))

func part_cardElementMask_60921(p_mask, p_card):
	return (_bits(p_mask) | _bits((_bits(1) << _bits(p_card.get("element")))))

func v_cardElementMask(p_cards: Variant = null):
	return _reduce(p_cards, part_cardElementMask_60921, 0)

func v_applyFusion(p_mask: Variant = null, p_enemy: Variant = null, p_center: Variant = null, p_burnDamage: Variant = null, p_weights: Variant = null):
	if ((not _ok((_bits(p_mask) & _bits((p_mask - 1))))) or (_value(p_enemy.get("hp")) <= _value(0))):
		return null
	v_markImpact(p_enemy, p_mask)
	var v_m = _read(v_spellMaterials, p_mask)
	var v_now = v_game.get("time")
	var v_control = (v_controlScale(p_enemy) * _value((0.35 if _ok(p_enemy.get("boss")) else 1)))
	if _ok(v_m.get("blind")):
		p_enemy["fusionBlindUntil"] = max((_last if _test(p_enemy.get("fusionBlindUntil")) else 0), _plus(v_now, (_value(v_m.get("blind")) * v_control)))
	if (_ok(v_m.get("slow")) and (not _ok(v_airborne(p_enemy)))):
		p_enemy["mineSlowUntil"] = max((_last if _test(p_enemy.get("mineSlowUntil")) else 0), _plus(v_now, (_value(v_m.get("slow")) * v_control)))
	if _ok(v_m.get("root")):
		p_enemy["rootUntil"] = max((_last if _test(p_enemy.get("rootUntil")) else 0), _plus(v_now, (_value(v_m.get("root")) * v_control)))
	if _ok(v_m.get("delay")):
		p_enemy["shot"] = max(p_enemy.get("shot"), (_value(v_m.get("delay")) * v_controlScale(p_enemy)))
		p_enemy["aimAngle"] = null
	if _ok(v_m.get("push")):
		p_enemy["y"] = max(24, (_value(p_enemy.get("y")) - _value((_value(v_m.get("push")) * v_control))))
	if _ok(v_m.get("pull")):
		var v_step = min(1, (_value((_value(v_m.get("pull")) * v_control)) / float((_last if _test(_dist(p_center, p_enemy)) else 1))))
		p_enemy["x"] = clamp(_plus(p_enemy.get("x"), (_value((_value(p_center.get("x")) - _value(p_enemy.get("x")))) * v_step)), v_LEFT, v_RIGHT)
		p_enemy["y"] = clamp(_plus(p_enemy.get("y"), (_value((_value(p_center.get("y")) - _value(p_enemy.get("y")))) * v_step)), 24, (v_WALL_TOP - 9))
	if _ok(v_m.get("scorch")):
		var v_old = p_enemy.get("fusionBurn")
		p_enemy["fusionBurn"] = {"mask": p_mask, "next": (_last if _defined(_read(v_old, "next")) else _plus(v_now, 1)), "end": max((_last if _test(_read(v_old, "end")) else 0), _plus(v_now, v_m.get("scorch"))), "source": v_m.get("name"), "damage": p_burnDamage, "affinity": _plus(1, v_maskAffinity(p_mask, p_enemy, p_weights))}

func part_queueBattleSpell_62522():
	return [(randf() * v_TAU), _plus(0.25, (randf() * 0.55))]

func part_queueBattleSpell_62725(p_event):
	return p_event.get("echo")

func v_queueBattleSpell(p_origin: Variant = null, p_point: Variant = null, p_type: Variant = null, p_element: Variant = null, p_mask: Variant = null, p_echo: Variant = null, p_blastRadius: Variant = null):
	if p_echo == null: p_echo = false
	if p_blastRadius == null: p_blastRadius = 0
	var v_events = v_game.get("siege").get("spellShows")
	var v_event = {"turn": (randf() * v_TAU), "scatter": _enumerate({"length": _plus(4, floori((randf() * 4)))}, part_queueBattleSpell_62522), "ox": p_origin.get("x"), "oy": p_origin.get("y"), "x": p_point.get("x"), "y": p_point.get("y"), "type": p_type, "element": p_element, "mask": p_mask, "echo": p_echo, "blastRadius": p_blastRadius, "start": v_game.get("time")}
	if (_value(_length(v_events)) >= _value(16)):
		var v_accent = _findIndex(v_events, part_queueBattleSpell_62725)
		if (_ok(p_echo) and (_value(v_accent) < _value(0))):
			return v_event
		_splice(v_events, (0 if _ok((_value(v_accent) < _value(0))) else v_accent), 1)
	_push(v_events, [v_event])
	return v_event

func part_campaign_63611(p_species):
	return _invoke(v_loadModel, [p_species.get("art")])

func part_gearCell_63902(p_o, from_item):
	return (_same(p_o.get("name"), from_item.get("name")))

func v_gearCell(p_item: Variant = null):
	p_item = (_last if _test(p_item.get("base")) else p_item)
	if (not _same(p_item.get("treasury"), null)):
		return p_item.get("treasury")
	if (not _same(p_item.get("relicCell"), null)):
		return p_item.get("relicCell")
	return (13 if _ok((_same(p_item.get("name"), v_legendaryWeapon.get("name")))) else _findIndex(v_gearCatalog, part_gearCell_63902.bind(p_item)))

func v_rememberFall(p_kind: Variant = null, p_unit: Variant = null):
	var v_falls = v_game.get("siege").get("falls")
	if (_value(_length(v_falls)) >= _value(28)):
		_shift(v_falls)
	_push(v_falls, [{"kind": p_kind, "unit": p_unit, "start": v_game.get("time")}])

func v_bind(p_q: Variant = null, p_g: Variant = null, p_e: Variant = null):
	if (not _same(p_q.get("dir"), null)):
		return null
	var v_sweep = (_same(p_g.get("spell"), v_spells.get("four")))
	var v_radial = (_same(p_g.get("spell").get("shape"), "area"))
	var v_o = (p_g.get("point") if _ok(v_radial) else p_g.get("origin"))
	var v_dx = (_value(p_e.get("x")) - _value(v_o.get("x")))
	var v_dy = (_value(p_e.get("y")) - _value(v_o.get("y")))
	var v_a = p_g.get("angle")
	var v_d = _plus((v_dx * cos(v_a)), (v_dy * sin(v_a)))
	p_q["dir"] = ((0 if _ok((_value(v_dx) >= _value(0))) else PI) if _ok(v_sweep) else atan2(v_dy, v_dx))
	p_q["seed"] = (_last if _defined((_last if _defined(p_g.get("fxSeed")) else p_e.get("phase"))) else 0)
	if (_same(p_g.get("spell"), v_spells.get("straight"))):
		p_q["dir"] = _plus(v_a, atan((_value(((65 * v_tau) / float(_value(p_g.get("reach"))))) * _value(cos(((v_tau * v_d) / float(_value(p_g.get("reach")))))))))
	if (_same(p_g.get("spell"), v_spells.get("triple"))):
		var v_side = ((v_dy * cos(v_a)) - (v_dx * sin(v_a)))
		p_q["dir"] = _plus(v_a, (clamp(roundi((atan2(v_side, v_d) / float(0.32))), (-1), 1) * 0.32))
	if ((_same(p_g.get("spell"), v_spells.get("single"))) or (_same(p_g.get("spell"), v_spells.get("pair")))):
		p_q["dir"] = v_a
	if ((not _ok(p_g.get("mapOnly"))) and _ok(_includes(["snake", "line", "rays"], p_g.get("spell").get("shape")))):
		var v_type = ("straight" if _ok((_same(p_g.get("spell"), v_spells.get("straight")))) else ("triple" if _ok((_same(p_g.get("spell"), v_spells.get("triple")))) else ("pair" if _ok((_same(p_g.get("spell"), v_spells.get("pair")))) else "single")))
		var v_f = (Vector2(v_dx, v_dy).length() if _ok((_same(v_type, "triple"))) else v_d)
		var v_u = (0.5 - _value(sin((_value(asin((1 - _value((2 * _value(_invoke(v_sat, [(_value((_value((v_f / float(_value(p_g.get("reach"))))) - 0.025)) / float(0.975))]))))))) / float(3)))))
		p_q["travel"] = max(0, (((_value(_read(v_handLifetimes, v_type)) * (0.39 if _ok((_same(v_type, "straight"))) else 0.255)) * v_u) - _value((_value(p_q.get("start")) - _value((_last if _defined(p_g.get("start")) else p_q.get("start")))))))

func part_createSignatureNodes_69839(arg0, p_rank, from_hero):
	var u_69840 = arg0
	var v_pattern = _read(u_69840,0)
	var v_name = _read(u_69840,1)
	return [_plus(_plus(_plus("rite-", from_hero), "-"), v_pattern), v_name, _plus(_plus(_plus(_plus(_plus(_plus(_plus(_plus("成功打出", _read(v_riteHandNames, v_pattern)), "，在落點半徑 "), _read(v_riteSizes, p_rank)), " 追加 "), _read(v_ritePowers, p_rank)), " 基礎元素傷害，"), _read(v_signatureSecondary, from_hero)), "。"), v_pattern]

func part_createSignatureNodes_70166(arg0, p_depth, from_branch, from_column, from_hero, from_nodes, from_requires):
	var u_70167 = arg0
	var v_id = _read(u_70167,0)
	var v_name = _read(u_70167,1)
	var v_detail = _read(u_70167,2)
	var v_pattern = _read(u_70167,3)
	_push(from_nodes, [{"hero": from_hero, "id": v_id, "name": v_name, "detail": v_detail, "pattern": v_pattern, "requires": from_requires[0], "branch": from_branch, "column": from_column, "depth": p_depth, "cost": 200, "tactic": _plus(_plus(_plus(_plus("派生路線　", from_branch), "　·　第 "), _plus(p_depth, 1)), " 階")}])
	from_requires[0] = v_id

func part_createSignatureNodes_70084(arg0, p_column, from_hero, from_roots, from_nodes):
	var u_70085 = arg0
	var v_branch = _read(u_70085,0)
	var v_steps = _read(u_70085,1)
	var v_requires = [_read(from_roots, from_hero).get("id")]
	_forEach(v_steps, part_createSignatureNodes_70166.bind(v_branch, p_column, from_hero, from_nodes, v_requires))

func part_createSignatureNodes_69776(p_paths, p_hero, from_roots, from_nodes):
	var v_patterns = _map(_read(v_signaturePatterns, p_hero), part_createSignatureNodes_69839.bind(p_hero))
	_forEach((_items(p_paths) + [["牌型秘術", v_patterns]]), part_createSignatureNodes_70084.bind(p_hero, from_roots, from_nodes))

func v_createSignatureNodes(p_roots: Variant = null):
	var v_nodes = []
	_forEach(v_signaturePaths, part_createSignatureNodes_69776.bind(p_roots, v_nodes))
	return v_nodes

func v_trained(p_id: Variant = null):
	return (_last if _test(_has(v_game.get("signature"), p_id)) else false)

func v_startSignatureRite(p_cast: Variant = null, p_type: Variant = null):
	var v_node = _lookup(v_game.get("rites"), p_type)
	if (not _ok(v_node)):
		return null
	var v_point = p_cast.get("point")
	if (_same(v_node.get("hero"), 3)):
		var v_tower = v_nearest(v_point, v_game.get("siege").get("units"), 30)
		if _ok(v_tower):
			v_point = (_last if _test(v_nearest(v_tower, v_game.get("enemies"), v_towerRange())) else v_point)
	_push(v_game.get("riteEffects"), [{"node": v_node, "mapOnly": p_cast.get("mapOnly"), "x": v_point.get("x"), "y": v_point.get("y"), "angle": p_cast.get("angle"), "start": v_game.get("time"), "radius": _read(v_riteSizes, v_node.get("depth")), "power": v_rankedPower(p_cast, (_value((_value((_value(_read(v_ritePowers, v_node.get("depth"))) * _value(v_game.get("power")))) * _value(p_cast.get("damageRate")))) * v_multiplier.call())), "weights": p_cast.get("weights"), "mask": p_cast.get("elementMask"), "color": _read(v_elements, p_cast.get("element")).get("light"), "hits": 0}])

func part_updateSignatureRites_72240(p_rite):
	return (_value((_value(v_game.get("time")) - _value(p_rite.get("start")))) < _value(v_riteDuration))

func v_updateSignatureRites():
	for u_71238 in _items(v_game.get("riteEffects")):
		var v_rite = u_71238
		var v_age = (_value(v_game.get("time")) - _value(v_rite.get("start")))
		var v_role = v_rite.get("node").get("hero")
		var v_pulses = (2 if _ok(((_value(v_age) >= _value(_plus(v_riteImpact, 0.18))) if _test((_same(v_role, 0))) else _last)) else (1 if _ok((_value(v_age) >= _value(v_riteImpact))) else 0))
		while (_value(v_rite.get("hits")) < _value(v_pulses)):
			var v_power = (_value(v_rite.get("power")) * _value((1 if _ok((_same(v_rite.get("hits"), 0))) else 0.5)))
			_bump(v_rite, "hits", 1, false)
			for u_71521 in _items(v_game.get("enemies")):
				var v_enemy = u_71521
				if ((_value(v_enemy.get("hp")) <= _value(0)) or (_value(_dist(v_rite, v_enemy)) > _value(_plus(v_rite.get("radius"), v_enemy.get("radius"))))):
					continue
				v_markImpact(v_enemy, v_rite.get("mask"))
				if (_ok(v_rite.get("mapOnly")) and _ok(v_enemy.get("contact"))):
					_write(v_enemy.get("contact"), "mapOnly", true)
				v_strike(v_enemy, (v_power * _value(v_spellAffinity(v_rite.get("weights"), v_enemy))), v_rite.get("color"), 0.35, v_rite.get("node").get("name"), v_rite.get("mapOnly"))
				if (_value(v_enemy.get("hp")) <= _value(0)):
					continue
				if (_same(v_role, 1)):
					v_enemy["rootUntil"] = max((_last if _test(v_enemy.get("rootUntil")) else 0), _plus(v_game.get("time"), (0.6 * v_controlScale(v_enemy))))
				if (_same(v_role, 2)):
					v_enemy["shot"] = max((_last if _test(v_enemy.get("shot")) else 0), (1.2 * v_controlScale(v_enemy)))
					v_enemy["aimAngle"] = null
				if (_same(v_role, 3)):
					v_enemy["y"] = max(24, (_value(v_enemy.get("y")) - _value((v_controlScale(v_enemy) * _value((5 if _ok(v_enemy.get("boss")) else 18))))))
	v_game["riteEffects"] = _filter(v_game.get("riteEffects"), part_updateSignatureRites_72240)

func part_campaign_72604():
	return (_last if _test(v_trialActive) else v_authorEdition)

func v_roleAvailable(p_index: Variant = null):
	return (_last if _test((_same(p_index, 0))) else ((_last if _test(_invoke(v_authorAccess, [])) else _includes(v_academyProfile.get("owned"), _read(v_rolePurchases, p_index))) if _test(((_value(p_index) < _value(_length(v_rolePurchases))) if _test((_value(p_index) > _value(0))) else _last)) else _last))

func v_validProfile(p_value: Variant = null):
	return (_every(p_value.get("best"), _integer) if _test(((_same(_length(p_value.get("best")), 4)) if _test((_array(p_value.get("best")) if _test((_array(p_value.get("owned")) if _test(((_value(p_value.get("gold")) >= _value(0)) if _test((_integer(p_value.get("gold")) if _test(p_value) else _last)) else _last)) else _last)) else _last)) else _last)) else _last)

func part_campaign_75659(arg0, p_i):
	var u_75660 = arg0
	var v_name = _read(u_75660,0)
	var v_role = _read(u_75660,1)
	var v_detail = _read(u_75660,2)
	return {"id": _plus("role-", p_i), "name": v_name, "cost": (v_roleCost if _ok(p_i) else 0), "role": p_i, "detail": _plus(_plus(v_role, "。"), v_detail)}

func part_applyStudies_75922(p_item):
	return p_item.get("id")

func part_applyStudies_75875(p_item, from_owned):
	return (_includes(from_owned, p_item.get("id")) if _test((not _ok(p_item.get("cd")))) else _last)

func part_applyStudies_75980(p_item, from_owned):
	return (_includes(from_owned, p_item.get("id")) if _test((_same(p_item.get("hero"), v_game.get("siege").get("role")))) else _last)

func part_applyStudies_76084(p_i):
	return p_i.get("id")

func part_applyStudies_76153(p_i):
	return [p_i.get("pattern"), p_i]

func part_applyStudies_76135(p_i):
	return p_i.get("pattern")

func part_applyStudies_76913(p_item):
	return ((_same(p_item.get("id"), v_academyProfile.get("equipped"))) if _test(p_item.get("cd")) else _last)

func v_applyStudies():
	var v_owned = v_academyProfile.get("owned")
	v_game["talents"] = _map(_filter(v_studies, part_applyStudies_75875.bind(v_owned)), part_applyStudies_75922)
	var v_specialties = _filter(v_specialTalents, part_applyStudies_75980.bind(v_owned))
	v_game["signature"] = Ledger.new(false, _map(v_specialties, part_applyStudies_76084))
	v_game["rites"] = Ledger.new(true, _map(_filter(v_specialties, part_applyStudies_76135), part_applyStudies_76153))
	v_game["riteEffects"] = []
	_push(v_game.get("talents"), _items(v_game.get("signature")))
	if _ok(v_trained("mana-well")):
		_bump(v_game.get("player"), "maxMana", 1, false)
		_bump(v_game.get("player"), "mana", 1, false)
	if _ok(v_trained("long-rune")):
		_change(v_game, "rangeBonus", "+=", 20)
	if _ok(v_trained("wide-rune")):
		_change(v_game, "areaBonus", "+=", 0.06)
	if _ok(v_trained("steady-rune")):
		_change(v_game, "hitDelay", "+=", 2)
	if _ok(v_trained("blood-seal")):
		_change(v_game.get("player"), "maxHp", "+=", 8)
		_change(v_game.get("player"), "hp", "+=", 8)
	if _ok(v_trained("mirror-ward")):
		_change(v_game, "ward", "+=", 0.12)
	if _ok(v_trained("field-balm")):
		_change(v_game, "pickupHeal", "+=", 2)
	if _ok(v_trained("return-banner")):
		_change(v_game, "waveHeal", "+=", 3)
	if _ok(v_trained("repair-gate")):
		_change(v_game, "gateRepair", "+=", 2)
	if _ok(_includes(v_owned, "stride")):
		_change(v_game.get("player"), "speed", "*=", 1.07)
	if _ok(_includes(v_owned, "mana")):
		_bump(v_game.get("player"), "maxMana", 1, false)
		_bump(v_game.get("player"), "mana", 1, false)
	if _ok(_includes(v_owned, "masonry")):
		_change(v_game, "gateRepair", "+=", 2)
	v_game["extraSkill"] = _find(v_studies, part_applyStudies_76913)
	if ((_same(v_game.get("siege").get("role"), 1)) and _ok(_read(v_puppetTechniqueNotes, _read(v_game.get("extraSkill"), "id")))):
		var v_skill = v_game.get("extraSkill")
		v_game["extraSkill"] = _combine([v_skill, {"detail": _plus(_plus(_plus(_plus("技 2 · ", _read(v_puppetTechniqueNotes, v_skill.get("id"))), " 冷卻 "), v_skill.get("cd")), " 秒。")}])
	v_game["extraReady"] = 0
	v_game["hasResonance"] = _includes(v_owned, "resonance")
	v_game["lastHandElement"] = null
	v_game["resonanceReady"] = 0

func part_useExtraSkill_77959(p_e, from_player, from_depth, from_width):
	return ((_value(abs((_value(p_e.get("x")) - _value(from_player.get("x"))))) <= _value(from_width)) if _test(((_value(p_e.get("y")) <= _value(v_WALL_TOP)) if _test(((_value(p_e.get("y")) >= _value((v_WALL_TOP - from_depth))) if _test((_value(p_e.get("hp")) > _value(0))) else _last)) else _last)) else _last)

func part_useExtraSkill_78116(p_best, p_e):
	return (p_e if _ok(((_last if _test((not _ok(p_best))) else (_value(p_e.get("y")) > _value(p_best.get("y")))) if _test((_value(p_e.get("hp")) > _value(0))) else _last)) else p_best)

func part_useExtraSkill_78331(p_e, from_targets):
	return ((not _ok(_includes(from_targets, p_e))) if _test((_value(p_e.get("hp")) > _value(0))) else _last)

func v_useExtraSkill(p_site: Variant = null):
	if (((((not _same(v_mode, "playing")) or _ok(v_game.get("transition"))) or _ok(v_orientationBlocked)) or (not _ok(v_game.get("extraSkill")))) or (_value(v_game.get("extraReady")) > _value(v_game.get("time")))):
		return null
	if _ok(v_castStillCooling()):
		return null
	var u_77497 = v_game
	var v_player = _read(u_77497, "player")
	var v_extraSkill = _read(u_77497, "extraSkill")
	var v_conductor = (_same(v_game.get("siege").get("role"), 1))
	var v_depth = (165 if _ok(v_conductor) else 120)
	var v_width = (260 if _ok(v_conductor) else 180)
	if ((_same(v_extraSkill.get("id"), "rampart")) and (not _ok(v_legalRampart(p_site)))):
		return v_reject("拖動技 2 在近城半場選址")
	var v_arcPower = ([1, 0.85, 0.7, 0.55, 0.4, 0.3, 0.2] if _ok(v_conductor) else [1, 0.85, 0.7, 0.55, 0.4])
	var v_arcBase = (max((60 if _ok(v_conductor) else 48), (v_ordinaryHealth() * (0.95 if _ok(v_conductor) else 0.8))) * _value(v_game.get("power")))
	var v_targets = null
	if (_same(v_extraSkill.get("id"), "surge")):
		v_targets = _filter(v_game.get("enemies"), part_useExtraSkill_77959.bind(v_player, v_depth, v_width))
	else:
		if (_same(v_extraSkill.get("id"), "arc")):
			var v_first = _reduce(v_game.get("enemies"), part_useExtraSkill_78116, null)
			v_targets = ([v_first] if _ok(v_first) else [])
			while (_ok(_length(v_targets)) and (_value(_length(v_targets)) < _value(_length(v_arcPower)))):
				var v_next = v_nearest(_at(v_targets, (-1)), _filter(v_game.get("enemies"), part_useExtraSkill_78331.bind(v_targets)), (220 if _ok(v_conductor) else 160))
				if (not _ok(v_next)):
					break
				_push(v_targets, [v_next])
	if (_ok(v_targets) and (not _ok(_length(v_targets)))):
		return v_reject(("這段城牆前方沒有敵人" if _ok((_same(v_extraSkill.get("id"), "surge"))) else "場上沒有敵人"))
	v_startCastRecovery()
	if (_same(v_extraSkill.get("id"), "rampart")):
		v_game["rampart"] = {"x": p_site.get("x"), "y": p_site.get("y"), "start": v_game.get("time"), "end": _plus(v_game.get("time"), 6), "hp": 48}
		_invoke(v_soundscape.get("play"), ["land", 2])
	else:
		if (_same(v_extraSkill.get("id"), "ward")):
			v_game["reflectWard"] = true
			v_game["wardDuration"] = (3.5 if _ok(v_conductor) else 2)
			v_player["invulnerable"] = max(v_player.get("invulnerable"), v_game.get("wardDuration"))
			v_game["wardUntil"] = _plus(v_game.get("time"), v_game.get("wardDuration"))
			v_addSparks(v_player.get("x"), v_player.get("y"), "#ffdfa0", 18, "star")
		else:
			if (_same(v_extraSkill.get("id"), "surge")):
				for u_79033 in _items(v_targets):
					var v_enemy = u_79033
					v_enemy["y"] = max(24, (_value(v_enemy.get("y")) - _value((_value((v_controlScale(v_enemy) * _value((20 if _ok(v_enemy.get("boss")) else 80)))) * (1.5 if _ok(v_conductor) else 1)))))
					if (not _same(v_enemy.get("breachStart"), null)):
						v_interruptBreach(v_enemy)
					v_sharedHit(v_enemy, 0.35, 8, v_extraSkill.get("name"))
					v_addSparks(v_enemy.get("x"), v_enemy.get("y"), "#91e7d6", 6, "shard")
				v_game["techEffect"] = {"kind": "surge", "depth": v_depth, "width": v_width, "start": v_game.get("time"), "x": v_player.get("x"), "y": v_WALL_TOP}
			else:
				if (_same(v_extraSkill.get("id"), "arc")):
					var v_points = [{"x": v_player.get("x"), "y": (_value(v_player.get("y")) - 18)}]
					for u_79500 in _items(_entries(v_targets)):
						var u_79510 = u_79500
						var v_i = _read(u_79510,0)
						var v_enemy_loc13 = _read(u_79510,1)
						_push(v_points, [{"x": v_enemy_loc13.get("x"), "y": (_value(v_enemy_loc13.get("y")) - 10)}])
						v_downEnemy(v_enemy_loc13, (1.5 * _value((0.35 if _ok(v_enemy_loc13.get("boss")) else 1))))
						v_strike(v_enemy_loc13, (_value(_read(v_arcPower, v_i)) * v_arcBase), "#dac1ff", 1, v_extraSkill.get("name"))
					v_game["techEffect"] = {"kind": "arc", "start": v_game.get("time"), "points": v_points}
				else:
					if (_same(v_extraSkill.get("id"), "frost")):
						for u_79809 in _items(v_game.get("enemies")):
							var v_enemy_loc14 = u_79809
							if ((_value(v_enemy_loc14.get("hp")) <= _value(0)) or (_value(_dist(v_player, v_enemy_loc14)) > _value((340 if _ok(v_conductor) else 250)))):
								continue
							v_enemy_loc14["rootUntil"] = max((_last if _test(v_enemy_loc14.get("rootUntil")) else 0), _plus(v_game.get("time"), (v_controlScale(v_enemy_loc14) * (3 if _ok(v_conductor) else 2))))
							v_sharedHit(v_enemy_loc14, 0.25, 2, v_extraSkill.get("name"))
							v_addSparks(v_enemy_loc14.get("x"), v_enemy_loc14.get("y"), "#a8e4ff", 6, "shard")
						v_game["frostPulse"] = v_game.get("time")
						v_game["frostOrigin"] = {"x": v_player.get("x"), "y": v_player.get("y"), "radius": (340 if _ok(v_conductor) else 250)}
	v_game["extraStarted"] = v_game.get("time")
	v_game["extraReady"] = _plus(v_game.get("time"), (_value(v_extraSkill.get("cd")) * _value(v_game.get("siege").get("skillCooldownScale"))))
	v_showNotice(v_extraSkill.get("name"))
	_invoke(v_soundscape.get("play"), ["cast", (2 if _ok((_same(v_extraSkill.get("id"), "ward"))) else 1)])
	v_refreshHud()

func part_campaign_80525(p_n):
	return _plus(_plus("火印牌命中落點附近一敵，灼燒 ", _plus(2, p_n)), " 秒。")

func part_campaign_80582(p_n):
	return _plus(_plus("打出水印牌回復 ", _plus(2, p_n)), " HP。")

func part_campaign_80632(p_n):
	return _plus(_plus("土印牌令落點附近一敵定身 ", (_plus(5, p_n) / float(5))), " 秒。")

func part_campaign_80690(p_n):
	return _plus(_plus("風印牌將落點附近一敵向裂縫推退 ", _plus(22, (5 * p_n))), " 距離。")

func part_campaign_80747(p_n):
	return _plus(_plus("打 Pair 向落點附近最多兩敵各追擊 ", _plus(6, (2 * p_n))), " 傷害。")

func part_campaign_80808(p_n):
	return _plus(_plus("三條或骷髏震碎角色周圍 ", _plus(74, (10 * p_n))), " 距離內的敵彈。")

func part_campaign_80867(p_n):
	return _plus(_plus("蛇或同花順沿瞄準直線令敵人緩速 45%，持續 ", (_plus(6, p_n) / float(5))), " 秒。")

func part_campaign_80934(p_n):
	return _plus(_plus("餘牌棄掉至少兩張火牌，向落點附近一敵射出 ", _plus(9, (3 * p_n))), " 傷害火炭。")

func part_campaign_80998(p_n):
	return _plus(_plus("走滿 180 距離儲一輪，下次出牌向近身敵人發射，傷害 ", _plus(14, (3 * p_n))), "。")

func part_campaign_81067(p_n):
	return _plus(_plus("打骷髏、四條或同花順，修城門 2 點，並替最殘的塔修 ", _plus(4, (2 * p_n))), " 耐久。")

func part_campaign_81136(p_n):
	return _plus(_plus("取得後每擊倒 100 敵，自動獲得 ", _plus(1, p_n)), " 枚本局金幣。")

func part_campaign_81196(p_n):
	return _plus(_plus("五張牌命中區附近有敵人時支付 2 HP，向最多兩敵各打 ", _plus(10, (3 * p_n))), " 傷害。HP 不足時略過。")

func part_campaign_81725(p_n, from_describe, from_index):
	return (_plus(_plus(_plus("每手最低點", _read(["火", "水", "土", "風"], from_index)), "牌加印。"), _invoke(from_describe, [p_n])) if _ok((_value(from_index) < _value(4))) else _invoke(from_describe, [p_n]))

func part_campaign_81817(from_id):
	return (not _ok(_read(v_game.get("devices").get("levels"), from_id)))

func part_campaign_81855(p_n, from_id, from_index):
	_write(v_game.get("devices").get("levels"), from_id, p_n)
	if (_value(from_index) < _value(4)):
		v_renderHand()

func part_campaign_81660(arg0, p_index):
	var u_81661 = arg0
	var v_id = _read(u_81661,0)
	var v_name = _read(u_81661,1)
	var v_describe = _read(u_81661,2)
	return {"name": v_name, "icon": _plus(20, p_index), "describe": part_campaign_81725.bind(v_describe, p_index), "available": part_campaign_81817.bind(v_id), "apply": part_campaign_81855.bind(v_id, p_index)}

func part_sealFor_82076(p_c, from_index):
	return (_same(p_c.get("element"), from_index))

func v_sealFor(p_card: Variant = null):
	if p_card.id in [52,53]:return false
	var v_index = p_card.get("element")
	if (not _ok(_read(v_game.get("devices").get("levels"), _read(_read(v_deviceDesigns, v_index), 0)))):
		return false
	return (_same(_read(_find(v_game.get("hand"), part_sealFor_82076.bind(v_index)), "id"), p_card.get("id")))

func part_recipeHint_82181(p_r, from_name):
	return _includes(p_r.get("parts"), from_name)

func part_recipeHint_82305(p_part, from_name):
	return (not _same(p_part, from_name))

func part_recipeHint_82353(p_a, from_other):
	return (_same(p_a.get("name"), from_other))

func v_recipeHint(p_name: Variant = null):
	var v_recipe = _find(v_deviceEvolutions, part_recipeHint_82181.bind(p_name))
	if ((not _ok(v_recipe)) or _ok(_has(v_game.get("devices").get("evolved"), v_recipe.get("id")))):
		return ""
	var v_other = _find(v_recipe.get("parts"), part_recipeHint_82305.bind(p_name))
	return (_plus(_plus(_plus("即時進化 · ", v_recipe.get("name")), "："), v_recipe.get("effect")) if _ok(_some(v_game.get("augments"), part_recipeHint_82353.bind(v_other))) else _plus(_plus(_plus("配搭「", v_other), "」可進化為"), v_recipe.get("name")))

func part_evolveDevices_82524(p_a):
	return p_a.get("name")

func part_evolveDevices_82630(p_p, from_active):
	return _has(from_active, p_p)

func part_evolveDevices_82578(p_r, from_active):
	return (_every(p_r.get("parts"), part_evolveDevices_82630.bind(from_active)) if _test((not _ok(_has(v_game.get("devices").get("evolved"), p_r.get("id"))))) else _last)

func v_evolveDevices():
	var v_active = Ledger.new(false, _map(v_game.get("augments"), part_evolveDevices_82524))
	var v_unlocked = _filter(v_deviceEvolutions, part_evolveDevices_82578.bind(v_active))
	for u_82652 in _items(v_unlocked):
		var v_recipe = u_82652
		_add(v_game.get("devices").get("evolved"), v_recipe.get("id"))
	return v_unlocked

func part_nearbyEnemies_82863(p_a, p_b, from_point):
	return (_dist(p_a, from_point) - _dist(p_b, from_point))

func part_nearbyEnemies_82814(p_e, from_point, from_range):
	return ((_value(_dist(p_e, from_point)) <= _value(from_range)) if _test((_value(p_e.get("hp")) > _value(0))) else _last)

func v_nearbyEnemies(p_point: Variant = null, p_range: Variant = null, p_count: Variant = null):
	return _slice(_sort(_filter(v_game.get("enemies"), part_nearbyEnemies_82814.bind(p_point, p_range)), part_nearbyEnemies_82863.bind(p_point)), 0, p_count)

func v_fireDeviceShot(p_origin: Variant = null, p_target: Variant = null, p_power: Variant = null, p_element: Variant = null, p_name: Variant = null):
	v_bolt(p_origin, p_target, p_power*Weave.scale(v_game), p_element, p_element, p_name)
	v_queueBattleSpell(p_origin, p_target, "single", p_element, (_bits(1) << _bits(p_element)), true, 28)

func part_mendBattlements_83330(p_a, p_b):
	return (_value((_value(p_a.get("hp")) / float(_value(p_a.get("maxHp"))))) - _value((_value(p_b.get("hp")) / float(_value(p_b.get("maxHp"))))))

func part_mendBattlements_83298(p_t):
	return ((_value(p_t.get("hp")) < _value(p_t.get("maxHp"))) if _test((_value(p_t.get("hp")) > _value(0))) else _last)

func v_mendBattlements(p_level: Variant = null):
	Weave.record(v_game,"戰地工箱","gate",minf(2,100-v_game.gate))
	v_game["gate"] = min(100, _plus(v_game.get("gate"), 2))
	var v_s = v_game.get("siege")
	var v_forts = (_concat(v_s.get("towers"), [v_s.get("units")]) if _ok((_same(v_s.get("role"), 3))) else v_s.get("towers"))
	var v_damaged = _read(_sort(_filter(v_forts, part_mendBattlements_83298), part_mendBattlements_83330), 0)
	if _ok(v_damaged):
		v_damaged["hp"] = min(v_damaged.get("maxHp"), _plus(_plus(v_damaged.get("hp"), 4), (2 * p_level)))
		v_addSparks(v_damaged.get("x"), (_value(v_damaged.get("y")) - 8), "#97efb8", 9, "star")

func v_triggerSeals(p_cast: Variant = null, p_cards: Variant = null):
	var v_levels = v_game.get("devices").get("levels")
	for u_83583 in _items(p_cards):
		var v_card = u_83583
		if (not _ok(v_sealFor(v_card))):
			continue
		var v_level = _read(v_levels, _read(_read(v_deviceDesigns, v_card.get("element")), 0))
		if (_same(v_card.get("element"), 1)):
			Weave.record(v_game,"潮汐水印","hp",minf(v_game.player.maxHp-v_game.player.hp,2+v_level))
			_write(v_game.get("player"), "hp", min(v_game.get("player").get("maxHp"), _plus(_plus(v_game.get("player").get("hp"), 2), v_level)))
			v_addSparks(v_game.get("player").get("x"), (_value(v_game.get("player").get("y")) - 16), "#8ee9ff", 8, "star")
			continue
		var v_e = v_nearest(p_cast.get("point"), v_game.get("enemies"), 115)
		if (not _ok(v_e)):
			continue
		if (_same(v_card.get("element"), 0)):
			var v_now = v_game.get("time")
			var v_burn = v_e.get("fusionBurn")
			v_e["fusionBurn"] = {"next": (_last if _defined(_read(v_burn, "next")) else _plus(v_now, 1)), "end": max((_last if _test(_read(v_burn, "end")) else 0), _plus(_plus(v_now, 2), v_level)), "source": "焰芯火漆", "affinity": _plus(1, v_affinityFor(0, v_e))}
		else:
			if (_same(v_card.get("element"), 2)):
				Weave.record(v_game,"鎮石印","control",1)
				v_e["rootUntil"] = max((_last if _test(v_e.get("rootUntil")) else 0), _plus(v_game.get("time"), ((v_controlScale(v_e) * _plus(5, v_level)) / float(5))))
			else:
				Weave.record(v_game,"逆風羽印","control",1)
				v_e["y"] = max(24, (_value(v_e.get("y")) - (v_controlScale(v_e) * _plus(22, (5 * v_level)))))
		v_queueBattleSpell(p_cast.get("origin"), v_e, "single", v_card.get("element"), (_bits(1) << _bits(v_card.get("element"))), true, 32)

func part_iceBookTarget_84653(p_e):
	return ((not _ok(p_e.get("part"))) if _test((_value(p_e.get("hp")) > _value(0))) else _last)

func v_iceBookTarget():
	var v_targets = _filter(v_game.get("enemies"), part_iceBookTarget_84653)
	if _ok(_length(v_targets)):
		return _read(v_targets, floori((v_runRandom() * _length(v_targets))))

func part_castIceBook_84897(p_c, from_card):
	return (_same(p_c.get("id"), from_card.get("id")))

func v_castIceBook(p_cards: Variant = null):
	if v_game.get("kept") or (not _ok(v_game.get("siege").get("ice"))):
		return null
	var v_order = [0]
	for u_84829 in _items(v_game.get("hand")):
		var v_card = u_84829
		if ((not _same(v_card.get("element"), 1)) or _ok(_some(p_cards, part_castIceBook_84897.bind(v_card)))):
			continue
		var v_target = v_iceBookTarget()
		if (not _ok(v_target)):
			break
		var v_start = _plus(v_game.get("time"), (0.048 * v_order[0]))
		_push(_ensure(v_game, "icicles", []), [{"target": v_target, "start": v_start, "at": _plus(v_start, 0.24), "side": (1 if _ok(_mod(_advance(v_order, 1, false), 2)) else (-1))}])

func part_tickIceBook_85199(p_s):
	if (_value(p_s.get("target").get("hp")) <= _value(0)):
		p_s["target"] = v_iceBookTarget()
	if (not _ok(p_s.get("target"))):
		return false
	if (_value(v_game.get("time")) < _value(p_s.get("at"))):
		return true
	var v_e = p_s.get("target")
	v_markImpact(v_e, 2)
	_write(v_e.get("contact"), "ice", true)
	_write(v_e.get("contact"), "dir", atan2(99, ((-32) * _value(p_s.get("side")))))
	v_strike(v_e, (v_iceBookDamage * Weave.scale(v_game) * _plus(1, v_affinityFor(1, v_e))), _read(v_elements, 1).get("light"), 0, "冰之書")
	_invoke(v_soundscape.get("play"), ["shard", 1])
	return false

func v_tickIceBook():
	if (not _ok(_length(v_game.get("icicles")))):
		return null
	v_game["icicles"] = _filter(v_game.get("icicles"), part_tickIceBook_85199)

func part_triggerHandDevices_85799(p_a, p_b, from_p):
	return (_dist(from_p, p_a) - _dist(from_p, p_b))

func part_triggerHandDevices_85772(p_b, from_p):
	return (_value(_dist(from_p, p_b)) <= _value(94))

func part_triggerHandDevices_86477(p_b, from_p, from_radius):
	if (_value(_dist(from_p, p_b)) > _value(_plus(from_radius, p_b.get("r")))):
		return true
	v_addSparks(p_b.get("x"), p_b.get("y"), "#eace87", 4, "shard")
	return false

func part_triggerHandDevices_87190(p_used, from_c):
	return (_same(p_used.get("id"), from_c.get("id")))

func part_triggerHandDevices_87158(p_c, from_cards):
	return ((not _ok(_some(from_cards, part_triggerHandDevices_87190.bind(p_c)))) if _test((_same(p_c.get("element"), 0))) else _last)

func v_triggerHandDevices(p_cast: Variant = null, p_type: Variant = null, p_cards: Variant = null):
	var v_d = v_game.get("devices")
	var v_lv = v_d.get("levels")
	var v_p = v_game.get("player")
	if ((_ok(v_lv.get("spring")) and (_same(v_p.get("mana"), v_p.get("maxMana")))) and (_value(_length(p_cards)) >= _value(3))):
		var v_bullet = _read(_sort(_filter(v_game.get("bullets"), part_triggerHandDevices_85772.bind(v_p)), part_triggerHandDevices_85799.bind(v_p)), 0)
		if _ok(v_bullet):
			Weave.record(v_game,"魔力泉源","control",1)
			_splice(v_game.get("bullets"), _indexOf(v_game.get("bullets"), v_bullet), 1)
			v_addSparks(v_bullet.get("x"), v_bullet.get("y"), "#90e1ff", 7, "star")
	if (_ok(v_lv.get("lens")) and (_value(_dist(v_p, p_cast.get("point"))) >= _value(300))):
		var v_e = v_nearest(p_cast.get("point"), v_game.get("enemies"), 90)
		if _ok(v_e):
			if v_e.shot<v_controlScale(v_e) or v_e.get("aimAngle")!=null:Weave.record(v_game,"擴域符","control",1)
			v_e["shot"] = max(v_e.get("shot"), v_controlScale(v_e))
			v_e["aimAngle"] = null
			v_addSparks(v_e.get("x"), v_e.get("y"), "#c4a1ef", 6, "star")
	v_castIceBook(p_cards)
	v_triggerSeals(p_cast, p_cards)
	if (_ok(v_lv.get("twin")) and (_same(p_type, "pair"))):
		for u_86251 in _items(v_nearbyEnemies(p_cast.get("point"), 125, 2)):
			var v_e_loc5 = u_86251
			v_fireDeviceShot(p_cast.get("point"), v_e_loc5, _plus(6, (2 * _value(v_lv.get("twin")))), 1, "雙星引線")
	if (_ok(v_lv.get("rings")) and ((_same(p_type, "triple")) or (_same(p_type, "house")))):
		var v_radius = _plus(74, (10 * _value(v_lv.get("rings"))))
		var removed=v_game.bullets.size()
		v_game["bullets"] = _filter(v_game.get("bullets"), part_triggerHandDevices_86477.bind(v_p, v_radius))
		if removed>v_game.bullets.size():Weave.record(v_game,"三環消矢","control",removed-v_game.bullets.size())
		v_queueBattleSpell(v_p, v_p, "pair", 2, 4, true, v_radius)
	if (_ok(v_lv.get("ruler")) and ((_same(p_type, "straight")) or (_same(p_type, "royal")))):
		var v_line = _combine([p_cast, {"spell": v_spells.get("straight"), "size": 38}])
		for u_86766 in _items(v_game.get("enemies")):
			var v_e_loc8 = u_86766
			if ((_value(v_e_loc8.get("hp")) > _value(0)) and _ok(v_spellOverlaps(v_line, v_e_loc8))):
				if (not _ok(v_airborne(v_e_loc8))):
					Weave.record(v_game,"蛇紋鐵尺","control",1)
					v_e_loc8["mineSlowUntil"] = max((_last if _test(v_e_loc8.get("mineSlowUntil")) else 0), _plus(v_game.get("time"), (_value(_plus(6, v_lv.get("ruler"))) / float(5))))
				if _ok(_has(v_d.get("evolved"), "glacier")):
					v_e_loc8["rootUntil"] = max((_last if _test(v_e_loc8.get("rootUntil")) else 0), _plus(v_game.get("time"), (0.8 * v_controlScale(v_e_loc8))))
				v_addSparks(v_e_loc8.get("x"), v_e_loc8.get("y"), ("#b1f2ff" if _ok(_has(v_d.get("evolved"), "glacier")) else "#d6b27d"), 4, "shard")
	if not v_game.get("kept") and (_ok(v_lv.get("bellows")) and (_value(_length(_filter(v_game.get("hand"), part_triggerHandDevices_87158.bind(p_cards)))) >= _value(2))):
		var v_e_loc9 = v_nearest(p_cast.get("point"), v_game.get("enemies"), 125)
		if _ok(v_e_loc9):
			var v_power = _plus(9, (3 * _value(v_lv.get("bellows"))))
			v_fireDeviceShot(v_p, v_e_loc9, v_power, 0, "棄火風箱")
			if _ok(_has(v_d.get("evolved"), "meteor")):
				v_queueBattleSpell(v_e_loc9, v_e_loc9, "pair", 0, 5, true, 64)
				for u_87455 in _items(v_game.get("enemies")):
					var v_other = u_87455
					if (((not _same(v_other, v_e_loc9)) and (_value(v_other.get("hp")) > _value(0))) and (_value(_dist(v_e_loc9, v_other)) <= _value(64))):
						v_strike(v_other, ((v_power * 0.5) * _plus(1, v_maskAffinity(5, v_other))), "#ffc690", 0, "熔爐流星")
	if (_ok(v_lv.get("wheel")) and (_value(v_d.get("travel")) >= _value(180))):
		var v_orbit = _has(v_d.get("evolved"), "orbit")
		var v_targets = v_nearbyEnemies(v_p, (300 if _ok(v_orbit) else 220), (3 if _ok(v_orbit) else 1))
		if _ok(_length(v_targets)):
			v_d["travel"] = 0
		for u_87800 in _items(v_targets):
			var v_e_loc14 = u_87800
			v_fireDeviceShot(v_p, v_e_loc14, _plus(14, (3 * _value(v_lv.get("wheel")))), 3, ("巡天星環" if _ok(v_orbit) else "城巡飛輪"))
	if (_ok(v_lv.get("toolkit")) and (_ok(_includes(["house", "four", "royal"], p_type)) or ((_same(p_type, "pair")) and _ok(_has(v_d.get("evolved"), "bastion"))))):
		v_mendBattlements(v_lv.get("toolkit"))
	if ((_ok(v_lv.get("prism")) and (_same(_length(p_cards), 5))) and (_value(v_p.get("hp")) > _value(2))):
		var v_targets_loc15 = v_nearbyEnemies(p_cast.get("point"), 125, 2)
		if _ok(_length(v_targets_loc15)):
			_change(v_p, "hp", "-=", 2)
		for u_88154 in _items(v_targets_loc15):
			var v_e_loc16 = u_88154
			v_fireDeviceShot(v_p, v_e_loc16, _plus(10, (3 * _value(v_lv.get("prism")))), 0, "透支稜鏡")

func v_terrainX(p_x: Variant = null, p_extra: Variant = null):
	if p_extra == null: p_extra = (_last if _test(_read(v_terrainLayout, "extra")) else 0)
	if (_value(p_x) < _value(540)):
		return (p_x - (p_extra * clamp(((540 - p_x) / float(260)), 0, 1)))
	if (_value(p_x) > _value(740)):
		return _plus(p_x, (p_extra * clamp(((p_x - 740) / float(260)), 0, 1)))
	return p_x

func v_mapChapter():
	return floori((_value(v_game.get("wave")) / float(10)))

func v_terrainLane(chapter:int,y:float,pad:float):
	# This runs for every ground unit on every simulation step. Read the
	# immutable profile directly and keep the interpolation at double precision.
	var rows:Array=v_floorProfiles[chapter]
	var i=1
	while i<rows.size()-1 and y>rows[i][0]:i+=1
	var a:Array=rows[i-1]
	var b:Array=rows[i]
	var fraction=clampf((y-a[0])/(b[0]-a[0]),0.,1.)
	var lo:float=v_terrainX(a[1]+(b[1]-a[1])*fraction)+pad
	var hi:float=v_terrainX(a[2]+(b[2]-a[2])*fraction)-pad
	if chapter==4 and y<238.:
		var crystal=maxf(0.,1.-(y-196.)/42.)*(36.+pad)
		lo=maxf(lo,v_LEFT+100.+crystal)
		hi=minf(hi,v_RIGHT-100.-crystal)
	return {"lo":lo,"hi":hi}

func v_footRadius(e:Dictionary)->int:
	return ceili(e.radius*part_campaign_1674(e)*1.18)

func v_groundStart(e:Dictionary):
	var chapter=v_mapChapter()
	return v_floorProfiles[chapter][0][0]+(0 if chapter<3 else ceili(v_footRadius(e)*.42))

func v_avoidRidge(p_e: Variant = null, p_x: Variant = null, p_lo: Variant = null, p_hi: Variant = null):
	if ((not _same(v_mapChapter(), 0)) or (_value(p_e.get("y")) > _value(172))):
		return p_x
	var v_pad = v_footRadius(p_e)
	var v_centre = v_terrainX(767)
	var v_width = min(1, (_value((172 - _value(p_e.get("y")))) / float(31)), (_value(_plus(p_e.get("y"), 8)) / float(81)))
	var v_left = (v_centre - (_plus((v_centre - v_terrainX(691)), v_pad) * v_width))
	var v_right = _plus(v_centre, (_plus((v_terrainX(837) - v_centre), v_pad) * v_width))
	if ((_value(p_x) <= _value(v_left)) or (_value(p_x) >= _value(v_right))):
		return p_x
	if ((_value(v_left) < _value(p_lo)) and (_value(v_right) > _value(p_hi))):
		return p_lo
	return (v_left if _ok((_last if _test((_value(v_right) > _value(p_hi))) else ((_value(p_x) < _value(v_centre)) if _test((_value(v_left) >= _value(p_lo))) else _last))) else v_right)

func v_inGateMouth(p_x: Variant = null):
	return (_value(abs((p_x - (v_W / float(2))))) <= _value(v_gateHalfWidth))

func v_enemyFront(p_e: Variant = null):
	var v_fence = ((not _ok(v_airborne(p_e))) if _test((_value(v_game.get("siege").get("fence")) > _value(0))) else _last)
	return ((v_WALL_TOP - (47 if _ok(v_fence) else 21)) - ceili((0.75 * v_footRadius(p_e))))

func v_contactFort(p_e: Variant = null):
	var v_s = v_game.get("siege")
	if ((_value(v_s.get("fence")) > _value(0)) and (not _ok(v_airborne(p_e)))):
		return v_nearestFort(p_e, _plus(p_e.get("radius"), 30))
	if ((not _ok(_length(v_s.get("towers")))) and (not ((_same(v_s.get("role"), 3)) and _ok(_length(v_s.get("units")))))):
		return null
	var v_foot = _plus(p_e.get("y"), ceili((0.75 * v_footRadius(p_e))))
	var v_point = {"skin": p_e.get("skin"), "fallState": p_e.get("fallState"), "x": p_e.get("x"), "y": _plus(v_foot, 12)}
	return v_nearestFort(v_point, _plus(p_e.get("radius"), 30))

func v_marchToGate(p_e: Variant = null, p_dt: Variant = null, p_front: Variant = null, p_blocked: Variant = null):
	if ((((((_ok(p_blocked) or _ok(p_e.get("part"))) or (_value(p_e.get("rootUntil")) > _value(v_game.get("time")))) or (_value(p_e.get("y")) < _value((p_front - 0.01)))) or (not _same(p_e.get("fuse"), null))) or (not _same(p_e.get("breachStart"), null))) or _ok(v_contactFort(p_e))):
		return null
	if (_same(p_e.get("gateSlot"), null)):
		if _ok(v_inGateMouth(p_e.get("x"))):
			return null
		p_e["gateSlot"] = _plus((v_W / float(2)), (_value(sign((_value(p_e.get("x")) - (v_W / float(2))))) * _value(_plus(21, (17 * _value(sin(p_e.get("phase"))))))))
	var v_dx = clamp((_value(p_e.get("gateSlot")) - _value(p_e.get("x"))), (_value((-p_e.get("speed"))) * p_dt), (_value(p_e.get("speed")) * p_dt))
	if (not _ok(v_dx)):
		return null
	if (not _ok(v_inGateMouth(p_e.get("x")))):
		p_e["siegeTime"] = null
		p_e["siegingGate"] = false
	_change(p_e, "x", "+=", v_dx)
	p_e["stride"] = _plus((_last if _defined(p_e.get("stride")) else p_e.get("phase")), (abs(v_dx) / float(_value((_value(p_e.get("radius")) * 2)))))

func part_pathBands_93579(p_x, from_reach):
	return (sin(((v_TAU * p_x) / float(from_reach))) * 65)

func v_pathBands(p_g: Variant = null):
	if _ok(p_g.get("bands")):
		return p_g.get("bands")
	var u_93221 = p_g
	var v_spell = _read(u_93221, "spell")
	var v_reach = _read(u_93221, "reach")
	var v_size = _read(u_93221, "size")
	var v_bands = []
	if (_same(v_spell, v_spells.get("four"))):
		for u_93294 in _items(_entries(v_sweepDistances)):
			var u_93304 = u_93294
			var v_i = _read(u_93304,0)
			var v_x = _read(u_93304,1)
			_push(v_bands, [{"x": (v_x - 24), "y": 0, "angle": 0, "length": 48, "width": (v_size * (2.1 - (0.4 * v_i)))}])
	else:
		if (_same(v_spell, v_spells.get("triple"))):
			for u_93446 in _items(v_lanes):
				var v_angle = u_93446
				_push(v_bands, [{"x": 0, "y": 0, "angle": v_angle, "length": v_reach, "width": v_size}])
		else:
			if (_same(v_spell, v_spells.get("straight"))):
				var v_bend = part_pathBands_93579.bind(v_reach)
				var v_i_loc8 = 0
				while (_value(v_i_loc8) < _value(v_snakeSteps)):
					var v_x_loc9 = ((v_i_loc8 * v_reach) / float(v_snakeSteps))
					var v_dx = (v_reach / float(v_snakeSteps))
					var v_y = _invoke(v_bend, [v_x_loc9])
					var v_dy = (_invoke(v_bend, [_plus(v_x_loc9, v_dx)]) - v_y)
					_push(v_bands, [{"x": v_x_loc9, "y": v_y, "angle": atan2(v_dy, v_dx), "length": Vector2(v_dx, v_dy).length(), "width": v_size}])
					v_i_loc8 += 1
			else:
				_push(v_bands, [{"x": 0, "y": 0, "angle": 0, "length": v_reach, "width": v_size}])
	p_g["bands"] = v_bands
	return v_bands

func v_pathAngle(p_g: Variant = null):
	return (((-PI) / float(2)) if _ok((_same(p_g.get("spell"), v_spells.get("four")))) else p_g.get("angle"))

func part_pathTouches_94199(p_b, p_i, from_g, from_e, from_stage, from_x, from_y):
	if ((not _same(from_stage, null)) and (not _same(p_i, from_stage))):
		return false
	var v_cos = cos(p_b.get("angle"))
	var v_sin = sin(p_b.get("angle"))
	var v_u = _plus((_value((from_x - _value(p_b.get("x")))) * v_cos), (_value((from_y - _value(p_b.get("y")))) * v_sin))
	var v_v = (_value((_value((from_y - _value(p_b.get("y")))) * v_cos)) - _value((_value((from_x - _value(p_b.get("x")))) * v_sin)))
	var v_end = (p_b.get("width") if _ok((_same(from_g.get("spell"), v_spells.get("straight")))) else 0)
	return (_last if _test((_value(Vector2(max(0, (-v_u), (v_u - _length(p_b))), max(0, (abs(v_v) - _value(p_b.get("width"))))).length()) <= _value((_last if _test(from_e.get("radius")) else 0)))) else ((_value(Vector2(max(0, (-v_u), (v_u - _length(p_b))), v_v).length()) <= _value(_plus(v_end, (_last if _test(from_e.get("radius")) else 0)))) if _test((_value(v_end) > _value(0))) else _last))

func v_pathTouches(p_g: Variant = null, p_e: Variant = null, p_stage: Variant = null):
	var v_a = v_pathAngle(p_g)
	var v_dx = (_value(p_e.get("x")) - _value(p_g.get("origin").get("x")))
	var v_dy = (_value(p_e.get("y")) - _value(p_g.get("origin").get("y")))
	var v_x = _plus((v_dx * cos(v_a)), (v_dy * sin(v_a)))
	var v_y = ((v_dy * cos(v_a)) - (v_dx * sin(v_a)))
	return _some(v_pathBands(p_g), part_pathTouches_94199.bind(p_g, p_e, p_stage, v_x, v_y))

func part_snakeBounce_94780(p_t, from_e):
	return ((_value(p_t.get("hp")) > _value(0)) if _test((not _same(p_t, from_e))) else _last)

func v_snakeBounce(p_cast: Variant = null, p_e: Variant = null, p_damage: Variant = null):
	if ((not _same(p_cast.get("spell"), v_spells.get("straight"))) or _ok(p_cast.get("bounced"))):
		return null
	var v_other = v_nearest(p_e, _filter(v_game.get("enemies"), part_snakeBounce_94780.bind(p_e)), 115)
	if (not _ok(v_other)):
		return null
	p_cast["bounced"] = true
	var v_mask = (_last if _test(p_cast.get("elementMask")) else (_bits(1) << _bits(p_cast.get("element"))))
	_push(v_game.get("siege").get("shots"), [{"from": {"x": p_e.get("x"), "y": p_e.get("y")}, "to": v_other, "mask": v_mask, "art": p_cast.get("element"), "start": v_game.get("time"), "flight": 0.12, "scale": 0.6}])
	v_registerContact(v_other, v_mask, true)
	if (_same(v_other.get("contact").get("dir"), null)):
		_write(v_other.get("contact"), "dir", atan2((_value(v_other.get("y")) - _value(p_e.get("y"))), (_value(v_other.get("x")) - _value(p_e.get("x")))))
		_write(v_other.get("contact"), "travel", 0.12)
		_write(v_other.get("contact"), "seed", p_cast.get("fxSeed"))
	v_strike(v_other, (p_damage * 0.35), _read(v_elements, p_cast.get("element")).get("light"), 0, "蛇尾追擊")

func v_markImpact(p_e: Variant = null, p_mask: Variant = null):
	if (not _same(_read(p_e.get("contact"), "start"), v_game.get("time"))):
		_invoke(v_soundscape.get("play"), [_plus("element", p_mask)])
	v_registerContact(p_e, p_mask)

func v_baseEffect(p_e: Variant = null, p_element: Variant = null, p_strength: Variant = null):
	if p_strength == null: p_strength = 1
	if (_value(p_e.get("hp")) <= _value(0)):
		return null
	var v_t = v_game.get("time")
	var v_control = (v_controlScale(p_e) * _value((0.35 if _ok(p_e.get("boss")) else 1)))
	var v_boosted = (_value(v_elementResonance(p_element)) >= _value(2))
	v_markImpact(p_e, (_bits(1) << _bits(p_element)))
	if ((_same(p_element, 0)) and (not _ok(p_e.get("ember")))):
		p_e["ember"] = {"at": _plus(v_t, 0.45), "damage": (((10 if _ok(v_boosted) else 6) * p_strength) * _plus(1, v_affinityFor(0, p_e)))}
	if ((_same(p_element, 1)) and (not _ok(v_airborne(p_e)))):
		p_e["chillUntil"] = _plus(v_t, (1.4 * v_control))
		p_e["chill"] = (1 - ((0.36 if _ok(v_boosted) else 0.25) * v_control))
	if (_same(p_element, 2)):
		p_e["crackUntil"] = _plus(v_t, 1.8)
		p_e["fracture"] = (1.22 if _ok(v_boosted) else 1.14)
	if (_same(p_element, 3)):
		p_e["y"] = max(24, (_value(p_e.get("y")) - ((32 if _ok(v_boosted) else 20) * v_control)))

func v_registerContact(p_target: Variant = null, p_mask: Variant = null, p_weak: Variant = null, p_weather: Variant = null, p_hostileShot: Variant = null):
	if p_weak == null: p_weak = false
	if p_weather == null: p_weather = null
	if p_hostileShot == null: p_hostileShot = false
	if (not _ok(_read(v_spellMaterials, p_mask))):
		return null
	var v_list = _ensure(v_game.get("siege"), "contacts", [])
	var v_time = v_game.get("time")
	var v_old = p_target.get("contact")
	if ((((_ok(v_old) and (_same(v_old.get("mask"), p_mask))) and (_same(v_old.get("weather"), p_weather))) and (_same((not _ok((not _ok(v_old.get("hostileShot"))))), p_hostileShot))) and (_value((v_time - _value(v_old.get("start")))) < _value(0.49))):
		v_old["pulse"] = v_time
		if (not _ok(p_weak)):
			v_old["weak"] = false
		return null
	var v_contact = {"mask": p_mask, "target": p_target, "weak": p_weak, "weather": p_weather, "hostileShot": p_hostileShot, "start": v_time, "pulse": v_time}
	p_target["contact"] = v_contact
	_push(v_list, [v_contact])

func v_campaignSkin(p_base: Variant = null, p_elite: Variant = null, p_ranged: Variant = null):
	var v_w = _plus(v_game.get("wave"), 1)
	var v_i = v_game.get("spawned")
	if ((_same(p_base, 5)) and (_value(v_w) >= _value(30))):
		return (12 if _ok((_same(v_w, 30))) else 13)
	if _ok(p_elite):
		return p_base
	if (_value(v_w) >= _value(21)):
		if (_same(_mod(v_i, 24), 18)):
			return 9
		return _read([10, 11, 6, 8, 7, 1, 2, 0], _mod(_plus(v_i, v_game.get("wave")), 8))
	if _ok(p_ranged):
		return p_base
	if ((_value(v_w) >= _value(9)) and (_same(_mod(v_i, 13), 8))):
		return 8
	if ((_value(v_w) >= _value(6)) and (_same(_mod(v_i, 9), 3))):
		return 7
	if ((_value(v_w) >= _value(3)) and (_same(_mod(v_i, 8), 2))):
		return 6
	return p_base

func part_spawnBatch_98784(p_e):
	return ((not _ok(p_e.get("fuse"))) if _test(((not _ok(p_e.get("prayer"))) if _test((_value(p_e.get("y")) < _value((v_WALL_TOP - 160)))) else _last)) else _last)

func v_spawnBatch():
	if (_value(v_game.get("wave")) >= _value(40)):
		return v_frontierBatch()
	var v_opening = ((_same(v_game.get("spawned"), 0)) if _test((_value(v_game.get("wave")) >= _value(20))) else _last)
	if _ok(v_opening):
		var v_gap = _range_random(0.39, 0.61)
		var v_lanes = [_range_random(0.055, 0.11), _range_random(0.23, (v_gap - 0.15)), _range_random(_plus(v_gap, 0.15), 0.77), _range_random(0.89, 0.945)]
		v_shuffle(v_lanes)
		for u_98291 in _items(v_lanes):
			var v_lane = u_98291
			v_spawnEnemy(_plus(v_LEFT, ((v_RIGHT - v_LEFT) * v_lane)))
	else:
		if ((((_value(v_game.get("wave")) >= _value(10)) and (_value(v_game.get("wave")) < _value(20))) and (_same(_mod(v_game.get("spawned"), 6), 0))) and (not _ok(v_isRangedWave()))):
			v_spawnEnemy((_plus(v_LEFT, 65) if _ok((_same(_mod(v_game.get("spawned"), 12), 0))) else (v_RIGHT - 65)))
		else:
			v_spawnEnemy()
	var v_clearLane = (_every(v_game.get("enemies"), part_spawnBatch_98784) if _test(((not _same(_read(v_waves, v_game.get("wave")).get("kind"), "boss")) if _test(((not _ok(_length(v_game.get("volley")))) if _test(((not _ok(_length(v_game.get("mortars")))) if _test(((not _ok(_length(v_game.get("bullets")))) if _test(((_value(_length(v_game.get("enemies"))) <= _value(4)) if _test((_value(v_game.get("wave")) >= _value(20))) else _last)) else _last)) else _last)) else _last)) else _last)) else _last)
	v_game["nextSpawn"] = _plus(v_game.get("time"), (2.4 if _ok(((_value(v_game.get("spawned")) < _value(3)) if _test((_same(v_game.get("wave"), 0))) else _last)) else (_value(_read(v_waves, v_game.get("wave")).get("delay")) * (0.8 if _ok(v_clearLane) else 1))))

func v_enemyPower(p_e: Variant = null, p_cast: Variant = null):
	if ((not _same(p_e.get("skin"), 6)) or _ok(p_e.get("broken"))):
		return 1
	if _ok(_read(p_cast.get("weights"), 2)):
		p_e["broken"] = true
		return 1
	return (1 if _ok((_value(abs((_value(p_cast.get("origin").get("x")) - _value(p_e.get("x"))))) > _value(abs((_value(p_cast.get("origin").get("y")) - _value(p_e.get("y"))))))) else 0.45)

func v_siegeBehavior(p_e: Variant = null, p_blind: Variant = null, p_barrier: Variant = null, p_dt: Variant = null):
	var v_t = v_game.get("time")
	if (_same(p_e.get("skin"), 8)):
		if (_ok(p_e.get("prayer")) and ((_ok(p_blind) or (_value(p_e.get("rootUntil")) > _value(v_t))) or (_value((_value(p_e.get("prayer").get("hp")) - _value(p_e.get("hp")))) >= _value((_value(p_e.get("maxHp")) * 0.12))))):
			p_e["prayer"] = null
			p_e["nextPrayer"] = _plus(v_t, 4)
			_invoke(v_soundscape.get("play"), ["shard"])
		if ((((not _ok(p_blind)) and (not (_value(p_e.get("rootUntil")) > _value(v_t)))) and (not _ok(p_e.get("prayer")))) and (_value((_last if _defined(p_e.get("nextPrayer")) else 0)) <= _value(v_t))):
			_invoke(v_soundscape.get("creature"), [p_e, "charge"])
			p_e["prayer"] = {"end": _plus(v_t, 1.6), "hp": p_e.get("hp")}
		if (_ok(p_e.get("prayer")) and (_value(v_t) >= _value(p_e.get("prayer").get("end")))):
			_invoke(v_soundscape.get("play"), ["block"])
			for u_99584 in _items(v_game.get("enemies")):
				var v_ally = u_99584
				if (((not _same(v_ally, p_e)) and (_value(v_ally.get("hp")) > _value(0))) and (_value(_dist(v_ally, p_e)) < _value(145))):
					v_ally["shield"] = max((_last if _test(v_ally.get("shield")) else 0), roundi((_value(v_ally.get("maxHp")) * 0.16)))
			p_e["prayer"] = null
			p_e["nextPrayer"] = _plus(v_t, 5)
	if (((_same(p_e.get("skin"), 10)) and (not (_value(p_e.get("rootUntil")) > _value(v_t)))) and (not _ok(p_blind))):
		if (not _ok(p_e.get("dashAt"))):
			p_e["dashAt"] = _plus(v_t, 2)
		if ((_value(v_t) >= _value(p_e.get("dashAt"))) and (_value(v_t) < _value(_plus(p_e.get("dashAt"), 0.48)))):
			p_e["y"] = min(p_barrier, _plus(p_e.get("y"), (90 * p_dt)))
			p_e["x"] = clamp(_plus(p_e.get("x"), (_value((_value(sign(((v_W / float(2)) - _value(p_e.get("x"))))) * p_dt)) * 85)), _plus(v_LEFT, 14), (v_RIGHT - 14))
	if (not _same(p_e.get("skin"), 9)):
		return false
	if ((_ok(p_blind) or (_value(p_e.get("rootUntil")) > _value(v_t))) or ((not _ok(v_contactFort(p_e))) and ((_value(p_e.get("y")) < _value((p_barrier - 12))) or (not _ok(v_inGateMouth(p_e.get("x"))))))):
		p_e["fuse"] = null
		return true
	if (_same(p_e.get("fuse"), null)):
		p_e["fuse"] = _plus(v_t, 1.8)
		_invoke(v_soundscape.get("play"), ["warning"])
		_invoke(v_soundscape.get("creature"), [p_e, "charge"])
	if (_value(v_t) >= _value(p_e.get("fuse"))):
		var v_fort = v_nearestFort(p_e, 85)
		if _ok(v_fort):
			v_damageFort(v_fort, 12)
		else:
			v_gateHit(9, p_e)
		v_queueBattleSpell(p_e, p_e, "pair", 0, 1, false, 83)
		_invoke(v_soundscape.get("creature"), [p_e, "death"])
		p_e["hp"] = 0
		v_rememberFall("enemy", p_e)
	return true

func v_bossPattern(p_e: Variant = null):
	return (v_splitFan if _ok((_value(p_e.get("hp")) < _value((_value(p_e.get("maxHp")) * 0.5)))) else v_bossFan)

# One scheduled lob replaces the normal volley. The same mortar queue drives
# the warning, flight, interception and map-wide dispel, including saved runs.
func lock_target(e):
	e.gateShot=false
	if e.skin in [1,7,11] and v_game.wave>=4 and not e.get("boss") and not e.get("pack") and e.y<v_WALL_TOP-115 and v_game.time>=v_game.get("nextSiegeLob",0.) and not v_nearestFort(e,250):
		e.gateShot=true
		v_game.nextSiegeLob=v_game.time+maxf(4.8,9.-v_game.wave*.07)
		return atan2(v_WALL_TOP-8.-e.y,v_W*.5-e.x)
	return v_enemyAim(e)

func v_planVolley(p_e: Variant = null, p_angle: Variant = null):
	if p_e.get("gateShot"):
		p_e.gateShot=false
		p_e.releaseBearing=atan2(v_WALL_TOP-p_e.y,v_W*.5-p_e.x)
		v_game.mortars.append({"gate":true,"source":p_e,"origin":{"x":p_e.x,"y":p_e.y},"start":v_game.time,"delay":.62,"x":v_W*.5,"y":v_WALL_TOP-8.,"damage":3+int(v_game.wave/20),"r":42.,"element":p_e.element})
		v_sounds.append(["siege_lob",clampf((p_e.x-640.)/512.,-1.,1.)])
		return []
	if ((_same(p_e.get("skin"), 7)) or (_same(p_e.get("skin"), 13))):
		var v_n = (2 if _ok((_same(p_e.get("skin"), 7))) else (4 if _ok((_value(p_e.get("hp")) < _value((_value(p_e.get("maxHp")) * 0.5)))) else 3))
		var v_i = 0
		while (_value(v_i) < _value(v_n)):
			_push(v_game.get("mortars"), [{"source": p_e, "origin": {"x": p_e.get("x"), "y": p_e.get("y")}, "start": v_game.get("time"), "delay": (0.26 * v_i), "x": clamp(_plus(v_game.get("player").get("x"), ((((-1) if _ok(_mod(v_i, 2)) else 1) * ceili((v_i / float(2)))) * 85)), v_LEFT, v_RIGHT), "y": v_game.get("player").get("y"), "damage": (16 if _ok(p_e.get("boss")) else 9), "r": (39 if _ok(p_e.get("boss")) else 32), "element": p_e.get("element")}])
			v_i += 1
		if (_same(p_e.get("skin"), 7)):
			return []
	if (((_same(p_e.get("skin"), 11)) or (_same(p_e.get("skin"), 12))) or (((_value(v_game.get("wave")) >= _value(30)) and (not _ok(p_e.get("pack")))) and (_same(p_e.get("skin"), 1)))):
		var v_count = (2 if _ok((_same(p_e.get("skin"), 11))) else 1)
		var v_i_loc3 = 1
		while (_value(v_i_loc3) <= _value(v_count)):
			_push(v_game.get("volley"), [{"e": p_e, "angle": p_angle, "due": _plus(v_game.get("time"), (v_i_loc3 * 0.29))}])
			v_i_loc3 += 1
	return volley_offsets(p_e)

# Preview and firing read exactly the same locked pattern. No scheduling on read.
func volley_offsets(p_e):
	if p_e.skin==7 or p_e.get("gateShot"):return []
	if _ok(p_e.get("boss")):
		return (_last if _test(p_e.get("lockedFan")) else v_bossPattern(p_e))
	if ((_ok(p_e.get("captain")) or _ok(p_e.get("rare"))) or (((_value(v_game.get("wave")) >= _value(4)) and (not _ok(p_e.get("pack")))) and (_same(p_e.get("skin"), 1)))):
		return v_archerFan
	return [0]

func part_updateVolleys_101844(p_v):
	return ((_value(p_v.get("e").get("hp")) > _value(0)) if _test((_value(p_v.get("due")) > _value(v_game.get("time")))) else _last)

func part_updateVolleys_101912(p_b):
	if (_value(v_game.get("time")) < _value(_plus(_plus(p_b.get("start"), p_b.get("delay")), 1.08))):
		return true
	_invoke(v_soundscape.get("play"), ["land", p_b.get("element")])
	_invoke(v_soundscape.get("play"), [("splash" if _ok((_same(p_b.get("element"), 1))) else "collapse")])
	_write(v_queueBattleSpell(p_b, p_b, "pair", p_b.get("element"), (_bits(1) << _bits(p_b.get("element"))), false, p_b.get("r")), "hostileShot", true)
	var v_fort = v_nearestFort(p_b, p_b.get("r"))
	if p_b.get("gate") and not v_fort:
		v_gateHit(p_b.damage,p_b)
		return false
	if _ok(v_fort):
		v_shotEnd(v_fort, p_b.get("element"), (_value(p_b.get("x")) - _value(p_b.get("origin").get("x"))), (_value(p_b.get("y")) - _value(p_b.get("origin").get("y"))), 84)
		v_registerContact(v_fort, (_bits(1) << _bits(p_b.get("element"))), false, null, true)
		v_damageFort(v_fort, p_b.get("damage"))
	else:
		for u_102354 in _items(([v_game.get("player")] + _items(v_game.get("siege").get("clones")))):
			var v_actor = u_102354
			if (_value(_dist(p_b, v_actor)) < _value(_plus(p_b.get("r"), 12))):
				v_shotEnd(v_actor, p_b.get("element"), (_value(p_b.get("x")) - _value(p_b.get("origin").get("x"))), (_value(p_b.get("y")) - _value(p_b.get("origin").get("y"))), 84)
				if _ok(v_hurtActor(v_actor, p_b.get("damage"), p_b.get("source"))):
					v_registerContact(v_actor, (_bits(1) << _bits(p_b.get("element"))), false, null, true)
	return false

func followup_offsets(e):
	if not e.get("boss"):return [0.]
	return [-.39,-.26,-.13,.13,.26,.39] if e.hp<e.maxHp*.5 else [-.22,-.08,.08,.22]

func v_updateVolleys():
	for u_101589 in _items(v_game.get("volley")):
		var v_v = u_101589
		if ((((_value(v_v.get("due")) > _value(v_game.get("time"))) or (_value(v_v.get("e").get("hp")) <= _value(0))) or _ok(v_blinded(v_v.get("e")))) or _ok(v_stunned(v_v.get("e")))):
			continue
		v_attack(v_v.e,v_v.angle,followup_offsets(v_v.e))
	v_game["volley"] = _filter(v_game.get("volley"), part_updateVolleys_101844)
	v_game["mortars"] = _filter(v_game.get("mortars"), part_updateVolleys_101912)

func v_enterChapter():
	v_wallAim = null
	v_game["transition"] = {"elapsed": 0, "chapter": (_value(v_game.get("wave")) / float(10))}
	_write(v_byId("skip-chapter"), "hidden", false)
	v_clearPointer()
	v_clearThumbAim()
	v_padAim = null
	_write(v_game.get("siege"), "placing", false)
	_write(v_byId("action-rail"), "inert", _write(v_byId("cards"), "inert", true))
	_skip()

func v_advanceChapter(p_dt: Variant = null):
	var v_cut = v_game.get("transition")
	_change(v_cut, "elapsed", "+=", p_dt)
	if (((_value(v_cut.get("elapsed")) > _value(0.78)) and (not _ok(v_cut.get("channelled")))) and (not _ok(v_cut.get("skip")))):
		v_cut["channelled"] = true
		_invoke(v_soundscape.get("play"), ["charge", _read([0, 1, 0, 3, 2, 1], v_cut.get("chapter"))])
		_invoke(v_soundscape.get("creature"), [{"skin": _read([0, 8, 12, 13, 25, 37], v_cut.get("chapter")), "boss": true}, "charge"])
	if ((_value(v_cut.get("elapsed")) >= _value(2.55)) and (not _ok(v_cut.get("revealed")))):
		v_cut["revealed"] = true
		v_swapScene(v_cut.get("chapter"))
		_invoke(v_soundscape.get("play"), ["rift"])
	if ((_value(v_cut.get("elapsed")) >= _value(4.8)) or _ok(v_cut.get("skip"))):
		if (not _ok(v_cut.get("revealed"))):
			v_swapScene(v_cut.get("chapter"))
		_write(v_byId("skip-chapter"), "hidden", true)
		v_game["transition"] = null
		_write(v_byId("action-rail"), "inert", _write(v_byId("cards"), "inert", false))
		v_game["nextSpawn"] = v_game.get("time")
		_invoke(v_checkpoint.get("write"), [])
		_skip()
		v_showNotice(_plus(_plus(_read(v_chapters, v_cut.get("chapter")), " · "), _read(["", "側翼裂口", "多線夾攻", "交錯彈陣", "循晶脈截斷折射", "看落影攔截滑翔隊"], v_cut.get("chapter"))), 2)

func part_campaign_104267():
	return ((not _ok(v_game.get("siege").get("trident"))) if _test((_same(v_game.get("siege").get("role"), 2))) else _last)

func part_campaign_104323():
	return "消耗 1 格，同時向左前、正前、右前投雷。倍化術式使三枚變六枚，每枚獨立向北續彈。"

func part_campaign_104377():
	return _write(v_game.get("siege"), "trident", true)

func part_campaign_104455():
	return (not _ok(v_game.get("siege").get("sand")))

func part_campaign_104485():
	return "本局兩風三土或三風兩土的蛇，改為全場致盲及緩速 20%，持續 8 秒。"

func part_campaign_104533():
	return _write(v_game.get("siege"), "sand", true)

func part_campaign_104626():
	return (_same(v_game.get("bias"), null))

func part_campaign_104655():
	return "選一元素加權補牌。四屬均衡時約 35%，餘牌耗盡即回復一般抽法。"

func part_campaign_104700():
	pass

func part_campaign_104746():
	return ((not _ok(v_game.get("projector"))) if _test((_same(v_game.get("siege").get("role"), 3))) else _last)

func part_campaign_104798():
	return "技 3 在前方放置力場，最多兩個。單元素手牌注入，交集觸發雙元素。"

func part_campaign_104844():
	return _write(v_game, "projector", true)

func part_campaign_104940(from_i):
	return (not _ok(_has(v_game.get("inscribed"), from_i)))

func part_campaign_104976(from_i):
	return _plus(_plus("純", _read(["火", "水", "土", "風"], from_i)), "手牌傷害 +8%。")

func part_campaign_105023(from_i):
	return _add(v_game.get("inscribed"), from_i)

func part_campaign_104893(p_names, p_i):
	return {"name": _read(p_names, 2), "icon": _plus(20, p_i), "available": part_campaign_104940.bind(p_i), "describe": part_campaign_104976.bind(p_i), "apply": part_campaign_105023.bind(p_i)}

func part_campaign_105123(from_i):
	return ((not _ok(_has(v_game.get("puppetMods"), from_i))) if _test((_same(v_game.get("siege").get("role"), 1))) else _last)

func part_campaign_105183(from_names, from_i):
	return _plus(_plus(_slice(_read(from_names, 3), 0, 2), "專用 · "), _read(v_puppetEffects, from_i))

func part_campaign_105238(from_i):
	return _add(v_game.get("puppetMods"), from_i)

func part_campaign_105076(p_names, p_i):
	return {"name": _read(p_names, 3), "icon": _plus(20, p_i), "available": part_campaign_105123.bind(p_i), "describe": part_campaign_105183.bind(p_names, p_i), "apply": part_campaign_105238.bind(p_i)}

func part_elementResonance_105359(p_a, from_name):
	return (_same(p_a.get("name"), from_name))

func part_elementResonance_105334(p_name):
	return _some(v_game.get("augments"), part_elementResonance_105359.bind(p_name))

func v_elementResonance(p_i: Variant = null):
	return _length(_filter(_read(v_elementalSets, p_i), part_elementResonance_105334))

func part_resonanceHint_105466(p_list, from_name):
	return _includes(p_list, from_name)

func part_resonanceHint_105592(p_a, from_name):
	return (_same(p_a.get("name"), from_name))

func v_resonanceHint(p_name: Variant = null, p_preview: Variant = null):
	if p_preview == null: p_preview = false
	var v_i = _findIndex(v_elementalSets, part_resonanceHint_105466.bind(p_name))
	if (_value(v_i) < _value(0)):
		return ""
	var v_count = v_elementResonance(v_i)
	var v_add = ((not _ok(_some(v_game.get("augments"), part_resonanceHint_105592.bind(p_name)))) if _test(p_preview) else _last)
	return _plus(_plus(_plus(_plus(_plus(_plus(" · ", _read(v_elements, v_i).get("name")), "共鳴 "), v_count), (_plus("→", _plus(v_count, 1)) if _ok(v_add) else "")), "/2　"), _read(v_elementEffects, v_i))

func v_prepareStrategy():
	_merge(v_game, {"tier": {"points": 0, "peak": 0, "low": 0, "threshold": 0, "penalty": false}, "mortars": [], "volley": [], "inscribed": Ledger.new(false, []), "puppetMods": Ledger.new(false, []), "zones": [], "zoneReady": 0})
	v_swapScene(0)
	_write(v_byId("skip-chapter"), "hidden", true)
	_write(v_byId("action-rail"), "inert", _write(v_byId("cards"), "inert", false))
	_write(v_byId("third-skill"), "disabled", true)
	_skip()

func v_scoreTier(p_type: Variant = null):
	var v_index = _indexOf(_keys(v_spells), p_type)
	var v_t = v_game.get("tier")
	_change(v_t, "points", "+=", _read(v_tierPoints, v_index))
	v_t["peak"] = max(v_index, v_t.get("peak"))
	if (_value((_value(v_t.get("peak")) - v_index)) >= _value(3)):
		if (_same(v_t.get("low"), 0)):
			v_t["threshold"] = _plus(4, floori((v_runRandom() * 4)))
		_bump(v_t, "low", 1, false)
		v_t["penalty"] = (_value(v_t.get("low")) >= _value(v_t.get("threshold")))
	else:
		v_t["low"] = _write(v_t, "threshold", 0)
		v_t["penalty"] = false

func part_drawWeighted_106547(p_c):
	return p_c.id not in [52,53] and (_same(p_c.get("element"), v_game.get("bias")))

func v_drawWeighted(p_deck: Variant = null):
	if (_same(v_game.get("bias"), null)):
		return _pop(p_deck)
	var v_w = (21 / float(13))
	var v_count = _length(_filter(p_deck, part_drawWeighted_106547))
	if (not _ok(v_count)):
		return _pop(p_deck)
	var v_target = (v_runRandom() * _plus(_length(p_deck), (v_count * (v_w - 1))))
	var v_i = (_length(p_deck) - 1)
	while (_value(v_i) >= _value(0)):
		v_target -= (v_w if part_drawWeighted_106547(p_deck[v_i]) else 1)
		if (_value(v_target) <= _value(0)):
			return _read(_splice(p_deck, v_i, 1), 0)
		v_i -= 1
	return _pop(p_deck)

func part_biasText_106947(p_c):
	return p_c.id not in [52,53] and (_same(p_c.get("element"), v_game.get("bias")))

func v_biasText():
	if (_same(v_game.get("bias"), null)):
		return ""
	var note=deal.conduit_note(v_game,v_handType(v_chosenCards.call()))
	if note:return v_elements[v_game.bias].name+"導流 · "+note
	var v_deck = v_game.deck
	var v_n = _length(_filter(v_deck, part_biasText_106947))
	return _plus(_plus(_plus(_read(v_elements, v_game.get("bias")).get("name"), "導流 "), _toFixed((((100 * 21) * v_n) / float(max(1, _plus((13 * _length(v_deck)), (8 * v_n))))), 1)), "%")

func part_chooseConduit_107411(from_i):
	v_game.erase("choosingElement")
	v_game["bias"] = from_i
	deal.warm(v_game)
	if _ok(_length(v_game.get("rewards"))):
		v_displayReward()
	else:
		v_setMode("playing")

func part_chooseConduit_107307(p_e, p_i):
	var v_b = _choice()
	_append(v_b, [v_augmentIcon(_plus(20, p_i)), p_e.get("name")])
	v_b["onclick"] = part_chooseConduit_107411.bind(p_i)
	return v_b

func v_chooseConduit():
	v_game["choosingElement"] = true
	_invoke(v_checkpoint.get("write"), [])
	v_showPanel("元素導流器", "選擇之後補牌偏向的元素", "本局有效 · 依牌庫餘量變動")
	var v_row = v_byId("actions")
	v_row["className"] = "conduit-options"
	_replaceChildren(v_row, _items(_map(v_elements, part_chooseConduit_107307)))
	_skip()

func finish_deal():
	if v_game.get("kept"):
		v_game.spread=false
		_clear(v_selected)
		v_padCursor=-1
		v_refreshSelection()
		v_showNotice("時隙回卷   ·   保留整手",1.2)
	else:
		v_replaceHand()
		v_drawHand(85)
	deal.warm(v_game)

func v_replaceHand():
	v_game.spread=false
	_push(v_game.get("discard"), _items(v_game.get("hand")))
	v_game["hand"] = []

func part_improvedPuppet_107836(p_a, from_u, from_e):
	return ((_value(_dist(p_a, from_u)) <= _value(v_puppetAttackRange)) if _test(((_value(p_a.get("hp")) > _value(0)) if _test((not _same(p_a, from_e))) else _last)) else _last)

func part_improvedPuppet_107905(p_a, p_k, from_e, from_power, from_element):
	v_bolt(from_e, p_a, (from_power * p_k), from_element, from_element, _read(_read(v_elementalSets, from_element), 3), (_bits(1) << _bits(from_element)))
	if (_value(_plus((_last if _defined(p_a.get("lastBasicSummon")) else (-5)), 1)) <= _value(v_game.get("time"))):
		v_baseEffect(p_a, from_element)
		p_a["lastBasicSummon"] = v_game.get("time")

func part_improvedPuppet_108153(p_a, from_hit):
	return _invoke(from_hit, [p_a, 0.7])

func part_improvedPuppet_108123(p_a, from_e):
	return (_value(_dist(p_a, from_e)) <= _value(72))

func part_improvedPuppet_108312(p_a, from_e):
	return (_value(_dist(p_a, from_e)) < _value(165))

func part_improvedPuppet_108377(p_a, from_hit):
	return _invoke(from_hit, [p_a, _range_random(0.4, 0.7)])

func v_improvedPuppet(p_u: Variant = null, p_e: Variant = null, p_power: Variant = null):
	if ((not _ok(v_isOrdinaryPuppet(p_u))) or (not _ok(_has(v_game.get("puppetMods"), p_u.get("element"))))):
		return null
	var v_element = p_u.get("element")
	var v_others = _filter(v_game.get("enemies"), part_improvedPuppet_107836.bind(p_u, p_e))
	var v_hit = part_improvedPuppet_107905.bind(p_e, p_power, v_element)
	if (_same(v_element, 0)):
		_forEach(_filter(v_others, part_improvedPuppet_108123.bind(p_e)), part_improvedPuppet_108153.bind(v_hit))
	if ((_same(v_element, 1)) and (not _ok(v_airborne(p_e)))):
		Weave.record(v_game,"水偶・寒鎖","control",1)
		p_e["chillUntil"] = _plus(v_game.get("time"), (0.49 if _ok(p_e.get("boss")) else 1.4))
		p_e["chill"] = (0.79 if _ok(p_e.get("boss")) else 0.4)
	if (_same(v_element, 2)):
		var v_near = _filter(v_others, part_improvedPuppet_108312.bind(p_e))
		v_shuffle(v_near)
		_forEach(_slice(v_near, 0, 3), part_improvedPuppet_108377.bind(v_hit))
	if (_same(v_element, 3)):
		var v_angle = atan2((_value(p_e.get("y")) - _value(p_u.get("y"))), (_value(p_e.get("x")) - _value(p_u.get("x"))))
		for u_108475 in _items(v_others):
			var v_a = u_108475
			var v_dx = (_value(v_a.get("x")) - _value(p_u.get("x")))
			var v_dy = (_value(v_a.get("y")) - _value(p_u.get("y")))
			if ((_value(_plus((v_dx * cos(v_angle)), (v_dy * sin(v_angle)))) > _value(_dist(p_u, p_e))) and (_value(abs(((v_dy * cos(v_angle)) - (v_dx * sin(v_angle))))) < _value(_plus(v_a.get("radius"), 8)))):
				_invoke(v_hit, [v_a, 0.8])

func v_deployField():
	if ((((not _same(v_mode, "playing")) or (not _ok(v_game.get("projector")))) or (_value(v_game.get("zoneReady")) > _value(v_game.get("time")))) or _ok(v_game.get("transition"))):
		return null
	if (_same(_length(v_game.get("zones")), 2)):
		_shift(v_game.get("zones"))
	_push(v_game.get("zones"), [{"x": v_game.get("player").get("x"), "y": (v_WALL_TOP - 138), "radius": 104, "mask": 0}])
	Weave.record(v_game,"元素力場發生裝置")
	v_game["zoneReady"] = _plus(v_game.get("time"), 6)
	_invoke(v_soundscape.get("play"), ["field"])

func v_chargeFields(p_cast: Variant = null, p_weather: Variant = null):
	if ((not _ok(v_game.get("projector"))) or _ok((_bits(p_cast.get("elementMask")) & _bits((_value(p_cast.get("elementMask")) - 1))))):
		return null
	for u_109089 in _items(v_game.get("zones")):
		var v_z = u_109089
		if (_ok(p_weather) or _ok(v_spellOverlaps(p_cast, v_z))):
			v_z["mask"] = p_cast.get("elementMask")

func part_updateStrategy_109677(p_m, p_z, from_e):
	return ((_bits(p_m) | _bits(p_z.get("mask"))) if _ok((_value(_dist(from_e, p_z)) <= _value(p_z.get("radius")))) else p_m)

func v_updateStrategy():
	var v_s = v_game.get("siege")
	if (_ok(v_s.get("placing")) and (_same(v_s.get("role"), 2))):
		v_s["cursor"] = v_mineCursor()
	if (not _ok(v_game.get("projector"))):
		return null
	var v_button = v_byId("third-skill")
	v_button["disabled"] = (_value(v_game.get("zoneReady")) > _value(v_game.get("time")))
	_skip()
	_skip()
	_skip()
	v_button["textContent"] = (ceili((_value(v_game.get("zoneReady")) - _value(v_game.get("time")))) if _ok(v_button.get("disabled")) else "")
	for u_109589 in _items(v_game.get("enemies")):
		var v_e = u_109589
		if (_value(v_e.get("hp")) <= _value(0)):
			continue
		var v_mask = _reduce(v_game.get("zones"), part_updateStrategy_109677.bind(v_e), 0)
		if ((not _ok(v_mask)) or (_same((_bits(v_e.get("zoneMask")) & _bits(v_mask)), v_mask))):
			continue
		v_e["zoneMask"] = (_bits((_last if _test(v_e.get("zoneMask")) else 0)) | _bits(v_mask))
		if _ok((_bits(v_mask) & _bits((v_mask - 1)))):
			v_applyFusion(v_mask, v_e, _read(v_game.get("zones"), 0))
		else:
			v_baseEffect(v_e, (log(v_mask) / log(2.0)))

func v_mineCursor():
	var v_p = v_game.get("player")
	var v_t = clamp((_value((_value((v_now - _value(v_game.get("siege").get("holdAt")))) - 130)) / float(1100)), 0, 1)
	return {"x": v_p.get("x"), "y": max(24, _plus(((v_WALL_TOP - 23) * (1 - v_t)), (_value((_value(v_p.get("y")) - 400)) * v_t)))}

func v_releaseMine():
	var v_s = _read(v_game, "siege")
	if ((not _ok(_read(v_s, "placing"))) or (not _same(v_s.get("role"), 2))):
		return null
	var v_point = v_mineCursor()
	v_summon(v_point)
	v_s["placing"] = false

func part_bouncePoint_110316(p_u, from_p):
	return ((_value(_dist(from_p, p_u)) < _value(32)) if _test(((not _ok(p_u.get("flight"))) if _test((not _same(p_u, from_p))) else _last)) else _last)

func v_bouncePoint(p_p: Variant = null):
	if ((_value(p_p.get("y")) <= _value(24)) or (not _ok(_some(v_game.get("siege").get("units"), part_bouncePoint_110316.bind(p_p))))):
		return null
	return {"x": p_p.get("x"), "y": max(24, (_value(p_p.get("y")) - 112))}

func v_bounceMine(p_u: Variant = null):
	var v_destination = v_bouncePoint(p_u)
	if ((not _ok(v_destination)) or (_value(v_destination.get("y")) >= _value(p_u.get("y")))):
		return false
	p_u["bounced"] = true
	p_u["hops"] = _plus((_last if _test(p_u.get("hops")) else 0), 1)
	var v_origin = {"x": p_u.get("x"), "y": p_u.get("y")}
	v_addSparks(p_u.get("x"), p_u.get("y"), "#ffd695", 8, "star")
	_invoke(v_soundscape.get("play"), ["mine-land"])
	p_u["flight"] = _combine([v_origin, {"lift": 0, "release": v_game.get("time"), "duration": 0.32, "height": 52, "spin": 1}])
	p_u["y"] = v_destination.get("y")
	p_u["placed"] = _plus(v_game.get("time"), 0.32)
	return true

func part_campaign_113869(p_row, from_skin):
	return _includes(_read(p_row, 1), from_skin)

func v_campaignLimit():
	return (_last if _defined(_read(v_game, "campaignLimit")) else _length(v_waves))

func v_isWinged(id)->bool:
	return id!=null and int(id) in v_wingIds

func v_stunned(e:Dictionary)->bool:
	var fall=e.get("fallState")
	return fall!=null and fall.end>v_game.time

func v_airborne(e:Dictionary)->bool:
	if e.get("part") or not v_isWinged(e.get("skin")):return false
	var fall=e.get("fallState")
	return fall==null or v_game.time<fall.contact or v_game.time>=fall.end

func v_controlScale(p_e: Variant = null):
	return (0.5 if _ok(v_airborne(p_e)) else 1)

func part_blinded_114490(p_f, from_t):
	return ((_value(from_t) < _value(p_f.get("end"))) if _test((_same(p_f.get("kind"), "sand"))) else _last)

func v_blinded(p_e: Variant = null):
	var v_t = v_game.get("time")
	if (_value(p_e.get("fusionBlindUntil")) > _value(v_t)):
		return true
	var v_f = _find(v_game.get("siege").get("fields"), part_blinded_114490.bind(v_t))
	if (not _ok(v_f)):
		return false
	if (not _same(p_e.get("sandStart"), v_f.get("start"))):
		p_e["sandStart"] = v_f.get("start")
		p_e["sandExpiry"] = _plus(v_t, (_value((_value((_value(v_f.get("end")) - v_t)) * v_controlScale(p_e))) * _value((0.35 if _ok(p_e.get("boss")) else 1))))
	return (_value(p_e.get("sandExpiry")) > _value(v_t))

func part_downEnemy_115521(p_v, from_e):
	return (not _same(p_v.get("e"), from_e))

func v_downEnemy(p_e: Variant = null, p_duration: Variant = null, p_electric: Variant = null):
	if p_electric == null: p_electric = true
	if (((_value(p_e.get("hp")) <= _value(0)) or (not _ok(v_isWinged(p_e.get("skin"))))) or _ok(p_e.get("part"))):
		return null
	var v_t = v_game.get("time")
	if _ok(v_stunned(p_e)):
		if (not _ok(p_electric)):
			_write(p_e.get("fallState"), "end", max(p_e.get("fallState").get("end"), _plus(v_t, p_duration)))
		return null
	var v_f = _write(p_e, "fallState", {"start": v_t, "contact": _plus(v_t, min(0.3, (p_duration * 0.34))), "end": _plus(v_t, p_duration), "electric": p_electric})
	if _ok(p_e.get("entrant")):
		var v_point = _combine([p_e, {"skin": 0}])
		v_constrainEntry(v_point)
		if ((not _same(v_point.get("x"), p_e.get("x"))) or (not _same(v_point.get("y"), p_e.get("y")))):
			v_f["landing"] = {"x": p_e.get("x"), "y": p_e.get("y"), "dx": (_value(v_point.get("x")) - _value(p_e.get("x"))), "dy": (_value(v_point.get("y")) - _value(p_e.get("y")))}
	v_f["side"] = (1 if _ok((_value(sin(p_e.get("phase"))) > _value(0))) else (-1))
	p_e["siegeTime"] = null
	p_e["aimAngle"] = null
	p_e["lockedFan"] = null
	p_e["telegraph"] = null
	p_e["siegingGate"] = false
	p_e["breachStart"] = null
	p_e["shot"] = max((_last if _test(p_e.get("shot")) else 0), 0.8)
	v_game["volley"] = _filter(v_game.get("volley"), part_downEnemy_115521.bind(p_e))
	if _ok(p_electric):
		_invoke(v_soundscape.get("play"), ["shard"])

func v_frontierWave(p_n: Variant = null):
	var v_rare = _includes([43, 48, 53, 58], p_n)
	return {"count": _read([72, 80, 84, 88, 70, 88, 92, 96, 100, 64], _mod((p_n - 1), 10)), "delay": 0.52, "speed": [34, 46], "rareAt": (7 if _ok(v_rare) else (-1)), "kind": ("boss" if _ok((_same(_mod(p_n, 10), 0))) else ("captain" if _ok((_same(_mod(p_n, 5), 0))) else "normal"))}

func v_frontierScout(p_n: Variant = null):
	var u_115834 = _read(v_frontierPlan, (p_n - 41))
	var v_title = _read(u_115834,0)
	var v_advice = {41: "沿晶光找水母", 45: "集火承重足截斷鐘擺", 50: "打亮鰓阻止音束", 51: "留意葉影換線", 55: "打破繃緊索下的實巢", 60: "沿根光截斷汲水"}
	return _plus(_plus(_plus(_plus(_plus("第 ", p_n), " 波 · "), v_title), "　"), (_last if _test(_read(v_advice, p_n)) else ""))

func v_vanguard():
	if ((not _ok(v_game.get("frontier"))) or (not _same(v_game.get("frontier").get("wave"), v_game.get("wave")))):
		v_game["frontier"] = {"wave": v_game.get("wave"), "air": 0, "total": 0, "shells": [], "nextDanger": 0, "columns": [{"x": _plus(v_LEFT, 100), "y": 178}, {"x": (v_RIGHT - 100), "y": 178}]}
	return v_game.get("frontier")

func v_frontierBatch():
	var v_i = v_game.get("spawned")
	var v_n = _read(v_waves, v_game.get("wave")).get("count")
	var v_lanes = [0.18, 0.8, 0.49]
	var v_j = 0
	while ((_value(v_j) < _value((3 if _ok((_same(v_i, 0))) else 1))) and (_value(v_game.get("spawned")) < _value(v_n))):
		v_spawnEnemy((_plus(v_LEFT, ((v_RIGHT - v_LEFT) * _value(_read(v_lanes, v_j)))) if _ok((_same(v_i, 0))) else null))
		v_j += 1
	v_game["nextSpawn"] = _plus(v_game.get("time"), 0.52)

func v_ordinaryHealth(p_index: Variant = null):
	if p_index == null: p_index = v_game.get("wave")
	var v_tier = floori((_plus(p_index, 1) / float(3)))
	return roundi((((_plus(34, (p_index * 5)) if _ok(p_index) else 24) * _plus(1, (v_tier * 0.2))) * _plus(1, (max(0, (v_tier - 1)) * 0.025))))

func part_spawnFrontier_116798(p_id):
	return (_value(_mod((p_id - 14), 12)) < _value(8))

func part_spawnFrontier_117296(p_k, from_chooseAir):
	return ((not _same(p_k, 33)) if _test(((not _same(p_k, 21)) if _test((_same(v_isWinged(p_k), from_chooseAir))) else _last)) else _last)

func part_spawnFrontier_117429(p_k):
	return (_value(p_k) <= _value(17))

func part_spawnFrontier_117487(p_k):
	return (_value(p_k) <= _value(29))

func part_spawnFrontier_117633(p_e):
	return (_same(p_e.get("skin"), 21))

func v_spawnFrontier(p_laneX: Variant = null):
	var v_f = v_vanguard()
	var v_i = _bump(v_game, "spawned", 1, false)
	var v_n = _plus(v_game.get("wave"), 1)
	var v_w = _read(v_waves, v_game.get("wave"))
	var v_pool = _read(_read(v_frontierPlan, (v_n - 41)), 1)
	var v_main = _filter(v_pool, part_spawnFrontier_116798)
	var v_elite = (_last if _test((_same(v_i, v_w.get("rareAt")))) else ((not _same(v_w.get("kind"), "normal")) if _test((_same(v_i, (_value(v_w.get("count")) - 1)))) else _last))
	var v_tier = floori((v_n / float(3)))
	var v_base = v_ordinaryHealth()
	var v_target = (0.13 if _ok((_value(v_n) < _value(45))) else (0.18 if _ok((_value(v_n) < _value(56))) else 0.23))
	var v_x = (_last if _defined(p_laneX) else ((v_W / float(2)) if _ok(v_elite) else _range_random(_plus(v_LEFT, 75), (v_RIGHT - 75))))
	var v_count = (_plus(4, _mod(v_i, 3)) if _ok(((_same(_mod(v_i, 2), 0)) if _test((not _ok(v_elite))) else _last)) else 1)
	var v_j = 0
	while (_value(v_j) < _value(v_count)):
		var v_pack = (_value(v_j) > _value(0))
		var v_id = null
		if _ok(v_elite):
			v_id = _at(v_pool, (-1))
		else:
			if ((not _ok(v_pack)) and (_value(v_i) < _value(_length(v_main)))):
				v_id = _read(v_main, v_i)
			else:
				var v_chooseAir = (_value(v_f.get("air")) < _value((_value(_plus(v_f.get("total"), 1)) * v_target)))
				var v_allowed = _filter(v_main, part_spawnFrontier_117296.bind(v_chooseAir))
				if ((_same(v_n, 41)) and (_value(v_i) < _value(5))):
					v_allowed = [14]
				if ((_same(v_n, 49)) and (_value(v_i) < _value(35))):
					v_allowed = _filter(v_allowed, part_spawnFrontier_117429)
				if ((_same(v_n, 59)) and (_value(v_i) < _value(40))):
					v_allowed = _filter(v_allowed, part_spawnFrontier_117487)
				v_id = (_last if _defined(_read(v_allowed, floori((v_runRandom() * _length(v_allowed))))) else _read(v_main, 0))
				if ((((not _ok(v_pack)) and (_same(v_i, 52))) and _ok(_includes(v_main, 21))) and (not _ok(_some(v_game.get("enemies"), part_spawnFrontier_117633)))):
					v_id = 21
		if (not _ok(v_elite)):
			_bump(v_f, "total", 1, false)
			if _ok(v_isWinged(v_id)):
				_bump(v_f, "air", 1, false)
		var v_boss = (_last if _test((_same(v_id, 25))) else (_same(v_id, 37)))
		var v_captain = (_last if _test((_same(v_id, 24))) else (_same(v_id, 36)))
		var v_rare = ((not _ok(v_captain)) if _test(((not _ok(v_boss)) if _test(v_elite) else _last)) else _last)
		var v_hp = roundi(((v_base * (21 if _ok(v_boss) else (10 if _ok(v_captain) else (2.5 if _ok(v_rare) else (0.22 if _ok(v_pack) else (2.4 if _ok((_same(v_id, 21))) else 1)))))) * _value(_plus(1, ((0.12 * v_i) / float(_value(v_w.get("count"))))))))
		var v_pos = clamp(_plus(v_x, (((ceili((v_j / float(2))) * 34) * (1 if _ok(_mod(v_j, 2)) else (-1))) if _ok(v_j) else 0)), _plus(v_LEFT, 18), (v_RIGHT - 18))
		var v_e = {"skin": v_id, "element": _read(v_enemySpecies, v_id).get("element"), "hp": v_hp, "maxHp": v_hp, "boss": v_boss, "captain": v_captain, "rare": v_rare, "pack": v_pack, "radius": (39 if _ok(v_boss) else (30 if _ok(v_captain) else (21 if _ok(v_rare) else (11 if _ok(v_pack) else 15)))), "x": v_pos, "y": _plus(28, (v_j * 6)), "phase": _range_random(0, v_TAU), "speed": (39 if _ok(v_elite) else (_value(_invoke(v_random, _items(v_w.get("speed")))) * _plus(1, (v_tier * 0.015)))), "siegeTier": v_tier, "shot": 2, "flash": 0, "siegeTime": null, "carriesEquipment": ((_same(_read(v_game.get("siege").get("gearCarriers"), v_game.get("wave")), v_i)) if _test((not _ok(v_pack))) else _last), "nextArt": _plus(v_game.get("time"), (2 if _ok(v_elite) else _range_random(1.6, 3.1)))}
		if (_same(v_id, 15)):
			v_e["lane"] = _plus((v_W / float(2)), (sign(((v_W / float(2)) - v_pos)) * 60))
		if ((_same(v_id, 26)) and _ok(v_pack)):
			v_e["lane"] = v_x
		if ((_same(v_id, 14)) and _ok(v_pack)):
			v_e["lane"] = v_x
		_push(v_game.get("enemies"), [v_e])
		if (_ok(v_boss) or _ok(v_captain)):
			_invoke(v_soundscape.get("creature"), [v_e, "arrive"])
			v_showNotice(_plus(_plus(_read(v_enemySpecies, v_id).get("name"), " · "), ("首領" if _ok(v_boss) else "小王")), 2)
		v_j += 1

func part_frontierDefeat_118825(p_u, from_e):
	return ((_value(p_u.get("hp")) > _value(0)) if _test(((_same(p_u.get("part"), "hive")) if _test(((_same(p_u.get("owner"), from_e.get("owner"))) if _test((not _same(p_u, from_e))) else _last)) else _last)) else _last)

func v_frontierDefeat(p_e: Variant = null):
	if ((_same(p_e.get("skin"), 14)) and (not _ok(p_e.get("part")))):
		_push(v_vanguard().get("shells"), [{"x": p_e.get("x"), "y": p_e.get("y"), "until": _plus(v_game.get("time"), 12)}])
	if ((_same(p_e.get("part"), "hive")) and (_value(p_e.get("owner").get("hp")) > _value(0))):
		var v_another = _some(v_game.get("enemies"), part_frontierDefeat_118825.bind(p_e))
		v_downEnemy(p_e.get("owner"), (1 if _ok(v_another) else 2), false)
	if (_ok(p_e.get("boss")) or _ok(p_e.get("captain"))):
		for u_118955 in _items(v_game.get("enemies")):
			var v_p = u_118955
			if (_same(v_p.get("owner"), p_e)):
				v_p["hp"] = 0

func v_component(p_owner: Variant = null, p_part: Variant = null, p_x: Variant = null, p_y: Variant = null, p_ratio: Variant = null, p_to: Variant = null, p_life: Variant = null):
	var v_hp = ceili((_value(p_owner.get("maxHp")) * p_ratio))
	var v_e = {"owner": p_owner, "part": p_part, "skin": p_owner.get("skin"), "element": p_owner.get("element"), "x": p_x, "y": p_y, "radius": (19 if _ok((_same(p_part, "hive"))) else 14), "hp": v_hp, "maxHp": v_hp, "phase": p_owner.get("phase"), "flash": 0, "shot": 9, "pack": true, "siegeTime": null, "speed": 0, "siegeTier": 0, "start": v_game.get("time"), "until": _plus(v_game.get("time"), p_life), "origin": {"x": p_x, "y": p_y}, "to": p_to}
	_push(v_game.get("enemies"), [v_e])
	return v_e

func v_damageLine(p_p: Variant = null, p_amount: Variant = null):
	var v_fort = v_nearestFort(p_p, 76)
	if _ok(v_fort):
		v_damageFort(v_fort, p_amount)
		return true
	return v_gateHit(p_amount, p_p)

func v_podPoint(p_e: Variant = null, p_u: Variant = null):
	var v_a = p_e.get("origin")
	var v_b = p_e.get("to")
	var v_k = clamp(((p_u - 0.16) / float(0.84)), 0, 1)
	var v_v = ((v_k * v_k) * (3 - (2 * v_k)))
	var v_bend = ((68 * sin((v_v * PI))) * _value(((-1) if _ok((_value(v_a.get("x")) < _value(v_b.get("x")))) else 1)))
	return {"x": clamp(_plus(_plus(v_a.get("x"), (_value((_value(v_b.get("x")) - _value(v_a.get("x")))) * v_v)), v_bend), v_LEFT, v_RIGHT), "y": _plus(v_a.get("y"), (_value((_value(v_b.get("y")) - _value(v_a.get("y")))) * v_v))}

func v_partStep(p_e: Variant = null):
	var v_t = v_game.get("time")
	var v_u = clamp((_value((v_t - _value(p_e.get("start")))) / float(_value((_value(p_e.get("until")) - _value(p_e.get("start")))))), 0, 1)
	var v_o = p_e.get("origin")
	if _ok(p_e.get("to")):
		p_e["x"] = _plus(v_o.get("x"), (_value((_value(p_e.get("to").get("x")) - _value(v_o.get("x")))) * v_u))
		p_e["y"] = _plus(v_o.get("y"), (_value((_value(p_e.get("to").get("y")) - _value(v_o.get("y")))) * v_u))
		if (_same(p_e.get("part"), "pod")):
			_merge(p_e, v_podPoint(p_e, v_u))
			if (_value(v_u) < _value(0.16)):
				return null
			for u_120066 in _items(([v_game.get("player")] + _items(v_game.get("siege").get("clones")))):
				var v_a = u_120066
				if ((_value(_dist(p_e, v_a)) < _value(22)) and (not _ok(p_e.get("hit")))):
					v_hurtActor(v_a, 13, p_e.get("owner"))
					v_shotEnd(p_e, p_e.get("element"), (_value(p_e.get("x")) - _value(v_o.get("x"))), (_value(p_e.get("y")) - _value(v_o.get("y"))), 63)
					p_e["hit"] = true
	if (_value(v_u) < _value(1)):
		return null
	if ((_same(p_e.get("part"), "hive")) and (not _ok(p_e.get("arrived")))):
		p_e["arrived"] = true
		p_e["start"] = v_t
		p_e["until"] = _plus(v_t, 1.8)
		p_e["origin"] = {"x": p_e.get("x"), "y": p_e.get("y")}
		p_e["to"] = null
		return null
	if (not _same(p_e.get("part"), "pod")):
		v_shotEnd(p_e, p_e.get("element"), (_value(p_e.get("x")) - _value(v_o.get("x"))), (_value(p_e.get("y")) - _value(v_o.get("y"))), 70)
	if ((not _same(p_e.get("part"), "pod")) and (not ((_same(p_e.get("part"), "coal")) and (_same(p_e.get("owner").get("coalHit"), p_e.get("batch")))))):
		var v_hit = v_damageLine(p_e, (13 if _ok((_same(p_e.get("part"), "hive"))) else (10 if _ok((_same(p_e.get("part"), "root"))) else 6)))
		if (_ok(v_hit) and (_same(p_e.get("part"), "coal"))):
			_write(p_e.get("owner"), "coalHit", p_e.get("batch"))
	p_e["hp"] = 0

func part_updateFrontier_120776(p_r, from_t):
	return (_value((from_t - _value(p_r.get("start")))) < _value(0.43))

func part_updateFrontier_120855(p_l, from_t):
	return (_value((from_t - _value(p_l.get("at")))) < _value(0.36))

func part_updateFrontier_121066(p_s, from_t):
	return (_value(p_s.get("until")) > _value(from_t))

func v_updateFrontier(p_dt: Variant = null):
	var v_t = v_game.get("time")
	var v_wall = v_game.get("rampart")
	if _ok(v_game.get("rays")):
		v_game["rays"] = _filter(v_game.get("rays"), part_updateFrontier_120776.bind(v_t))
	if _ok(v_game.get("beamTraces")):
		v_game["beamTraces"] = _filter(v_game.get("beamTraces"), part_updateFrontier_120855.bind(v_t))
	if (_ok(v_wall) and ((_value(v_wall.get("hp")) <= _value(0)) or (_value(v_t) >= _value(v_wall.get("end"))))):
		v_game["ruins"] = _combine([v_wall, {"start": v_t}])
		v_game["rampart"] = null
		_invoke(v_soundscape.get("play"), ["collapse"])
	if _ok(v_game.get("frontier")):
		_write(v_game.get("frontier"), "shells", _filter(v_game.get("frontier").get("shells"), part_updateFrontier_121066.bind(v_t)))
	for u_121083 in _items(v_game.get("enemies")):
		var v_e = u_121083
		var v_f = v_e.get("fallState")
		if (not _ok(v_f)):
			continue
		if ((not _ok(v_f.get("landed"))) and _ok(v_f.get("landing"))):
			var v_u = clamp((_value((v_t - _value(v_f.get("start")))) / float(_value((_value(v_f.get("contact")) - _value(v_f.get("start")))))), 0, 1)
			var u_121260 = v_f.get("landing")
			var v_x = _read(u_121260, "x")
			var v_y = _read(u_121260, "y")
			var v_dx = _read(u_121260, "dx")
			var v_dy = _read(u_121260, "dy")
			v_e["x"] = _plus(v_x, (v_dx * v_u))
			v_e["y"] = _plus(v_y, ((v_dy * v_u) * v_u))
		if ((not _ok(v_f.get("landed"))) and (_value(v_t) >= _value(v_f.get("contact")))):
			v_f["landed"] = true
			_invoke(v_soundscape.get("play"), ["land", v_e.get("element")])
			v_addSparks(v_e.get("x"), v_e.get("y"), ("#d79542" if _ok((_value(v_game.get("wave")) >= _value(50))) else "#bbdcdf"), (12 if _ok(v_e.get("boss")) else 5), "shard")
		if (_value(v_t) >= _value(v_f.get("end"))):
			v_e.erase("fallState")
			_invoke(v_soundscape.get("play"), ["wing"])

func v_blockingWall(p_e: Variant = null):
	var v_w = v_game.get("rampart")
	return (v_w if _ok(((_value(v_w.get("hp")) > _value(0)) if _test(((_value(abs((_value(p_e.get("x")) - _value(v_w.get("x"))))) <= _value(200)) if _test(((_value(_plus(p_e.get("y"), p_e.get("radius"))) >= _value((_value(v_w.get("y")) - 3))) if _test(((_value(p_e.get("y")) <= _value(v_w.get("y"))) if _test(((not _ok(p_e.get("part"))) if _test(((not _ok(v_airborne(p_e))) if _test(v_w) else _last)) else _last)) else _last)) else _last)) else _last)) else _last)) else null)

func v_sharedHit(p_e: Variant = null, p_scale: Variant = null, p_mask: Variant = null, p_name: Variant = null):
	v_markImpact(p_e, p_mask)
	v_strike(p_e, (_value((v_ordinaryHealth() * _value(v_game.get("power")))) * p_scale), _read(v_spellMaterials, p_mask).get("ink"), 0, p_name)

func part_prepareArt_122360(p_u):
	return (_same(p_u.get("skin"), 24))

func part_prepareArt_122646(p_k, from_x):
	return _plus(from_x, (p_k * 62))

func part_prepareArt_122632(p_k):
	return (not _same(p_k, 1))

func part_prepareArt_123316(p_sign, p_k, from_e, from_f, from_half, from_x, from_a):
	return {"x": _plus(from_e.get("x"), (p_sign * 72)), "y": (_value(from_e.get("y")) - 27), "radius": 28, "charge": 0, "at": _plus(from_a.get("at"), (p_k * 0.9)), "column": _read(from_f.get("columns"), p_k), "target": (clamp(_plus(from_x, (p_sign * 91)), _plus(v_LEFT, 35), (v_RIGHT - 35)) if _ok(from_half) else from_x)}

func v_prepareArt(p_e: Variant = null):
	var v_f = v_vanguard()
	var v_t = v_game.get("time")
	var v_p = v_game.get("player")
	var v_id = p_e.get("skin")
	var v_wave = _plus(v_game.get("wave"), 1)
	var v_half = (_value(p_e.get("hp")) < _value((_value(p_e.get("maxHp")) * 0.5)))
	var v_x = clamp(v_p.get("x"), _plus(v_LEFT, 55), (v_RIGHT - 55))
	var v_a = {"start": v_t, "at": _plus(v_t, 1.8), "hp": p_e.get("hp"), "x": v_x, "y": v_p.get("y"), "half": v_half, "kind": v_id}
	if _ok(_includes([16, 17, 19, 20, 22, 23, 29, 31, 32], v_id)):
		if ((_value(v_t) < _value(v_f.get("nextDanger"))) or ((_same(v_wave, 45)) and _ok(_some(v_game.get("enemies"), part_prepareArt_122360)))):
			return null
		v_f["nextDanger"] = _plus(v_t, (2.9 if _ok((_same(v_id, 22))) else 1.18))
	if (((_same(v_id, 16)) or (_same(v_id, 22))) or (_same(v_id, 25))):
		var v_side = (0 if _ok(((_same(v_wave, 41)) if _test((_same(v_id, 16))) else _last)) else _number((_value(v_x) > _value((v_W / float(2))))))
		v_a["column"] = _read(v_f.get("columns"), v_side)
		v_a["second"] = _read(v_f.get("columns"), (1 - v_side))
	match v_id:
		17:
			v_a["columns"] = _map(_filter([(-2), (-1), 0, 1, 2], part_prepareArt_122632), part_prepareArt_122646.bind(v_x))
		19, 33:
			v_a["y"] = (v_WALL_TOP - 8)
			v_a["x"] = p_e.get("x")
		20:
			v_a["columns"] = [(v_x - 52), _plus(v_x, 52)]
		21:
			if ((_value(p_e.get("y")) < _value((v_WALL_TOP - 64))) and (not _ok(v_contactFort(p_e)))):
				return null
		23:
			var v_shell = _shift(v_f.get("shells"))
			if (not _ok(v_shell)):
				p_e["y"] = max(26, (_value(p_e.get("y")) - 32))
				p_e["nextArt"] = _plus(v_t, 2.5)
				return null
			v_a["shell"] = v_shell
		24:
			v_a["sign"] = (1 if _ok((_same(_mod((_last if _test(p_e.get("swings")) else 0), 2), 0))) else (-1))
			v_a["y"] = clamp(v_p.get("y"), _plus(v_WALL_TOP, 15), (v_WALL_BOTTOM - 15))
			v_a["arc"] = (255 if _ok(((_value(v_a.get("sign")) < _value(0)) if _test(v_half) else _last)) else 166)
			v_a["x"] = clamp(v_x, _plus(v_LEFT, 120), (v_RIGHT - 120))
			p_e["swings"] = _plus((_last if _test(p_e.get("swings")) else 0), 1)
		25:
			v_a["bite"] = (_value(p_e.get("hp")) <= _value((_value(p_e.get("maxHp")) * 0.25)))
			v_a["at"] = _plus(v_t, (2.4 if _ok(v_a.get("bite")) else 2))
			if (not _ok(v_a.get("bite"))):
				v_a["gills"] = _map(_slice([(-1), 1], 0, (2 if _ok(v_half) else 1)), part_prepareArt_123316.bind(p_e, v_f, v_half, v_x, v_a))
		28, 34:
			v_a["x"] = p_e.get("x")
			v_a["y"] = _plus(p_e.get("y"), 66)
		30:
			var v_fort = v_nearestFort(p_e, 235)
			if ((not _ok(v_fort)) and (_value(p_e.get("y")) < _value((v_WALL_TOP - 195)))):
				return null
			v_a["target"] = v_fort
			v_a["x"] = (_last if _defined(_read(v_fort, "x")) else p_e.get("x"))
			v_a["y"] = (_last if _defined(_read(v_fort, "y")) else v_WALL_TOP)
		31:
			v_a["x"] = clamp(_plus(p_e.get("x"), (96 if _ok((_value(p_e.get("x")) < _value((v_W / float(2))))) else (-96))), v_LEFT, v_RIGHT)
		32:
			v_a["columns"] = [(v_x - 65), v_x, _plus(v_x, 65)]
		35:
			v_a["x"] = ((v_RIGHT - 140) if _ok((_value(p_e.get("x")) < _value((v_W / float(2))))) else _plus(v_LEFT, 140))
		36:
			v_a["x"] = clamp(_plus(p_e.get("x"), (sin(v_t) * 222)), _plus(v_LEFT, 165), (v_RIGHT - 165))
		37:
			var v_roots = _ensure(p_e, "roots", [(-1), 0, 1])
			var v_last = (_value(p_e.get("hp")) < _value((_value(p_e.get("maxHp")) * 0.3)))
			v_a["pod"] = ((_same(_mod((_last if _test(p_e.get("sequence")) else 0), 2), 1)) if _test((_value(p_e.get("hp")) < _value((_value(p_e.get("maxHp")) * 0.65)))) else _last)
			if ((not _ok(v_a.get("pod"))) and _ok(_length(v_roots))):
				v_a["index"] = _read(v_roots, _mod((_last if _test(p_e.get("sequence")) else 0), _length(v_roots)))
				if _ok(v_last):
					_splice(v_roots, _indexOf(v_roots, v_a.get("index")), 1)
				v_a["x"] = _plus((v_W / float(2)), (_value((_value(v_a.get("index")) * (v_RIGHT - v_LEFT))) * 0.29))
			else:
				v_a["pod"] = true
			v_a["at"] = _plus(v_t, 0.72)
			p_e["sequence"] = _plus((_last if _test(p_e.get("sequence")) else 0), 1)
	p_e["telegraph"] = v_a
	_invoke(v_soundscape.get("creature"), [p_e, "charge"])

func v_finishArt(p_e: Variant = null, p_a: Variant = null, p_delay: Variant = null):
	if p_delay == null: p_delay = 3.4
	p_e["telegraph"] = null
	p_e["attackedAt"] = v_game.get("time")
	p_e["nextArt"] = _plus(v_game.get("time"), p_delay)
	_invoke(v_soundscape.get("creature"), [p_e, "attack"])

func v_columnHit(p_e: Variant = null, p_x: Variant = null, p_r: Variant = null, p_column: Variant = null, p_source: Variant = null):
	if p_r == null: p_r = 32
	if p_column == null: p_column = _read(p_e.get("telegraph"), "column")
	if p_source == null: p_source = p_e
	var v_a = {"x": p_source.get("x"), "y": (_value(p_source.get("y")) - 22)}
	var v_joints = ([v_a, p_column, {"x": p_x, "y": v_WALL_TOP}] if _ok(p_column) else [v_a, {"x": p_x, "y": _plus(p_e.get("y"), 30)}])
	_push(_ensure(v_game, "rays", []), [{"joints": (_items(v_joints) + [{"x": p_x, "y": v_WALL_BOTTOM}]), "x": p_x, "r": p_r, "mask": (_bits(1) << _bits(p_e.get("element"))), "start": v_game.get("time")}])
	_write(v_queueBattleSpell({"x": p_x, "y": 34}, {"x": p_x, "y": v_WALL_TOP}, "single", p_e.get("element"), (_bits(1) << _bits(p_e.get("element"))), false, 30), "hostileShot", true)
	for u_124917 in _items(([v_game.get("player")] + _items(v_game.get("siege").get("clones")))):
		var v_actor = u_124917
		if (_value(abs((p_x - _value(v_actor.get("x"))))) < _value(_plus(p_r, 10))):
			v_hurtActor(v_actor, (16 if _ok(p_e.get("boss")) else 10), p_e)

func v_pointHit(p_e: Variant = null, p_x: Variant = null, p_y: Variant = null, p_r: Variant = null, p_damage: Variant = null):
	var v_p = {"x": p_x, "y": p_y}
	_write(v_queueBattleSpell(v_p, v_p, "pair", p_e.get("element"), (_bits(1) << _bits(p_e.get("element"))), false, p_r), "hostileShot", (not _same(p_e.get("skin"), 21)))
	for u_125180 in _items(([v_game.get("player")] + _items(v_game.get("siege").get("clones")))):
		var v_actor = u_125180
		if (_value(_dist(v_actor, v_p)) < _value(_plus(p_r, 10))):
			v_shotEnd(v_actor, p_e.get("element"), (p_x - _value(p_e.get("x"))), (p_y - _value(p_e.get("y"))), 61, (_same(p_e.get("skin"), 21)))
			v_hurtActor(v_actor, p_damage, p_e)

func v_bellPoint(p_a: Variant = null, p_t: Variant = null):
	var v_u = clamp((_value((p_t - _value(p_a.get("at")))) / float(1.12)), 0, 1)
	return {"x": _plus(p_a.get("x"), (_value((_value(p_a.get("sign")) * _value(p_a.get("arc")))) * sin(((v_u - 0.5) * PI)))), "y": (_value(p_a.get("y")) - (52 * sin((v_u * PI))))}

func part_resolveArt_127126(p_g):
	return (not _ok(p_g.get("done")))

func part_resolveArt_127247(p_u, from_e, from_id):
	return ((_value(p_u.get("y")) <= _value(_plus(from_e.get("y"), 60))) if _test(((_includes([27, 31], p_u.get("skin")) if _ok((_same(from_id, 35))) else (_same(p_u.get("skin"), 26))) if _test(((not _ok(p_u.get("switchAt"))) if _test((_value(p_u.get("hp")) > _value(0))) else _last)) else _last)) else _last)

func v_resolveArt(p_e: Variant = null, p_a: Variant = null):
	var v_t = v_game.get("time")
	var v_dt = (v_t - _value(p_a.get("at")))
	var v_f = v_vanguard()
	var v_id = p_e.get("skin")
	if (((_same(v_id, 24)) or _ok(p_a.get("bite"))) and (_value((_value(p_a.get("hp")) - _value(p_e.get("hp")))) >= _value((_value(p_e.get("maxHp")) * _value((0.05 if _ok(p_a.get("bite")) else 0.08)))))):
		p_e["telegraph"] = null
		p_e["nextArt"] = _plus(v_t, 1.5)
		_invoke(v_soundscape.get("play"), ["shard"])
		v_addSparks(p_e.get("x"), (_value(p_e.get("y")) - 22), "#faeac4", 13, "shard")
		return null
	if (_value(v_dt) < _value(0)):
		return null
	var v_step = (_last if _test(p_a.get("step")) else 0)
	var v_wait = 3.4
	match v_id:
		16, 22:
			v_columnHit(p_e, p_a.get("x"))
			if ((_same(v_id, 22)) and (not _ok(v_step))):
				p_a["column"] = p_a.get("second")
				p_a["step"] = 1
				p_a["at"] = _plus(v_t, 1.8)
				p_a["x"] = clamp(_plus(p_a.get("x"), ((-128) if _ok((_value(p_a.get("x")) > _value((v_W / float(2))))) else 128)), v_LEFT, v_RIGHT)
				return null
		17, 20, 32:
			var v_delay = (0.45 if _ok((_same(v_id, 20))) else 0.22)
			if (_value(v_dt) < _value((v_step * v_delay))):
				return null
			var v_col = _read(p_a.get("columns"), v_step)
			if (_same(v_id, 32)):
				v_pointHit(p_e, v_col, _plus((_value(p_a.get("y")) - 44), (v_step * 33)), 32, 9)
			else:
				v_columnHit(p_e, v_col, (15 if _ok((_same(v_id, 17))) else 19))
			p_a["step"] = _plus(v_step, 1)
			if (_value(p_a.get("step")) < _value(_length(p_a.get("columns")))):
				return null
		19:
			v_component(p_e, "ball", p_e.get("x"), p_e.get("y"), 0.52, {"x": p_e.get("x"), "y": v_WALL_TOP}, 2.2)
			v_wait = 5
		21:
			v_damageLine(p_e, 9)
			v_pointHit(p_e, p_e.get("x"), p_e.get("y"), 70, 10)
			p_e["hp"] = 0
			v_rememberFall("enemy", p_e)
			return null
		23, 29, 31:
			v_pointHit(p_e, p_a.get("x"), p_a.get("y"), (47 if _ok((_same(v_id, 31))) else 40), 11)
		24:
			var v_pos = v_bellPoint(p_a, v_t)
			_ensure(p_a, "hits", Ledger.new(false, []))
			for u_126640 in _items(([v_game.get("player")] + _items(v_game.get("siege").get("clones")))):
				var v_unit = u_126640
				if ((not _ok(_has(p_a.get("hits"), v_unit))) and (_value(_dist(v_unit, v_pos)) <= _value(47))):
					v_hurtActor(v_unit, 16, p_e)
					_add(p_a.get("hits"), v_unit)
			if (_value(v_dt) < _value(1.12)):
				return null
			v_wait = (0.22 if _ok(((_same(p_a.get("sign"), 1)) if _test(p_a.get("half")) else _last)) else 1.6)
		25:
			if _ok(p_a.get("bite")):
				v_damageLine(p_e, 12)
				v_wait = 1.15
			else:
				for u_126951 in _items(p_a.get("gills")):
					var v_g = u_126951
					if ((not _ok(v_g.get("done"))) and (_value(v_t) >= _value(v_g.get("at")))):
						if (_value(v_g.get("charge")) < _value((0.06 * _value(p_e.get("maxHp"))))):
							v_columnHit(p_e, v_g.get("target"), 48, v_g.get("column"), v_g)
						v_g["done"] = true
				if _ok(_some(p_a.get("gills"), part_resolveArt_127126)):
					return null
				v_wait = 1.75
		28, 34, 35:
			var v_squad = _filter(v_game.get("enemies"), part_resolveArt_127247.bind(p_e, v_id))
			for u_127345 in _items(_entries(_slice(v_squad, 0, 6))):
				var u_127355 = u_127345
				var v_i = _read(u_127355,0)
				var v_u = _read(u_127355,1)
				v_u["lane"] = (p_a.get("x") if _ok((_same(v_id, 35))) else p_e.get("x"))
				v_u["nextLane"] = _plus(p_e.get("x"), (138 if _ok(_mod(v_i, 2)) else (-138)))
			if (_same(v_id, 28)):
				v_f["slide"] = {"x": p_e.get("x"), "y": p_e.get("y"), "start": v_t}
		30:
			if (_value(_read(p_a.get("target"), "hp")) > _value(0)):
				v_damageFort(p_a.get("target"), 9)
			else:
				if (not _ok(p_a.get("target"))):
					v_damageLine(p_a, 6)
		33:
			var v_i_loc14 = (-1)
			while (_value(v_i_loc14) <= _value(1)):
				_write(v_component(p_e, "coal", p_e.get("x"), p_e.get("y"), 0.24, {"x": clamp(_plus(p_e.get("x"), (v_i_loc14 * 94)), v_LEFT, v_RIGHT), "y": v_WALL_TOP}, 2.3), "batch", v_t)
				v_i_loc14 += 1
			v_wait = 7
		36:
			for u_127812 in _items(([(-1), 1] if _ok(p_a.get("half")) else [1])):
				var v_side = u_127812
				v_component(p_e, "hive", _plus(p_e.get("x"), (v_side * 45)), p_e.get("y"), (0.065 if _ok(p_a.get("half")) else 0.13), {"x": _plus(p_a.get("x"), (v_side * 110)), "y": (v_WALL_TOP - 12)}, _plus(3.4, (0.75 if _ok((_same(v_side, 1))) else 0)))
			v_wait = 6
		37:
			if _ok(p_a.get("pod")):
				for u_128020 in _items([(-1), 0, 1]):
					var v_k = u_128020
					v_component(p_e, "pod", clamp(_plus(p_a.get("x"), (v_k * 123)), v_LEFT, v_RIGHT), v_WALL_BOTTOM, 0.024, {"x": p_e.get("x"), "y": p_e.get("y")}, 2.8)
			else:
				v_component(p_e, "root", p_a.get("x"), (v_WALL_TOP - 38), 0.05, null, 2.2)
			v_wait = 2.25
	v_finishArt(p_e, p_a, v_wait)

func v_frontierStep(p_e: Variant = null, p_dt: Variant = null, p_blind: Variant = null, p_blocked: Variant = null):
	var v_t = v_game.get("time")
	var v_id = p_e.get("skin")
	if _ok(p_e.get("part")):
		v_partStep(p_e)
		return "hold"
	var v_rooted = (_value(p_e.get("rootUntil")) > _value(v_t))
	if (_same(v_id, 21)):
		if (((_ok(v_rooted) or _ok(p_blind)) or _ok(p_blocked)) or ((not _ok(v_contactFort(p_e))) and ((_value(p_e.get("y")) < _value((v_enemyFront(p_e) - 6))) or (not _ok(v_inGateMouth(p_e.get("x"))))))):
			p_e["telegraph"] = null
			return ("hold" if _ok(p_blocked) else false)
	if (_ok(p_blind) or (_ok(v_rooted) and (_same(v_id, 30)))):
		p_e["telegraph"] = null
	if ((not _ok(v_rooted)) and (not _ok(p_blocked))):
		if ((not _same(p_e.get("lane"), null)) and (_value(p_e.get("y")) < _value(v_enemyFront(p_e)))):
			var v_dx = (_value(clamp(p_e.get("lane"), _plus(v_LEFT, 20), (v_RIGHT - 20))) - _value(p_e.get("x")))
			_change(p_e, "x", "+=", clamp(v_dx, ((-p_dt) * 105), (p_dt * 105)))
			if (((_value(p_e.get("y")) > _value(228)) and (not _same(v_id, 15))) and ((not _ok(p_e.get("switchAt"))) or (_value(abs(v_dx)) < _value(2)))):
				p_e["lane"] = (_last if _defined(p_e.get("nextLane")) else null)
				p_e["nextLane"] = null
		if ((_ok(_includes([18, 27, 31], v_id)) and (not _ok(p_e.get("switchAt")))) and (_value(p_e.get("y")) > _value(154))):
			p_e["switchAt"] = _plus(v_t, 1)
			p_e["lane"] = clamp((_last if _defined(p_e.get("nextLane")) else _plus(p_e.get("x"), (206 if _ok((_value(p_e.get("x")) < _value((v_W / float(2))))) else (-206)))), _plus(v_LEFT, 30), (v_RIGHT - 30))
			p_e["nextLane"] = null
		if ((_same(v_id, 36)) and (_value(p_e.get("y")) > _value(165))):
			_change(p_e, "x", "+=", clamp((_plus((v_W / float(2)), (sin((v_t * 0.6)) * 210)) - _value(p_e.get("x"))), ((-125) * p_dt), (125 * p_dt)))
		if (((_same(v_id, 25)) and (_value(p_e.get("hp")) <= _value((_value(p_e.get("maxHp")) * 0.25)))) and (_value(p_e.get("y")) < _value((v_WALL_TOP - 64)))):
			_change(p_e, "y", "+=", (p_dt * 99))
		if (((_same(v_id, 37)) and (_value(p_e.get("hp")) < _value((_value(p_e.get("maxHp")) * 0.3)))) and (_value(p_e.get("y")) < _value((v_WALL_TOP - 146)))):
			_change(p_e, "y", "+=", (p_dt * 80))
	if _ok(_includes([14, 15, 18, 26, 27], v_id)):
		return false
	var v_stationary = (_last if _test(p_e.get("boss")) else p_e.get("captain"))
	var v_stance = (265 if _ok((_same(v_id, 37))) else (223 if _ok((_same(v_id, 25))) else 204))
	if ((((not _ok(p_blind)) and (not _ok(p_e.get("telegraph")))) and (_value(p_e.get("nextArt")) <= _value(v_t))) and ((not _ok(v_stationary)) or (_value(p_e.get("y")) >= _value(v_stance)))):
		v_prepareArt(p_e)
	if _ok(p_e.get("telegraph")):
		v_resolveArt(p_e, p_e.get("telegraph"))
	return ("hold" if _ok((_last if _test(((_value(p_e.get("y")) >= _value(v_stance)) if _test(v_stationary) else _last)) else (p_e.get("telegraph") if _test((_same(v_id, 21))) else _last))) else false)

func v_legalRampart(p_p: Variant = null):
	return ((_value(p_p.get("y")) < _value(v_WALL_TOP)) if _test(((_value(p_p.get("y")) >= _value((v_WALL_TOP / float(2)))) if _test(((_value(p_p.get("x")) <= _value((v_RIGHT - 200))) if _test(((_value(p_p.get("x")) >= _value(_plus(v_LEFT, 200))) if _test(((not _ok(p_p.get("cancel"))) if _test(p_p) else _last)) else _last)) else _last)) else _last)) else _last)

func v_entryBounds(e:Dictionary):
	if not v_ingress:v_measureIngress()
	var r:float=e.radius*v_modelScale*part_campaign_1674(e)
	var pad=maxf(r*(2.12 if v_isWinged(e.skin) else 2.08),e.radius+14.)
	var lo:float=v_LEFT+e.radius
	var hi:float=v_RIGHT-e.radius
	if not v_airborne(e):
		var lane=v_terrainLane(v_mapChapter(),e.y,v_footRadius(e))
		lo=maxf(lo,lane.lo)
		hi=minf(hi,lane.hi)
	var spread=clampf((e.y-v_ingress.bottom-3.5*r-12.)/100.,0.,1.)
	lo+=maxf(0.,v_ingress.left+pad-lo)*(1.-spread)
	if e.y+1.25*r>v_ingress.foot:lo=maxf(lo,v_ingress.store+pad)
	hi=minf(hi,v_ingress.right-pad)
	if lo>hi:return {"lo":v_W*.5,"hi":v_W*.5}
	return {"lo":lo,"hi":hi}

func v_constrainEntry(e:Dictionary):
	if not e.get("entrant") or e.get("part"):return
	var flying=v_airborne(e)
	e.y=clampf(e.y,24. if flying else v_groundStart(e),v_enemyFront(e))
	var limits=v_entryBounds(e)
	e.x=clampf(e.x,limits.lo,limits.hi)
	if not flying:e.x=v_avoidRidge(e,e.x,limits.lo,limits.hi)

static func depth_before(a,b):
	return a[1]<b[1]

# Screen-space lanes already account for the terrain and the unit's feet.
# Distribute new arrivals laterally. Prefer the open side of ridges and
# never pull a planted sieger off its target or move an immobilised unit.
func separate_ground(enemies:Array,dt:float):
	if enemies.size()<2 or dt<=0.:return
	var buckets={}
	var now=v_game.time
	# Resolve the most constrained feet first so the crowd fans out from
	# the ridge rather than exchanging places through one another.
	var order=[]
	var ridge=v_terrainX(767) if v_mapChapter()==0 else -1000.
	for e in enemies:
		if not e.get("entrant") or e.get("part") or v_airborne(e) or e.hp<=0:continue
		var fixed_pos=e.get("siegingGate") or e.get("fuse")!=null or e.get("rootUntil",0.)>now or v_stunned(e)
		var priority=-1. if fixed_pos else (minf(absf(e.x-ridge),minf(e.x-v_LEFT,v_RIGHT-e.x)) if e.y<172. else 700.+order.size())
		order.append([e,priority])
	order.sort_custom(depth_before)
	for item in order:
		var e=item[0]
		var band=floori(e.y/48.)
		if item[1]>=0.:
			var origin:float=e.x
			var left=origin
			var right=origin
			var intervals:Array[Vector2]=[]
			# Find the two edges of the connected set of blocked positions.
			# A single push away from a neighbour can otherwise undo the last push.
			for k in range(band-1,band+2):
				if not buckets.has(k):continue
				for other in buckets[k]:
					var span:float=e.radius+other.radius+1.
					var dy:float=e.y-other.y
					if absf(dy)>=span or absf(origin-other.x)>span+84.:continue
					var gap=sqrt(span*span-dy*dy)
					intervals.append(Vector2(other.x-gap,other.x+gap))
			for pass_id in intervals.size():
				var changed=false
				for gap in intervals:
					if gap.x<left and left<gap.y:
						left=gap.x
						changed=true
					if gap.x<right and right<gap.y:
						right=gap.y
						changed=true
				if not changed:break
			if left<origin or right>origin:
				var bounds=v_entryBounds(e)
				var target=origin
				for x in [left,right]:
					if x<bounds.lo or x>bounds.hi:continue
					if e.y<172. and v_mapChapter()==0 and (origin-v_terrainX(767))*(x-v_terrainX(767))<0:continue
					if absf(v_avoidRidge(e,x,bounds.lo,bounds.hi)-x)>.001:continue
					if target==origin or absf(x-origin)<absf(target-origin):target=x
				var movement=84. if now-e.get("arrivedAt",-10.)<.05 else 140.*dt
				e.x=move_toward(origin,target,movement)
		if not buckets.has(band):buckets[band]=[]
		buckets[band].append(e)

func v_performanceLog():
	if (not _same(_read(v_game.get("pressure"), "wave"), v_game.get("wave"))):
		v_game["pressure"] = {"wave": v_game.get("wave"), "delta": (0 if _ok((_value(v_game.get("wave")) < _value(10))) else (_last if _defined(_read(v_game.get("pressure"), "delta")) else 0)), "wounds": 0, "gate": 0, "lastArrival": null, "cleared": null}
	return v_game.get("pressure")

# A fortification is not the central gate. Reject flank and behind-wall hits.
func v_gateHit(p_amount: Variant = null, p_point: Variant = null):
	if (((not _ok(p_point)) or (not _ok(v_inGateMouth(p_point.get("x"))))) or (not ((_value(p_point.get("y")) >= _value((v_WALL_TOP - 84))) and (_value(p_point.get("y")) <= _value(_plus(v_WALL_TOP, 8)))))):
		return false
	var v_loss = min(v_game.get("gate"), max(1, (p_amount - _value(v_game.get("siege").get("wallArmor")))))
	_change(v_performanceLog(), "gate", "+=", v_loss)
	_change(v_game, "gate", "-=", v_loss)
	v_game["gateHitAt"] = v_game.get("time")
	_invoke(v_soundscape.get("play"), ["gate"])
	return true

# Render events live for one outer frame, outside the serialised game.
const Mouth=preload("res://ingress.gd")
var ground_entries:Array[Vector3]=[]

func v_prepareArrival(p_first: Variant = null):
	var v_log = v_performanceLog()
	v_log["lastArrival"] = v_game.get("time")
	var v_j = p_first
	while (_value(v_j) < _value(_length(v_game.get("enemies")))):
		var v_e = _read(v_game.get("enemies"), v_j)
		v_e["entrant"] = true
		v_e["arrivedAt"]=v_game.time
		Mouth.place(self,v_e)
		Director.arrive(self,v_e)
		if _ok(v_log.get("delta")):
			v_e["maxHp"] = _write(v_e, "hp", max(1, roundi((_value((_value(v_e.get("maxHp")) * _value(_plus(100, v_log.get("delta"))))) / float(100)))))
		v_j += 1

func v_nextPressure():
	var v_log = v_performanceLog()
	var v_next = _plus(v_game.get("wave"), 1)
	if ((_value(v_next) < _value(10)) or (_same(v_log.get("lastArrival"), null))):
		return 0
	var v_injury = (_value(v_log.get("wounds")) / float(_value(v_game.get("player").get("maxHp"))))
	var v_finish = (_value((_last if _defined(v_log.get("cleared")) else v_game.get("time"))) - _value(v_log.get("lastArrival")))
	var v_boss = (not _same(_read(v_waves, v_game.get("wave")).get("kind"), "normal"))
	var v_danger = (_last if _test((_value(v_game.get("player").get("hp")) < _value((_value(v_game.get("player").get("maxHp")) * 0.3)))) else (_value(v_game.get("gate")) < _value(30)))
	var v_hard = (_last if _test((_last if _test((_last if _test(v_danger) else (_value(v_injury) >= _value(0.32)))) else (_value(v_log.get("gate")) >= _value(7)))) else (_value(v_finish) > _value((24 if _ok(v_boss) else 14))))
	var v_easy = ((_value(v_game.get("gate")) >= _value(65)) if _test(((_value(v_game.get("player").get("hp")) >= _value((_value(v_game.get("player").get("maxHp")) * 0.65))) if _test(((_value(v_finish) <= _value((12 if _ok(v_boss) else 6))) if _test(((_value(v_injury) <= _value(0.1)) if _test((not _ok(v_log.get("gate")))) else _last)) else _last)) else _last)) else _last)
	var v_step = ((-6) if _ok(v_hard) else (4 if _ok(v_easy) else (_value((-sign(v_log.get("delta")))) * _value(min(2, abs(v_log.get("delta")))))))
	return clamp(_plus(v_log.get("delta"), v_step), (-18), 24)

func v_beginNextWave(p_delta: Variant = null):
	if p_delta == null: p_delta = v_nextPressure()
	Director.close_wave(v_game)
	_bump(v_game, "wave", 1, false)
	_write(v_performanceLog(), "delta", p_delta)

func v_segmentEntry(p_x: Variant = null, p_y: Variant = null, p_dx: Variant = null, p_dy: Variant = null, p_p: Variant = null, p_r: Variant = null):
	var v_ax = (_value(p_p.get("x")) - p_x)
	var v_ay = (_value(p_p.get("y")) - p_y)
	var v_c = (_plus((v_ax * v_ax), (v_ay * v_ay)) - (p_r * p_r))
	if (_value(v_c) <= _value(0)):
		return 0
	var v_d = _plus((p_dx * p_dx), (p_dy * p_dy))
	var v_b = _plus((v_ax * p_dx), (v_ay * p_dy))
	if (((not _ok(v_d)) or (_value(v_b) <= _value(0))) or (_value((v_b * v_b)) < _value((v_d * v_c)))):
		return INF
	return ((v_b - sqrt(max(0, ((v_b * v_b) - (v_d * v_c))))) / float(v_d))

func v_lineEntry(p_b: Variant = null, p_dx: Variant = null, p_dy: Variant = null, p_a: Variant = null, p_z: Variant = null):
	var v_px = (_value(p_z.get("x")) - _value(p_a.get("x")))
	var v_py = (_value(p_z.get("y")) - _value(p_a.get("y")))
	var v_D = ((p_dx * v_py) - (p_dy * v_px))
	if (not _ok(v_D)):
		return INF
	var v_x = (_value(p_a.get("x")) - _value(p_b.get("x")))
	var v_y = (_value(p_a.get("y")) - _value(p_b.get("y")))
	var v_t = (((v_x * v_py) - (v_y * v_px)) / float(v_D))
	var v_u = (((v_x * p_dy) - (v_y * p_dx)) / float(v_D))
	return (v_t if _ok(((_value(v_u) <= _value(1)) if _test(((_value(v_u) >= _value(0)) if _test((_value(v_t) >= _value(0))) else _last)) else _last)) else INF)

func v_shotEnd(p_p: Variant = null, p_element: Variant = null, p_vx: Variant = null, p_vy: Variant = null, p_size: Variant = null, p_melee: Variant = null):
	if p_vx == null: p_vx = 0
	if p_vy == null: p_vy = 1
	if p_size == null: p_size = 49
	if p_melee == null: p_melee = false
	var v_ends = _ensure(v_game, "shotEnds", [])
	if (_value(_length(v_ends)) >= _value(48)):
		_shift(v_ends)
	_push(v_ends, [{"x": p_p.get("x"), "y": p_p.get("y"), "m": (_bits(1) << _bits((_last if _defined(p_element) else 0))), "angle": atan2(p_vy, p_vx), "size": p_size, "melee": p_melee, "at": v_game.get("time")}])

func part_moveHostileShot_134225(p_q, p_label, p_t, from_limit, from_hit, from_kind):
	if (((_value(p_t) < _value(0)) or (_value(p_t) > _value(from_limit[0]))) or (_ok(from_hit[0]) and (_same(p_t, from_limit[0])))):
		return null
	from_hit[0] = p_q
	from_kind[0] = p_label
	from_limit[0] = p_t

func part_moveHostileShot_134343(p_unit, p_label, p_r, from_b, from_dx, from_dy, from_consider):
	if (_value(p_unit.get("hp")) > _value(0)):
		_invoke(from_consider, [p_unit, p_label, v_segmentEntry(from_b.get("x"), from_b.get("y"), from_dx, from_dy, p_unit, _plus(p_r, from_b.get("r")))])

# Swept segment, resolving only the earliest intersection.
func v_moveHostileShot(p_b: Variant = null, p_dt: Variant = null):
	if _ok(p_b.get("spent")):
		return null
	var v_s = v_game.get("siege")
	var v_p = v_game.get("player")
	var v_dx = (_value(p_b.get("vx")) * p_dt)
	var v_dy = (_value(p_b.get("vy")) * p_dt)
	var v_limit = [1]
	var v_hit = [null]
	var v_kind = [null]
	var v_consider = part_moveHostileShot_134225.bind(v_limit, v_hit, v_kind)
	var v_circle = part_moveHostileShot_134343.bind(p_b, v_dx, v_dy, v_consider)
	if (_value(v_s.get("fence")) > _value(0)):
		var v_y = (v_WALL_TOP - 47)
		var v_w = _plus(11, p_b.get("r"))
		var v_t = (0 if _ok((_value(abs((_value(p_b.get("y")) - v_y))) <= _value(v_w))) else ((_value((_value((v_y - _value(p_b.get("y")))) - (sign(v_dy) * v_w))) / float(v_dy)) if _ok(v_dy) else INF))
		if ((_value(v_t) >= _value(0)) and (_value(v_t) <= _value(1))):
			_invoke(v_consider, [{"kind": "fence", "x": _plus(p_b.get("x"), (v_dx * v_t)), "y": v_y, "hp": v_s.get("fence")}, "fort", v_t])
	for u_134663 in _items(v_s.get("towers")):
		var v_tower = u_134663
		_invoke(v_circle, [v_tower, "fort", 11])
	if (_same(v_s.get("role"), 3)):
		for u_134732 in _items(v_s.get("units")):
			var v_unit = u_134732
			_invoke(v_circle, [v_unit, "fort", 11])
	for u_134784 in _items(v_s.get("clones")):
		var v_clone = u_134784
		_invoke(v_circle, [v_clone, "echo", 12])
	if (not _ok(_read(p_b.get("source"), "boss"))):
		if (_same(v_s.get("role"), 2)):
			for u_134878 in _items(v_s.get("units")):
				var v_trap = u_134878
				if _ok(v_mineBlocks(v_trap)):
					_invoke(v_consider, [v_trap, "parry", v_segmentEntry(p_b.get("x"), p_b.get("y"), v_dx, v_dy, v_trap, _plus(v_blastRadius(v_trap), p_b.get("r")))])
		var v_v = v_game.get("devices")
		if ((_value(_read(v_v.get("thread"), "end")) > _value(v_game.get("time"))) and (_value(v_v.get("thread").get("charges")) > _value(0))):
			_invoke(v_consider, [v_v.get("thread"), "thread", v_lineEntry(p_b, v_dx, v_dy, v_v.get("thread").get("a"), v_v.get("thread").get("b"))])
		if (_value(_read(v_v.get("shade"), "end")) > _value(v_game.get("time"))):
			_invoke(v_circle, [v_v.get("shade"), "shade", 18])
		if ((_value(_read(v_v.get("bridge"), "end")) > _value(v_game.get("time"))) and (_value(v_v.get("bridge").get("charges")) > _value(0))):
			_invoke(v_consider, [v_v.get("bridge"), "bridge", v_lineEntry(p_b, v_dx, v_dy, v_v.get("bridge").get("a"), v_v.get("bridge").get("b"))])
	_invoke(v_circle, [v_p, "hero", 12])
	var v_x = p_b.get("x")
	var v_y_loc18 = p_b.get("y")
	_change(p_b, "x", "+=", (v_dx * v_limit[0]))
	_change(p_b, "y", "+=", (v_dy * v_limit[0]))
	if (not _ok(v_hit[0])):
		v_checkDodge(p_b, v_x, v_y_loc18)
		return null
	p_b["spent"] = true
	v_shotEnd(p_b, p_b.get("element"), p_b.get("vx"), p_b.get("vy"))
	if (_same(v_kind[0], "fort")):
		v_registerContact(v_hit[0], (_bits(1) << _bits(p_b.get("element"))), false, null, true)
		v_damageFort(v_hit[0], p_b.get("damage"))
	else:
		if (_same(v_kind[0], "parry")):
			v_interceptAt(p_b, v_hit[0])
		else:
			if ((_same(v_kind[0], "thread")) or (_same(v_kind[0], "bridge"))):
				Weave.record(v_game,"風眼織機" if v_kind[0]=="thread" else "雙塔金橋","control",1)
				_bump(v_hit[0], "charges", -1, false)
				_invoke(v_soundscape.get("play"), ["block"])
			else:
				if (_same(v_kind[0], "shade")):
					_bump(v_hit[0], "hp", -1, false)
					_invoke(v_soundscape.get("play"), ["block"])
				else:
					if (_same(v_kind[0], "echo")):
						if _ok(v_hurtActor(v_hit[0], p_b.get("damage"), p_b.get("source"))):
							v_registerContact(v_hit[0], (_bits(1) << _bits(p_b.get("element"))), false, null, true)
					else:
						if (not _ok(v_absorbShot(p_b))):
							if ((not _ok(v_phaseActive.call())) and (_value(v_p.get("invulnerable")) <= _value(0))):
								v_registerContact(v_p, (_bits(1) << _bits(p_b.get("element"))), false, null, true)
							v_damagePlayer(p_b.get("damage"), p_b.get("source"))

func part_campaign_136151(p_n):
	return _plus(_plus("一對標記首名敵人的位置。下手三條從印記散射，射程 +", (25 * p_n)), "。")

func part_campaign_136217(p_n):
	return _plus(_plus("相連兩手主元素不同，在兩個瞄準點之間織風線，3 秒內擋 ", _plus(1, p_n)), " 發普通敵彈。")

func part_campaign_136291(p_n):
	return _plus(_plus("單張或一對後接五張牌，向目標附近射出火、水兩彈，各造成 ", _plus(10, (5 * p_n))), "% 波次威力。")

func part_campaign_136367(p_n):
	return _plus(_plus("蛇結束時，在尾端 110 範圍拉回敵人 ", _plus(30, (p_n * 10))), " 距離。全場天候除外。")

func part_campaign_136439(p_n):
	return _plus(_plus("每章首次致命傷時浴火重生，保留 ", _plus(10, (5 * p_n))), " HP，清除身邊 120 距離內的普通敵彈。")

func part_campaign_136519(p_n):
	return _plus(_plus("同花清彈後凍住新普通敵彈至效果結束，持續 ", (_plus(5, p_n) / float(10))), " 秒。冷卻 6 秒。")

func part_campaign_136584(p_n):
	return _plus(_plus("走滿 220 距離後，下一手牌沿走過的路徑發出震波，擊退附近敵人 ", _plus(35, (p_n * 8))), "。")

func part_campaign_136660(p_n):
	return _plus(_plus("連出三種不同牌型，向最靠城的三敵各降一星，造成 ", _plus(16, (p_n * 5))), "% 波次威力後重新累積。")

func part_campaign_136739(p_n):
	return _plus(_plus("出四條時在城前留下熔碑，4 秒內首名踏入的敵人引爆 100 範圍熔岩，造成 ", _plus(28, (p_n * 8))), "% 波次威力。")

func part_campaign_136825(p_n):
	return _plus(_plus("連續施放四種不同主元素，回復 1 MP 及 ", _plus(3, (p_n * 2))), " HP，隨後重奏。")

func part_campaign_136897(p_n):
	return _plus(_plus("受傷時在自己前方 144 範圍生出荊棘，定身 ", (_plus(6, (p_n * 2)) / float(10))), " 秒。冷卻 5 秒。")

func part_campaign_136977(p_n):
	return _plus(_plus("打出骷髏時在城牆前架金橋，4 秒內阻截 ", _plus(2, p_n)), " 發普通敵彈。")

func part_campaign_137137(from_id):
	return (not _ok(_read(v_game.get("devices").get("levels"), from_id)))

func part_campaign_137175(p_n, from_id):
	_write(v_game.get("devices").get("levels"), from_id, p_n)

func part_campaign_137060(arg0, p_i):
	var u_137061 = arg0
	var v_id = _read(u_137061,0)
	var v_name = _read(u_137061,1)
	var v_family = _read(u_137061,2)
	var v_describe = _read(u_137061,3)
	return {"name": v_name, "family": v_family, "describe": v_describe, "icon": _plus(32, p_i), "available": part_campaign_137137.bind(v_id), "apply": part_campaign_137175.bind(v_id)}

func part_campaign_138055(arg0, p_i):
	var u_138056 = arg0
	var v_passive = _read(u_138056,0)
	var v_name = _read(u_138056,1)
	var v_effect = _read(u_138056,2)
	var v_stats = _read(u_138056,3)
	return _combine([{"passive": v_passive, "name": v_name, "effect": v_effect}, v_stats, {"treasury": _plus(p_i, 12), "rarity": _read(["普通", "精良", "稀有", "史詩"], _mod(p_i, 4)), "slot": _read(["weapon", "armor", "charm"], floori((p_i / float(4))))}])

func v_rewardFamily(p_o: Variant = null):
	if p_o.has("category"):return Bazaar.FAMILIES[p_o.category]
	if _ok(p_o.get("family")):
		return p_o.get("family")
	if _ok(_includes(["戰塔", "炮塔", "城防工事", "城門補給站", "戰地工箱"], p_o.get("name"))):
		return "守城"
	if _ok(_includes(["魔力泉源", "護身藥囊", "潮汐水印"], p_o.get("name"))):
		return "回復"
	if _ok(_includes(["聚能", "法術連擊", "透支稜鏡", "棄火風箱"], p_o.get("name"))):
		return "爆發"
	if _ok(_includes(["三環消矢", "蛇紋鐵尺", "鎮石印", "逆風羽印"], p_o.get("name"))):
		return "控場"
	if ((_value(p_o.get("icon")) >= _value(20)) and (_value(p_o.get("icon")) < _value(24))):
		return _plus("元素", p_o.get("icon"))
	return p_o.get("name")

func part_nextChoice_138850(p_p):
	return v_rewardFamily(_read(v_rewards, p_p.get("id")))

func part_nextChoice_139121(p_a, from_o):
	return (_same(p_a.get("name"), from_o.get("name")))

func part_nextChoice_138971(p_o, p_i, from_eligible, from_families, from_recent, from_best, from_score):
	if (not _ok(_invoke(from_eligible, [p_o]))):
		return null
	var v_cost = _plus(_plus((4 if _ok(_includes(from_families, v_rewardFamily(p_o))) else 0), (2 if _ok(_includes(from_recent, p_o.get("name"))) else 0)), (0.55 if _ok(_some(v_game.get("augments"), part_nextChoice_139121.bind(p_o))) else 0))
	if (_value(v_cost) < _value(from_score[0])):
		from_score[0] = v_cost
		from_best[0] = p_i

func v_nextChoice(p_options: Variant = null, p_eligible: Variant = null, p_partner: Variant = null, p_picks: Variant = null):
	if (_value(p_partner) >= _value(0)):
		return p_partner
	var v_families = _map(p_picks, part_nextChoice_138850)
	var v_recent = (_last if _test(v_game.get("devices").get("recent")) else [])
	var v_best = [(-1)]
	var v_score = [INF]
	_forEach(p_options, part_nextChoice_138971.bind(p_eligible, v_families, v_recent, v_best, v_score))
	return v_best[0]

func part_equipmentChoice_139356(p_o, from_slot, from_recent):
	return ((not _same(p_o.get("name"), _read(_read(v_game.get("siege"), from_slot), "name"))) if _test((not _ok(_includes(from_recent, p_o.get("name"))))) else _last)

func part_equipmentChoice_139466(p_o, from_recent):
	return (not _same(p_o.get("name"), _at(from_recent, (-1))))

func v_equipmentChoice(p_pool: Variant = null, p_slot: Variant = null):
	var v_history = _ensure(v_game.get("devices"), "gearHistory", {})
	var v_recent = _ensure(v_history, p_slot, [])
	var v_fresh = _filter(p_pool, part_equipmentChoice_139356.bind(p_slot, v_recent))
	var v_choices = (v_fresh if _ok(_length(v_fresh)) else _filter(p_pool, part_equipmentChoice_139466.bind(v_recent)))
	var v_bag = (v_choices if _ok(_length(v_choices)) else p_pool)
	var v_item = _read(v_bag, floori((v_runRandom() * _length(v_bag))))
	_push(v_recent, [v_item.get("name")])
	if (_value(_length(v_recent)) > _value(5)):
		_shift(v_recent)
	return v_item

func v_charging(p_e: Variant = null):
	return ((_last if _test((_last if _test((_last if _test((_last if _test(p_e.get("telegraph")) else (not _same(p_e.get("aimAngle"), null)))) else p_e.get("prayer"))) else (not _same(p_e.get("breachStart"), null)))) else (not _same(p_e.get("fuse"), null))) if _test(((not _ok(p_e.get("part"))) if _test((_value(p_e.get("hp")) > _value(0))) else _last)) else _last)

func part_relicEnemy_139965(p_e, from_key):
	return (v_charging(p_e) if _ok((_same(from_key, "bell"))) else v_airborne(p_e))

func v_relicEnemy(p_actor: Variant = null, p_gear: Variant = null, p_normal: Variant = null):
	var v_key = _read(p_gear.get("weapon"), "passive")
	if ((not _same(v_key, "bell")) and (not _same(v_key, "fork"))):
		return p_normal
	return (_last if _test(v_nearest(p_actor, _filter(v_game.get("enemies"), part_relicEnemy_139965.bind(v_key)), v_autoRange)) else p_normal)

func part_weaponTrick_140710(p_q, from_e):
	return (not _same(p_q, from_e))

func part_weaponTrick_140917(arg0):
	var u_140918 = arg0
	var v_x = _read(u_140918, "x")
	var v_y = _read(u_140918, "y")
	return {"x": v_x, "y": v_y}

func v_weaponTrick(p_weapon: Variant = null, p_actor: Variant = null, p_e: Variant = null, p_power: Variant = null, p_source: Variant = null):
	var v_d = (v_game.get("devices") if _ok((_same(p_actor, v_game.get("player")))) else p_actor)
	var v_t = v_game.get("time")
	match p_weapon.get("passive"):
		"bell":
			if _ok(v_charging(p_e)):
				p_e["bellUntil"] = _plus(v_t, 3)
				_invoke(v_soundscape.get("play"), ["chime"])
		"pearl":
			v_d["pearls"] = _mod(_plus((_last if _test(v_d.get("pearls")) else 0), 1), 4)
			if (not _ok(v_d.get("pearls"))):
				p_actor["mana"] = min(_plus(p_actor.get("mana"), 1), p_actor.get("maxMana"))
				v_addSparks(p_actor.get("x"), p_actor.get("y"), "#75efff", 7)
		"vine":
			if (_value(p_e.get("rootUntil")) > _value(v_t)):
				v_bolt(p_actor, p_e, (_value(p_weapon.get("damage")) * p_power), 2, 2, p_source)
			else:
				v_holdRoot(p_e, 0.8)
		"fork":
			v_d["forkCount"] = _mod(_plus((_last if _test(v_d.get("forkCount")) else 0), 1), 3)
			if (not _ok(v_d.get("forkCount"))):
				var v_points = ([p_actor, p_e] + _items(_slice(_filter(v_nearbyEnemies(p_e, 165, 4), part_weaponTrick_140710.bind(p_e)), 0, 2)))
				for u_140741 in _items(_slice(v_points, 1)):
					var v_q = u_140741
					v_downEnemy(v_q, (1.5 * _value((0.35 if _ok(v_q.get("boss")) else 1))))
					v_bolt(p_actor, v_q, (_value(p_weapon.get("damage")) * p_power), 3, null, p_source)
				v_game["techEffect"] = {"kind": "arc", "start": v_t, "points": _map(v_points, part_weaponTrick_140917)}

func v_holdRoot(p_e: Variant = null, p_seconds: Variant = null):
	p_e["rootUntil"] = max((_last if _test(p_e.get("rootUntil")) else 0), _plus(v_game.get("time"), ((p_seconds * v_controlScale(p_e)) * _value((0.35 if _ok(p_e.get("boss")) else 1)))))

func v_repel(p_e: Variant = null, p_amt: Variant = null):
	p_e["y"] = max(24, (_value(p_e.get("y")) - _value(((p_amt * v_controlScale(p_e)) * _value((0.35 if _ok(p_e.get("boss")) else 1))))))

func v_relicBurst(p_point: Variant = null, p_m: Variant = null, p_r: Variant = null):
	var v_bursts = _ensure(v_game.get("devices"), "bursts", [])
	if (_value(_length(v_bursts)) >= _value(16)):
		_shift(v_bursts)
	_push(v_bursts, [{"x": p_point.get("x"), "y": p_point.get("y"), "m": p_m, "r": p_r, "start": v_game.get("time")}])

func part_mendRelic_141494(p_a, p_b):
	return (_value((_value(p_a.get("hp")) / float(_value(p_a.get("maxHp"))))) - _value((_value(p_b.get("hp")) / float(_value(p_b.get("maxHp"))))))

func part_mendRelic_141464(p_t):
	return ((_value(p_t.get("hp")) < _value(p_t.get("maxHp"))) if _test((_value(p_t.get("hp")) > _value(0))) else _last)

func v_mendRelic():
	var v_s = v_game.get("siege")
	var v_forts = (_concat(v_s.get("towers"), [v_s.get("units")]) if _ok((_same(v_s.get("role"), 3))) else v_s.get("towers"))
	var v_fort = _read(_sort(_filter(v_forts, part_mendRelic_141464), part_mendRelic_141494), 0)
	if _ok(v_fort):
		v_fort["hp"] = min(v_fort.get("maxHp"), _plus(v_fort.get("hp"), 8))
		v_relicBurst(v_fort, 8, 64)
	else:
		v_game["gate"] = min(100, _plus(v_game.get("gate"), 1))
		v_relicBurst({"x": (v_W / float(2)), "y": v_WALL_TOP}, 4, 86)

func v_relicMove(p_travelled: Variant = null, p_dx: Variant = null):
	var v_d = v_game.get("devices")
	var v_p = v_game.get("player")
	var v_t = v_game.get("time")
	if (_ok(v_d.get("levels").get("wing")) and _ok(p_travelled)):
		var v_path = _ensure(v_d, "trail", [])
		var v_q = {"x": v_p.get("x"), "y": (v_WALL_TOP - 28)}
		if ((not _ok(_length(v_path))) or (_value(_dist(_at(v_path, (-1)), v_q)) > _value(15))):
			_push(v_path, [v_q])
			if (_value(_length(v_path)) > _value(16)):
				_shift(v_path)
		v_d["miles"] = min(220, _plus((_last if _test(v_d.get("miles")) else 0), p_travelled))
	if ((_same(_read(v_game.get("siege").get("armor"), "passive"), "boots")) and (_value(abs(p_dx)) > _value(0.01))):
		if ((_same(v_d.get("stepDir"), (-sign(p_dx)))) and (not (_value(v_d.get("iceReady")) > _value(v_t)))):
			var v_e = v_nearest(v_p, v_game.get("enemies"), 210)
			if _ok(v_e):
				v_d["iceReady"] = _plus(v_t, 4)
				v_holdRoot(v_e, 1)
				v_relicBurst(v_e, 2, 88)
		v_d["stepDir"] = sign(p_dx)

func v_relicHurt(p_taken: Variant = null):
	var v_d = v_game.get("devices")
	var v_lv = v_d.get("levels")
	var v_p = v_game.get("player")
	var v_t = v_game.get("time")
	if ((_same(_read(v_game.get("siege").get("armor"), "passive"), "plate")) and (not _ok(v_d.get("crystal")))):
		v_d["blood"] = _plus((_last if _test(v_d.get("blood")) else 0), p_taken)
	if (_value(v_d.get("blood")) >= _value(20)):
		v_d["crystal"] = true
		v_d["blood"] = 0
		v_relicBurst(v_p, 1, 77)
	if (_ok(v_lv.get("thorn")) and (not (_value(v_d.get("thornReady")) > _value(v_t)))):
		v_d["thornReady"] = _plus(v_t, 5)
		var v_zone = {"x": v_p.get("x"), "y": (v_WALL_TOP - 45)}
		for u_142628 in _items(v_nearbyEnemies(v_zone, 144)):
			var v_e = u_142628
			Weave.record(v_game,"荊棘王冠","control",1)
			v_holdRoot(v_e, (_value(_plus(6, (_value(v_lv.get("thorn")) * 2))) / float(10)))
		v_relicBurst(v_zone, 12, 240)
	var v_chapter = floori((_value(v_game.get("wave")) / float(10)))
	if ((_ok(v_lv.get("ash")) and (not _ok(v_p.get("hp")))) and (not _same(v_d.get("reborn"), v_chapter))):
		Weave.record(v_game,"不死鳥卵","hp",minf(v_p.maxHp,10+5*v_lv.ash))
		v_d["reborn"] = v_chapter
		v_p["hp"] = min(v_p.get("maxHp"), _plus(10, (5 * _value(v_lv.get("ash")))))
		for u_142875 in _items(v_game.get("bullets")):
			var v_b = u_142875
			if ((not _ok(_read(v_b.get("source"), "boss"))) and (_value(_dist(v_b, v_p)) <= _value(120))):
				v_b["spent"] = true
		v_relicBurst(v_p, 1, 215)
		_invoke(v_soundscape.get("play"), ["summon"])

func v_checkDodge(p_b: Variant = null, p_x: Variant = null, p_y: Variant = null):
	var v_p = v_game.get("player")
	var v_d = v_game.get("devices")
	if ((((not _same(_read(v_game.get("siege").get("armor"), "passive"), "cloak")) or (not _ok(v_p.get("moving")))) or (_value(v_d.get("shadeReady")) > _value(v_game.get("time")))) or _ok(_read(p_b.get("source"), "boss"))):
		return null
	if (((_value(p_y) < _value(v_p.get("y"))) and (_value(p_b.get("y")) >= _value(v_p.get("y")))) and (_value(abs((_value(p_b.get("x")) - _value(v_p.get("x"))))) < _value(46))):
		v_d["shade"] = {"x": (_value(v_p.get("x")) - _value((_value(sign((_value(v_p.get("x")) - _value(p_b.get("x"))))) * 28))), "y": (_value(v_p.get("y")) - 18), "hp": 1, "end": _plus(v_game.get("time"), 2)}
		v_d["shadeReady"] = _plus(v_game.get("time"), 5)

func v_absorbShot(p_b: Variant = null):
	if _ok(_read(p_b.get("source"), "boss")):
		return false
	var v_d = v_game.get("devices")
	if ((_same(_read(v_game.get("siege").get("armor"), "passive"), "padded")) and (not _same(v_d.get("savedWave"), v_game.get("wave")))):
		v_d["savedWave"] = v_game.get("wave")
	else:
		if ((_same(_read(v_game.get("siege").get("charm"), "passive"), "watch")) and _ok(v_d.get("guard"))):
			v_d["guard"] = false
		else:
			return false
	_invoke(v_soundscape.get("play"), ["block"])
	v_relicBurst(v_game.get("player"), 2, 84)
	return true

# Preserve partial points in the units of existing run saves.
const MANA_UNIT=0.92
const MANA_STILL_SECONDS=0.8
const MANA_MOVE_SECONDS=1.2
func natural_mana(dt,resting,stats,gear):
	var interval=MANA_STILL_SECONDS if resting else MANA_MOVE_SECONDS
	var bonus=stats.get("manaRegen",0.)+_number(_read(gear.get("charm"),"regen"))
	return dt*MANA_UNIT*(1.+bonus)/interval

func v_overflowMana(p_dt: Variant = null):
	var v_d = v_game.get("devices")
	var v_p = v_game.get("player")
	if ((not _same(_read(v_game.get("siege").get("charm"), "passive"), "watch")) or _ok(v_d.get("guard"))):
		return null
	v_d["overflow"]=v_d.get("overflow",0.)+natural_mana(p_dt,not v_p.get("moving"),v_game,v_game.siege)
	if v_d.overflow+1e-9>=MANA_UNIT*3:
		v_d["overflow"] = 0
		v_d["guard"] = true
		v_relicBurst(v_p, 2, 75)

func part_treasureCast_144232(p_e, from_cast):
	return (v_spellOverlaps(from_cast, p_e) if _test(((not _ok(p_e.get("part"))) if _test((_value(p_e.get("hp")) > _value(0))) else _last)) else _last)

func part_treasureCast_144208(from_cast):
	return _filter(v_game.get("enemies"), part_treasureCast_144232.bind(from_cast))

func part_treasureCast_144766(p_a, p_b, from_origin):
	return (_dist(from_origin, p_a) - _dist(from_origin, p_b))

func part_treasureCast_145735(p_q, from_e):
	return (_value(_dist(p_q, from_e)) < _value(92))

func part_treasureCast_145813(p__, p_i):
	return (_same(_mod(p_i, 3), 0))

func part_treasureCast_146082(p_a, p_b):
	return (_value(p_b.get("y")) - _value(p_a.get("y")))

func part_treasureCast_146066(p_e):
	return (_value(p_e.get("hp")) > _value(0))

func part_treasureCast_147086():
	return _plus(floori((v_runRandom() * 6)), 1)

func v_treasureCast(p_cast: Variant = null, p_type: Variant = null, p_cards: Variant = null):
	var v_d = v_game.get("devices")
	var v_lv = v_d.get("levels")
	var v_t = v_game.get("time")
	var v_p = v_game.get("player")
	var u_144069 = p_cast
	var v_point = _read(u_144069, "point")
	var v_element = _read(u_144069, "element")
	var v_origin = _read(u_144069, "origin")
	var v_angle = _read(u_144069, "angle")
	var v_reach = _read(u_144069, "reach")
	var v_aim = {"x": v_point.get("x"), "y": v_point.get("y")}
	var v_scale = (_value((v_ordinaryHealth() * _value(v_game.get("power")))) / float(100))
	var v_contact = part_treasureCast_144208.bind(p_cast)
	for u_144282 in _items(v_game.get("enemies")):
		var v_e = u_144282
		if ((((not (_value(v_e.get("bellUntil")) > _value(v_t))) or (not _ok(v_spellOverlaps(p_cast, v_e)))) or _ok(v_e.get("captain"))) or _ok(v_e.get("boss"))):
			continue
		v_e["bellUntil"] = 0
		v_e["aimAngle"] = null
		v_e["shot"] = max(v_e.get("shot"), (1.5 * v_controlScale(v_e)))
		v_e["lockedFan"] = null
		v_e["telegraph"] = null
		v_e["nextArt"] = _plus(v_t, (1.4 * v_controlScale(v_e)))
		if _ok(v_e.get("prayer")):
			v_e["prayer"] = null
			v_e["nextPrayer"] = _plus(v_t, 5)
		if (not _same(v_e.get("breachStart"), null)):
			v_interruptBreach(v_e)
		v_e["fuse"] = null
		v_relicBurst(v_e, 4, 80)
	if _ok(v_lv.get("relay")):
		v_d["portal"] = null
		if (_same(p_type, "pair")):
			var v_lead = _read(_sort(_invoke(v_contact, []), part_treasureCast_144766.bind(v_origin)), 0)
			if _ok(v_lead):
				Weave.record(v_game,"借位法陣")
				v_d["portal"] = {"x": v_lead.get("x"), "y": v_lead.get("y")}
	if (((_ok(v_lv.get("loom")) and _ok(v_d.get("previous"))) and (not _same(v_d.get("previous").get("element"), v_element))) and (_value(_dist(v_d.get("previous"), v_aim)) > _value(24))):
		v_d["thread"] = {"a": v_d.get("previous"), "b": v_aim, "end": _plus(v_t, 3), "charges": _plus(1, v_lv.get("loom"))}
	if ((_ok(v_lv.get("masks")) and (_same(_length(p_cards), 5))) and (_value(_read(v_d.get("previous"), "count")) <= _value(2))):
		var v_near = v_nearbyEnemies(v_aim, 170, 2)
		var v_i = 0
		while (_value(v_i) < _value(2)):
			var v_e_loc16 = (_last if _test(_read(v_near, v_i)) else _read(v_near, 0))
			if (_value(_read(v_e_loc16, "hp")) > _value(0)):
				v_relicBurst(v_e_loc16, (_bits(1) << _bits(v_i)), 75)
				v_strike(v_e_loc16, (_value((v_scale * _value(_plus(10, (5 * _value(v_lv.get("masks"))))))) * _plus(1, v_affinityFor(v_i, v_e_loc16))), _read(v_elements, v_i).get("light"), 0, "晝夜雙面")
			v_i += 1
	if ((_ok(v_lv.get("ouro")) and (_same(p_type, "straight"))) and (not _ok(v_fieldType(p_type, p_cards)))):
		v_d["ring"] = {"x": _plus(v_origin.get("x"), (v_reach * cos(v_angle))), "y": _plus(v_origin.get("y"), (v_reach * sin(v_angle))), "at": _plus(v_t, 0.34)}
	if ((_ok(v_lv.get("glass")) and (_same(p_type, "flush"))) and (not (_value(v_d.get("freezeReady")) > _value(v_t)))):
		Weave.record(v_game,"凝時沙漏")
		v_d["freezeReady"] = _plus(v_t, 6)
		# The flush already dispelled the previous salvo. This window is shared
		# by subsequent ordinary projectiles, not renewed by each projectile.
		v_d["glassEnd"] = v_t + (5. + v_lv.glass)*.1
		_invoke(v_soundscape.get("play"), ["shard"])
	if (_ok(v_lv.get("wing")) and (_value(v_d.get("miles")) >= _value(220))):
		for u_145691 in _items(v_game.get("enemies")):
			var v_e_loc18 = u_145691
			if _ok(_some(v_d.get("trail"), part_treasureCast_145735.bind(v_e_loc18))):
				Weave.record(v_game,"踏風輪","control",1)
				v_repel(v_e_loc18, _plus(35, (_value(v_lv.get("wing")) * 8)))
		for u_145783 in _items(_filter(v_d.get("trail"), part_treasureCast_145813)):
			var v_q = u_145783
			v_relicBurst(v_q, 8, 89)
		v_d["miles"] = 0
		v_d["trail"] = []
	if _ok(v_lv.get("codex")):
		_ensure(v_d, "types", [])
		if _ok(_includes(v_d.get("types"), p_type)):
			v_d["types"] = []
		_push(v_d.get("types"), [p_type])
		if (_same(_length(v_d.get("types")), 3)):
			v_d["types"] = []
			for u_146031 in _items(_slice(_sort(_filter(v_game.get("enemies"), part_treasureCast_146066), part_treasureCast_146082), 0, 3)):
				var v_e_loc20 = u_146031
				v_relicBurst(v_e_loc20, 15, 96)
				v_strike(v_e_loc20, (v_scale * _value(_plus(16, (_value(v_lv.get("codex")) * 5)))), "#f7ccff", 0, "群星手札")
	if (_ok(v_lv.get("pillar")) and (_same(p_type, "four"))):
		v_d["beacon"] = {"x": v_p.get("x"), "y": (v_WALL_TOP - 65), "end": _plus(v_t, 4)}
	if _ok(v_lv.get("harp")):
		_ensure(v_d, "song", [])
		if _ok(_includes(v_d.get("song"), v_element)):
			v_d["song"] = []
		_push(v_d.get("song"), [v_element])
		if (_same(_length(v_d.get("song")), 4)):
			v_d["song"] = []
			Weave.record(v_game,"月弦回音","hp",minf(v_p.maxHp-v_p.hp,3+v_lv.harp*2))
			Weave.record(v_game,"月弦回音","mp",minf(v_p.maxMana-v_p.mana,1),false)
			v_p["hp"] = min(v_p.get("maxHp"), _plus(_plus(v_p.get("hp"), 3), (_value(v_lv.get("harp")) * 2)))
			v_p["mana"] = min(v_p.get("maxMana"), _plus(v_p.get("mana"), 1))
			v_relicBurst(v_p, 8, 116)
			_invoke(v_soundscape.get("play"), ["harp"])
	if (_ok(v_lv.get("bridge")) and (_same(p_type, "house"))):
		v_d["bridge"] = {"a": {"x": max(v_LEFT, (_value(v_p.get("x")) - 177)), "y": (v_WALL_TOP - 29)}, "b": {"x": min(v_RIGHT, _plus(v_p.get("x"), 177)), "y": (v_WALL_TOP - 29)}, "end": _plus(v_t, 4), "charges": _plus(2, v_lv.get("bridge"))}
	if (_ok(v_d.get("crystal")) and (_same(_read(v_game.get("siege").get("armor"), "passive"), "plate"))):
		v_d["crystal"] = false
		for u_146808 in _items(v_nearbyEnemies(v_aim, 132)):
			var v_e_loc21 = u_146808
			v_repel(v_e_loc21, 72)
		v_relicBurst(v_aim, 1, 180)
	var v_charm = _read(v_game.get("siege").get("charm"), "passive")
	if (_same(v_charm, "beetle")):
		v_d["beetle"] = _mod(_plus((_last if _test(v_d.get("beetle")) else 0), 1), 5)
		if (not _ok(v_d.get("beetle"))):
			v_mendRelic()
	if ((_same(v_charm, "dice")) and (_same(p_type, "pair"))):
		var v_rolls = _map([0, 1], part_treasureCast_147086)
		var v_victims = v_nearbyEnemies(v_aim, 170, 2)
		for u_147168 in _items(v_rolls):
			var v_r = u_147168
			if ((_same(_mod(v_r, 2), 0)) and _ok(_length(v_victims))):
				var v_e_loc26 = _shift(v_victims)
				v_baseEffect(v_e_loc26, 0, v_game.get("power"))
				v_relicBurst(v_e_loc26, 1, 65)
		if (_same(_read(v_rolls, 0), _read(v_rolls, 1))):
			v_p["mana"] = min(v_p.get("maxMana"), _plus(v_p.get("mana"), 1))
		v_showNotice(_plus("雙焰骰　", _join(v_rolls, " · ")), 0.86)
	v_d["previous"] = _combine([v_aim, {"element": v_element, "count": _length(p_cards)}])

func part_tickRelics_147565(p_f, from_t):
	return (_value((from_t - _value(p_f.get("start")))) < _value(0.51))

func v_tickRelics():
	var v_d = v_game.get("devices")
	var v_t = v_game.get("time")
	if _ok(v_d.get("bursts")):
		v_d["bursts"] = _filter(v_d.get("bursts"), part_tickRelics_147565.bind(v_t))
	if (_ok(v_d.get("ring")) and (_value(v_t) >= _value(v_d.get("ring").get("at")))):
		var v_p = v_d.get("ring")
		v_d["ring"] = null
		for u_147648 in _items(v_nearbyEnemies(v_p, 110)):
			var v_e = u_147648
			var v_amt = min(1, (_value((_value((_value(_plus(30, (10 * _value(v_d.get("levels").get("ouro"))))) * v_controlScale(v_e))) * _value((0.35 if _ok(v_e.get("boss")) else 1)))) / float((_last if _test(_dist(v_p, v_e)) else 1))))
			v_e["x"] = clamp(_plus(v_e.get("x"), (_value((_value(v_p.get("x")) - _value(v_e.get("x")))) * v_amt)), _plus(v_LEFT, v_e.get("radius")), (v_RIGHT - _value(v_e.get("radius"))))
			v_e["y"] = clamp(_plus(v_e.get("y"), (_value((_value(v_p.get("y")) - _value(v_e.get("y")))) * v_amt)), 24, (v_WALL_TOP - 9))
		v_relicBurst(v_p, 8, 174)
	if ((_value(_read(v_d.get("beacon"), "end")) > _value(v_t)) and _ok(v_nearest(v_d.get("beacon"), v_game.get("enemies"), 45))):
		var v_p_loc5 = v_d.get("beacon")
		v_d["beacon"] = null
		v_relicBurst(v_p_loc5, 5, 215)
		for u_148055 in _items(v_nearbyEnemies(v_p_loc5, 100)):
			var v_e_loc6 = u_148055
			v_markImpact(v_e_loc6, 5)
			v_strike(v_e_loc6, (_value((_value((v_ordinaryHealth() * _value(v_game.get("power")))) * _value(_plus(0.28, (0.08 * _value(v_d.get("levels").get("pillar"))))))) * _plus(1, v_maskAffinity(5, v_e_loc6))), "#ff9f54", 0, "熔心界碑")

func part_campaign_148430():
	return ((not _ok(v_game.get("siege").get("symphony"))) if _test((_same(v_game.get("siege").get("role"), 1))) else _last)

func part_campaign_148490():
	return "四具普通傀儡同時合擊，爆破後額外奏響四象共鳴，再造成一次 100% 範圍傷害。"

func part_campaign_148547():
	_write(v_game.get("siege"), "symphony", true)

func part_campaign_148639():
	return ((not _ok(v_game.get("siege").get("rebirth"))) if _test((_same(v_game.get("siege").get("role"), 2))) else _last)

func part_campaign_148698():
	return "每枚地雷最後一爆有 35% 機率原地重生。新雷從未蓄力開始，每枚限一次。"

func part_campaign_148752():
	_write(v_game.get("siege"), "rebirth", true)

func part_campaign_148856():
	return (1.5 if _ok(v_trained("encore")) else 2)

func part_campaign_148903():
	return (225 if _ok(v_trained("link-span")) else 200)

func part_campaign_148956():
	return (0.35 if _ok(v_trained("duet")) else 0.3)

func part_campaign_149002():
	return (_value(v_game.get("siege").get("protectUntil")) > _value(v_game.get("time")))

func part_campaign_149058(p_u):
	return (_value(p_u.get("overdriveUntil")) > _value(v_game.get("time")))

func part_campaign_149107(p_u):
	return _plus(v_puppetAttackRange, (100 if _ok(v_overdriven.call(p_u)) else 0))

func part_campaign_149169(p_u):
	return _plus(_plus(1, (0.4 if _ok(v_protecting.call()) else 0)), (0.5 if _ok(v_overdriven.call(p_u)) else 0))

func v_adjustTempo(p_u: Variant = null):
	var v_tempo = v_puppetTempo.call(p_u)
	if (_same((_last if _test(p_u.get("tempo")) else 1), v_tempo)):
		return null
	if (_value(p_u.get("next")) > _value(v_game.get("time"))):
		p_u["next"] = _plus(v_game.get("time"), (_value((_value((_value(p_u.get("next")) - _value(v_game.get("time")))) * _value((_last if _test(p_u.get("tempo")) else 1)))) / float(v_tempo)))
	p_u["tempo"] = v_tempo

func v_defendWall(p_s: Variant = null):
	if (not (_value(p_s.get("protectReady")) > _value(v_game.get("time")))):
		var v_count = [0]
		for u_149553 in _items(v_game.get("enemies")):
			var v_e = u_149553
			if (((_value(v_e.get("hp")) <= _value(0)) or _ok(v_e.get("part"))) or (_value(abs((v_WALL_TOP - _value(v_e.get("y"))))) > _value(150))):
				continue
			if (_same(_advance(v_count, 1, true), 5)):
				p_s["protectUntil"] = _plus(v_game.get("time"), 5)
				p_s["protectReady"] = _plus(v_game.get("time"), 15)
				_invoke(v_soundscape.get("play"), ["chime"])
				break
	for u_149811 in _items(p_s.get("units")):
		var v_u = u_149811
		v_adjustTempo(v_u)

func part_puppetTarget_150007(p_e, from_u, from_range):
	return ((_value(_dist(from_u, p_e)) <= _value(from_range)) if _test((_value(p_e.get("hp")) > _value(0))) else _last)

func v_puppetTarget(p_u: Variant = null, p_range: Variant = null, p_assigned: Variant = null):
	var v_candidates = _filter(v_game.get("enemies"), part_puppetTarget_150007.bind(p_u, p_range))
	var v_best = null
	var v_bestScore = (-INF)
	for u_150080 in _items(v_candidates):
		var v_e = u_150080
		var v_gap = _dist(v_e, p_u)
		var v_urgent = (_last if _test((_last if _test((not _same(v_e.get("breachStart"), null))) else (not _same(v_e.get("fuse"), null)))) else ((_value(v_e.get("y")) >= _value((v_WALL_TOP - 100))) if _test((not _same(v_e.get("siegeTime"), null))) else _last))
		var v_score = (_value(_plus((50 if _ok(v_urgent) else 0), (_value(v_e.get("y")) / float(200)))) - (v_gap / float(p_range)))
		if _ok(v_isOrdinaryPuppet(p_u)):
			match int(p_u.element):
				0:
					var v_cluster = [0]
					for u_150380 in _items(v_candidates):
						var v_other = u_150380
						if (((not _same(v_other, v_e)) and (_value(_plus((_value((_value(v_e.get("x")) - _value(v_other.get("x")))) ** 2), (_value((_value(v_e.get("y")) - _value(v_other.get("y")))) ** 2))) <= _value((85 ** 2)))) and (_same(_advance(v_cluster, 1, true), 8))):
							break
					v_score = _plus(v_score, (v_cluster[0] * 1.2))
				1:
					v_score = _plus(v_score, _plus((_value((_last if _test(v_e.get("speed")) else 0)) / float(15)), (7 if _ok((_last if _test((_last if _test(v_e.get("breacher")) else (_same(v_e.get("skin"), 10)))) else (_value(v_e.get("dashAt")) > _value(v_game.get("time"))))) else 0)))
				2:
					v_score = _plus(v_score, _plus(min(10, (_value(v_e.get("hp")) / float(v_ordinaryHealth()))), (6 if _ok((_last if _test(v_urgent) else (_same(v_e.get("skin"), 9)))) else 0)))
				3:
					v_score = _plus(v_score, _plus((6 if _ok(v_e.get("shooter")) else 0), (8 if _ok(v_airborne(v_e)) else 0)))
		if _ok(_has(p_assigned, v_e)):
			v_score -= (18 if _ok((_value(v_e.get("hp")) <= _value((v_ordinaryHealth() * 0.4)))) else 3)
		if (_value(v_score) > _value(v_bestScore)):
			v_best = v_e
			v_bestScore = v_score
	if _ok(v_best):
		_add(p_assigned, v_best)
	return v_best

func v_guardSplash(p_e: Variant = null, p_power: Variant = null, p_mask: Variant = null, p_weights: Variant = null):
	if (not _ok(v_protecting.call())):
		return null
	v_relicBurst(p_e, p_mask, 108)
	for u_151070 in _items(v_nearbyEnemies(p_e, 72)):
		var v_q = u_151070
		if (_same(v_q, p_e)):
			continue
		v_markImpact(v_q, p_mask)
		v_strike(v_q, ((p_power * 0.25) * _plus(1, v_maskAffinity(p_mask, v_q, p_weights))), _read(v_spellMaterials, p_mask).get("ink"), 0, "緊急護城")

func part_startDuet_151590(p_u):
	return {"x": p_u.get("x"), "y": (_value(p_u.get("y")) - 10), "element": p_u.get("element"), "aspect": p_u.get("aspect")}

func v_startDuet(p_team: Variant = null, p_center: Variant = null, p_target: Variant = null, p_power: Variant = null, p_mask: Variant = null):
	var v_s = v_game.get("siege")
	var v_origin = {"x": p_target.get("x"), "y": p_target.get("y")}
	var v_base = ((p_power * _plus(0.4, (0.12 * _length(p_team)))) * (1.15 if _ok(v_trained("chord")) else 1))
	var v_label = _plus("傀儡合擊・", _read(v_spellMaterials, p_mask).get("name"))
	var v_event = v_queueBattleSpell(p_center, v_origin, "triple", _read(p_team, 0).get("element"), p_mask, false, 54)
	v_event["contributors"] = _map(p_team, part_startDuet_151590)
	v_markImpact(p_target, p_mask)
	p_target.lastInk=p_mask
	v_strike(p_target, ((v_base * 1.5) * _plus(1, v_maskAffinity(p_mask, p_target))), _read(v_spellMaterials, p_mask).get("ink"), 0.35, v_label)
	var v_waves = _ensure(v_s, "duetWaves", [])
	_push(v_waves, [_combine([v_origin, {"mask": p_mask, "base": v_base, "label": v_label, "at": _plus(v_game.get("time"), v_fusionDelay)}])])
	if ((_same(_length(p_team), 4)) and _ok(v_s.get("symphony"))):
		_push(v_waves, [_combine([v_origin, {"mask": 15, "base": v_base, "label": "萬絲交響曲", "at": _plus(_plus(v_game.get("time"), v_fusionDelay), 0.4), "encore": true}])])

func part_burstDuets_152165(p_w):
	if (_value(v_game.get("time")) < _value(p_w.get("at"))):
		return true
	_invoke(v_soundscape.get("play"), [("harp" if _ok(p_w.get("encore")) else "release"), 2])
	for u_152344 in _items(v_nearbyEnemies(p_w, v_fusionRadius)):
		var v_e = u_152344
		var v_damage = (_value(p_w.get("base")) * _value(_plus(1, v_maskAffinity(p_w.get("mask"), v_e))))
		v_markImpact(v_e, p_w.get("mask"))
		v_e.lastInk=p_w.mask
		v_strike(v_e, v_damage, _read(v_spellMaterials, p_w.get("mask")).get("ink"), 0, p_w.get("label"))
		if (_value(v_e.get("hp")) > _value(0)):
			v_applyFusion(p_w.get("mask"), v_e, p_w)
	v_addDuoFx("chorus", p_w, {"mask": p_w.get("mask"), "encore": p_w.get("encore")})
	return false

func v_burstDuets(p_s: Variant = null):
	if (not _ok(_length(p_s.get("duetWaves")))):
		return null
	p_s["duetWaves"] = _filter(p_s.get("duetWaves"), part_burstDuets_152165)

func part_campaign_152891():
	return ((_value(v_game.get("siege").get("phaseEnd")) > _value(v_game.get("time"))) if _test((_same(v_game.get("siege").get("role"), 2))) else _last)

func part_campaign_152965(p_player):
	if p_player == null: p_player = v_game.get("player")
	return (_value((_value(p_player.get("maxHp")) * _value(v_rivalGuard.get("maxPercent")))) / float(100))

func part_restoreRivalGuard_153364(p_pulse):
	return ({"at": p_pulse, "amount": 4} if _ok((_same(_kind(p_pulse), "number"))) else p_pulse)

func v_restoreRivalGuard(p_state: Variant = null):
	var v_s = p_state.get("siege")
	if (not _same(v_s.get("role"), 2)):
		return null
	if (_value(v_s.get("shield")) > _value(0)):
		v_s["shield"] = min(v_s.get("shield"), _invoke(v_feedbackCap, [p_state.get("player")]))
	if _ok(v_s.get("feedbackPulses")):
		v_s["feedbackPulses"] = _map(v_s.get("feedbackPulses"), part_restoreRivalGuard_153364)
	if ((_value(v_s.get("phaseEnd")) > _value(p_state.get("time"))) and _ok(_finite(v_s.get("phaseReady")))):
		var v_started = (_value(v_s.get("phaseReady")) - _value(v_rivalGuard.get("phaseCooldown")))
		v_s["phaseEnd"] = min(v_s.get("phaseEnd"), _plus(v_started, v_rivalGuard.get("phaseSeconds")))

func v_checkPhase():
	var v_s = v_game.get("siege")
	var v_p = v_game.get("player")
	if ((((not _same(v_s.get("role"), 2)) or (_value(v_p.get("hp")) <= _value(0))) or (_value(v_p.get("hp")) >= _value((_value(v_p.get("maxHp")) * 0.25)))) or (_value(v_s.get("phaseReady")) > _value(v_game.get("time")))):
		return null
	v_s["phaseEnd"] = _plus(v_game.get("time"), v_rivalGuard.get("phaseSeconds"))
	v_s["phaseReady"] = _plus(v_game.get("time"), v_rivalGuard.get("phaseCooldown"))
	v_s["deployCharges"] = 6
	v_s["cloneReady"] = _write(v_s, "skillStartedAt", 0)
	_invoke(v_soundscape.get("play"), ["phase"])
	v_addDuoFx("phase", v_p)

func part_feedback_154252(p_pulse, from_t):
	return (_value((from_t - _value(p_pulse.get("at")))) < _value((1 - 1e-08)))

func part_feedback_154333(p_total, p_pulse):
	return _plus(p_total, p_pulse.get("amount"))

func v_feedback():
	var v_s = v_game.get("siege")
	var v_t = v_game.get("time")
	v_s["lastFeedback"] = v_t
	var v_pulses = _filter((_last if _test(v_s.get("feedbackPulses")) else []), part_feedback_154252.bind(v_t))
	v_s["feedbackPulses"] = v_pulses
	var v_used = _reduce(v_pulses, part_feedback_154333, 0)
	var v_current = (_last if _test(v_s.get("shield")) else 0)
	var v_amount = min(v_rivalGuard.get("perBlast"), (_value(v_rivalGuard.get("perSecond")) - v_used), (_invoke(v_feedbackCap, []) - v_current))
	if (_value(v_amount) <= _value(0)):
		return null
	_push(v_pulses, [{"at": v_t, "amount": v_amount}])
	v_s["shield"] = _plus(v_current, v_amount)

func v_useFeedback(p_damage: Variant = null):
	var v_s = v_game.get("siege")
	if ((not _same(v_s.get("role"), 2)) or (not _ok(v_s.get("shield")))):
		return p_damage
	var v_used = min(p_damage, v_s.get("shield"))
	_change(v_s, "shield", "-=", v_used)
	v_s["shieldHit"] = v_game.get("time")
	_invoke(v_soundscape.get("play"), ["block"])
	return (p_damage - v_used)

func part_tickDuo_154893(p_f):
	return (_value((_value(v_game.get("time")) - _value(p_f.get("start")))) < _value(0.82))

func v_tickDuo(p_dt: Variant = null):
	var v_s = v_game.get("siege")
	if _ok(_length(v_s.get("duoFx"))):
		v_s["duoFx"] = _filter(v_s.get("duoFx"), part_tickDuo_154893)
	if (_same(v_s.get("role"), 1)):
		v_burstDuets(v_s)
		v_defendWall(v_s)
	if (_same(v_s.get("role"), 2)):
		v_checkPhase()
		if (_value(v_s.get("shield")) > _value(0)):
			var v_decay = clamp((_value((_value(v_game.get("time")) - _value(v_s.get("lastFeedback")))) - _value(v_rivalGuard.get("decayDelay"))), 0, p_dt)
			v_s["shield"] = max(0, (_value(min(v_s.get("shield"), _invoke(v_feedbackCap, []))) - (4 * v_decay)))

func v_linkMines(p_first: Variant = null):
	var v_s = v_game.get("siege")
	var v_seen = Ledger.new(false, [p_first])
	var v_from = p_first
	var v_i = 1
	while (_value(v_i) < _value(_length(v_trapRates))):
		var v_next = null
		var v_gap = 180
		for u_155517 in _items(v_s.get("units")):
			var v_trap = u_155517
			if ((((_ok(_has(v_seen, v_trap)) or _ok(v_trap.get("flight"))) or _ok(v_trap.get("link"))) or (_value(v_game.get("time")) < _value(v_trap.get("rearmAt")))) or (not _ok(v_mineCharged(v_trap)))):
				continue
			var v_d = _dist(v_from, v_trap)
			if (_value(v_d) <= _value(v_gap)):
				v_next = v_trap
				v_gap = v_d
		if (not _ok(v_next)):
			break
		_add(v_seen, v_next)
		v_next["link"] = {"x": v_from.get("x"), "y": v_from.get("y"), "index": v_i, "at": _plus(v_game.get("time"), (0.14 * v_i))}
		v_from = v_next
		v_i += 1

func part_finishMine_155949(p_q, from_trap):
	return (not _same(p_q, from_trap))

func v_finishMine(p_trap: Variant = null):
	var v_s = v_game.get("siege")
	v_rememberFall("trap", p_trap)
	v_s["units"] = _filter(v_s.get("units"), part_finishMine_155949.bind(p_trap))
	if (((not _ok(v_s.get("rebirth"))) or _ok(p_trap.get("rebuilt"))) or (_value(v_runRandom()) >= _value(0.35))):
		return null
	Weave.record(v_game,"無限魔雷陣")
	var u_156027 = p_trap
	var v_x = _read(u_156027, "x")
	var v_y = _read(u_156027, "y")
	var v_element = _read(u_156027, "element")
	var v_aspect = _read(u_156027, "aspect")
	_push(v_s.get("units"), [{"x": v_x, "y": v_y, "element": v_element, "aspect": v_aspect, "boost": 1, "size": 46, "blastBonus": 0, "blastsUsed": 0, "placed": v_game.get("time"), "landedAt": v_game.get("time"), "rebuilt": true}])
	_push(v_s.get("landings"), [{"x": v_x, "y": v_y, "start": v_game.get("time")}])
	v_addDuoFx("birth", p_trap)
	_invoke(v_soundscape.get("play"), ["summon"])

func v_mineBlocks(p_trap: Variant = null):
	return (v_mineCharged(p_trap) if _test(((_value((_last if _test(p_trap.get("intercepts")) else 0)) < _value(2)) if _test(((not _ok((_value(v_game.get("time")) < _value(p_trap.get("rearmAt"))))) if _test(((not _ok(p_trap.get("flight"))) if _test((not _ok((not _ok(p_trap.get("spellMask")))))) else _last)) else _last)) else _last)) else _last)

func v_interceptAt(p_point: Variant = null, p_trap: Variant = null):
	p_trap["intercepts"] = _plus((_last if _test(p_trap.get("intercepts")) else 0), 1)
	v_addDuoFx("parry", p_point, {"dx": (_value(p_trap.get("x")) - _value(p_point.get("x"))), "dy": (_value(p_trap.get("y")) - _value(p_point.get("y")))})
	_invoke(v_soundscape.get("play"), ["block"])

func v_addDuoFx(p_kind: Variant = null, p_p: Variant = null, p_options: Variant = null):
	if p_options == null: p_options = {}
	var v_effects = _ensure(v_game.get("siege"), "duoFx", [])
	if (_value(_length(v_effects)) >= _value(24)):
		_shift(v_effects)
	_push(v_effects, [_combine([{"kind": p_kind, "x": p_p.get("x"), "y": p_p.get("y"), "start": v_game.get("time")}, p_options])])

func part_campaign_157506(p_n, p_min, p_max):
	return min(p_max, max(p_min, p_n))

func part_campaign_157573(p_a, p_b):
	return Vector2((_value(p_a.get("x")) - _value(p_b.get("x"))), (_value(p_a.get("y")) - _value(p_b.get("y")))).length()

func part_campaign_157632(p_min, p_max):
	return _plus(p_min, (v_runRandom() * (p_max - p_min)))

func part_campaign_158045(p_element):
	return _indexOf(v_strongAgainst, p_element)

func v_affinityFor(p_attack: Variant = null, p_target: Variant = null):
	if (_ok(p_target) and (_same(_kind(p_target), "object"))):
		var v_scale = (2 if _ok((v_airborne(p_target) if _test((_same(p_attack, 2))) else _last)) else 1)
		return (_value((v_scale * _value(_plus(1, v_affinityFor(p_attack, p_target.get("element")))))) - 1)
	if (_same(_read(v_strongAgainst, p_attack), p_target)):
		return v_affinityStep
	if (_same(_read(v_strongAgainst, p_target), p_attack)):
		return (-v_affinityStep)
	return 0

func part_spellAffinity_158516(p_sum, p_w):
	return _plus(p_sum, p_w)

func part_spellAffinity_158606(p_sum, p_w, p_i, from_target):
	return _plus(p_sum, (p_w * _plus(1, v_affinityFor(p_i, from_target))))

func v_spellAffinity(p_weights: Variant = null, p_target: Variant = null):
	var v_total = _reduce(p_weights, part_spellAffinity_158516, 0)
	if ((_ok(v_total) and _ok(p_target)) and (_same(_kind(p_target), "object"))):
		return (_reduce(p_weights, part_spellAffinity_158606.bind(p_target), 0) / float(v_total))
	return (_plus(1, ((v_affinityStep * (_value(_read(p_weights, v_weaknessOf.call(p_target))) - _value(_read(p_weights, _read(v_strongAgainst, p_target))))) / float(v_total))) if _ok(v_total) else 1)

func part_campaign_159695(p__, p_index):
	var v_number = _plus(p_index, 1)
	if (_value(v_number) > _value(40)):
		return v_frontierWave(v_number)
	return {"count": _plus(16, (p_index * 3)), "rareAt": (6 if _ok((_same(p_index, 0))) else 7), "delay": (1.7 if _ok((_same(p_index, 0))) else max(0.52, (1.47 - (p_index * 0.055)))), "speed": [_plus(18, min(16, (p_index * 1.35))), _plus(24, min(22, (p_index * 1.8)))], "kind": ("boss" if _ok((_same(_mod(v_number, 10), 0))) else ("captain" if _ok((_same(_mod(v_number, 5), 0))) else "normal"))}

func v_runRandom():
	if ((not _ok(v_game)) or (_same(v_game.get("randomState"), null))):
		return randf()
	var v_x = v_game.get("randomState")
	v_x ^= (_bits(v_x) << _bits(13))
	v_x ^= ((int(v_x) & 4294967295) >> int(17))
	v_x ^= (_bits(v_x) << _bits(5))
	return (_write(v_game, "randomState", ((int(v_x) & 4294967295) >> int(0))) / float(4294967296))

func v_freshDeck():
	var v_cards = []
	var v_rank = 3
	while (_value(v_rank) <= _value(15)):
		var v_element = 0
		while (_value(v_element) < _value(4)):
			_push(v_cards, [{"id": _plus(((v_rank - 3) * 4), v_element), "rank": v_rank, "element": v_element}])
			v_element += 1
		v_rank += 1
	for id in [52,53]:v_cards.append(Masks.physical(id))
	v_shuffle(v_cards)
	return v_cards

func v_shuffle(p_items: Variant = null):
	var v_index = (_length(p_items) - 1)
	while (_value(v_index) > _value(0)):
		var v_other = floori((v_runRandom() * _plus(v_index, 1)))
		var u_161802 = p_items[v_index]
		p_items[v_index] = p_items[v_other]
		p_items[v_other] = u_161802
		v_index -= 1

func part_handType_162046(p_card, from_cards):
	return (_same(p_card.get("rank"), _read(from_cards, 0).get("rank")))

func part_handType_162218(p_a, p_b):
	return (p_a - p_b)

func part_handType_162194(p_card):
	return p_card.get("rank")

func part_handType_162270(p_card, from_cards):
	return (_same(p_card.get("element"), _read(from_cards, 0).get("element")))

func part_handType_162363(p_rank, p_i, from_ranks):
	return (_same(p_rank, _plus(_read(from_ranks, 0), p_i)))

func v_handType(p_cards: Variant = null):
	var v_count = _length(p_cards)
	if v_count and p_cards.any(func(c):return c.id in [52,53]):
		if p_cards.any(func(c):return c.id==53):
			if v_count==1:return "single"
			return "pair" if v_count==2 and p_cards.any(func(c):return c.id==52) else null
		return Masks.resolve(p_cards).back().get("wild")
	if (_same(v_count, 1)):
		return "single"
	if ((_value(v_count) < _value(2)) or (_value(v_count) > _value(5))):
		return null
	if (_value(v_count) < _value(5)):
		if (not _ok(_every(p_cards, part_handType_162046.bind(p_cards)))):
			return null
		return ("pair" if _ok((_same(v_count, 2))) else ("triple" if _ok((_same(v_count, 3))) else "four"))
	var v_ranks = _sort(_map(p_cards, part_handType_162194), part_handType_162218)
	var v_sameElement = _every(p_cards, part_handType_162270.bind(p_cards))
	var v_straight = (_every(v_ranks, part_handType_162363.bind(v_ranks)) if _test((_value(_read(v_ranks, 4)) <= _value(14))) else _last)
	if (_ok(v_sameElement) and _ok(v_straight)):
		return "royal"
	if ((_same(_read(v_ranks, 0), _read(v_ranks, 3))) or (_same(_read(v_ranks, 1), _read(v_ranks, 4)))):
		return "four"
	if (((_same(_read(v_ranks, 0), _read(v_ranks, 2))) and (_same(_read(v_ranks, 3), _read(v_ranks, 4)))) or ((_same(_read(v_ranks, 0), _read(v_ranks, 1))) and (_same(_read(v_ranks, 2), _read(v_ranks, 4))))):
		return "house"
	if _ok(v_sameElement):
		return "flush"
	return ("straight" if _ok(v_straight) else null)

func part_rankBonus_162919(p_a, p_b):
	return (p_a - p_b)

func part_rankBonus_162903(p_c):
	return p_c.get("rank")

func v_rankBonus(p_cards: Variant = null, p_type: Variant = null):
	if Masks.black(p_cards):return 0.
	p_cards=Masks.resolve(p_cards)
	if p_type == null: p_type = v_handType(p_cards)
	if (not _ok(p_type)):
		return 0
	var v_ranks = _sort(_map(p_cards, part_rankBonus_162903), part_rankBonus_162919)
	var v_high = _at(v_ranks, (-1))
	if ((_same(p_type, "straight")) or (_same(p_type, "royal"))):
		return ((0.3 * (v_high - 7)) / float(7))
	if (_same(p_type, "flush")):
		var v_ordinal = 0
		var v_i = 0
		while (_value(v_i) < _value(5)):
			var v_ways = 1
			var v_j = 0
			while (_value(v_j) <= _value(v_i)):
				v_ways = ((v_ways * ((_value(_read(v_ranks, v_i)) - 3) - v_j)) / float(_plus(v_j, 1)))
				v_j += 1
			v_ordinal = _plus(v_ordinal, v_ways)
			v_i += 1
		v_ordinal -= (v_high - 7)
		return ((0.3 * v_ordinal) / float(1278))
	return ((0.3 * (_value(_read(v_ranks, floori((_length(v_ranks) / float(2))))) - 3)) / float(12))

func v_rankLabel(p_cards: Variant = null, p_type: Variant = null):
	var v_value = v_rankBonus(p_cards, p_type)
	return (_plus(_plus("牌力 +", _number(_toFixed((100 * v_value), 2))), "%") if _ok(v_value) else "牌力 +0%")

func v_rankedPower(p_cast: Variant = null, p_damage: Variant = null):
	return (p_damage * _value((_last if _defined(p_cast.get("rankFactor")) else 1)))

func part_drawHand_164029(p_a, p_b):
	return int(p_a.get("face",p_a.id))-int(p_b.get("face",p_b.id))

func _redeal_forced_tail():
	var pool: Array = v_game.deck + v_game.discard + v_game.hand
	v_game.deck = pool
	v_game.discard = []
	v_game.hand = []
	v_shuffle(pool)
	for i in int(v_game.handLimit):v_game.hand.append(v_drawWeighted(pool))

func v_drawHand(p_delay: Variant = null):
	if p_delay == null: p_delay = 0
	_clear(v_selected)
	v_padCursor = (-1)
	var prefix = v_game.hand.size()
	if prefix + v_game.deck.size() < v_game.handLimit:
		prefix += v_game.deck.size()
	while (_value(_length(v_game.get("hand"))) < _value(v_game.get("handLimit"))):
		if (not _ok(_length(v_game.get("deck")))):
			v_game["deck"] = _splice(v_game.get("discard"), 0)
			v_shuffle(v_game.get("deck"))
		_push(v_game.get("hand"), [v_drawWeighted(v_game.get("deck"))])
	deal.limit(v_game,prefix,v_runRandom,_redeal_forced_tail)
	_sort(v_game.get("hand"), part_drawHand_164029)
	_invoke(v_renderHand, [true, p_delay])

# Run setup and hand enumeration. No card may occur twice in a draw.
func v_startGame(p_role: Variant = null):
	if p_role == null: p_role = 0
	if (not _ok(v_roleAvailable(p_role))):
		return null
	_invoke(v_strideArt, [p_role])
	_invoke(v_resizeBattlefield, [true])
	v_game = {"player": {"x": (v_W / float(2)), "y": _plus(v_WALL_TOP, (((v_WALL_BOTTOM - v_WALL_TOP) * 60) / float(v_baseWalkway))), "hp": 100, "maxHp": 100, "mana": 6, "maxMana": 6, "speed": 218, "invulnerable": 0, "facing": 0, "walkPhase": 0, "moving": false}, "siege": v_freshSiege(p_role), "gate": 100, "gateFront": [], "hand": [], "handLimit": 8, "deck": v_freshDeck(), "discard": [], "hit": 0, "fatigue": [0, 0, 0, 0], "missTimer": 0, "hurtPenalty": 0, "manaTimer": 0, "speedFactor": 1, "playElapsedMs": 0, "playStartedMs": null, "castReadyMs": 0, "handReadyMs": 0, "castFeedbackUntilMs": 0, "manaRegen": 0, "castSpeed": 0, "ward": 0, "waveHeal": 0, "gateRepair": 0, "pickupHeal": 0, "time": 0, "campaignLimit": _length(v_waves), "wave": 0, "spawned": 0, "nextSpawn": 1.4, "intermission": null, "defeated": 0, "handsPlayed": 0, "damageTotals": Ledger.new(true, []), "runId": _join(_enumerate(_randoms(_zeros(4))), "-"), "devices": {"levels": {}, "evolved": Ledger.new(false, []), "travel": 0, "bountyKills": 0}, "enemies": [], "bullets": [], "particles": [], "casts": [], "spellCombo": false, "followUps": [], "drops": [], "xp": 0, "level": 1, "xpNeeded": 120, "levelsSinceHandGrowth": 0, "gold": 0, "regularKillsForCoin": 0, "packKillsForCoin": 0, "shards": 0, "shopStock": null, "augments": [], "rewards": [], "rangeBonus": 0, "areaBonus": 0, "power": 1, "hitDelay": 10, "message": "", "messageUntil": 0, "impact": 0, "firstCast": false}
	v_game["camera"]=0.
	v_game.seals=0
	marked=-1
	v_game["randomState"] = (_last if _test(_read(_randoms(_zeros(1)), 0)) else 1)
	_invoke(v_checkpoint.get("begin"), [])
	v_prepareStrategy()
	v_applyStudies()
	v_musterPuppets()
	var v_skillLabel = _plus(_plus(_read(_read(v_roster, p_role), 0), " · "), _read(v_kitNames, p_role))
	v_fixedSkillButton["disabled"] = (_same(p_role, 1))
	_skip()
	_replaceChildren(v_ghosts, [])
	v_setMode("playing")
	_write(v_byId("hud"), "hidden", false)
	v_drawHand()
	_invoke(v_soundscape.get("play"), ["draw"])
	v_showNotice("練習波 · 裂縫開啟", 2.6)
	v_refreshHud()
	v_measureIngress()
	_push(v_game.get("rewards"), ["opening"])
	v_displayReward()

func v_showNotice(p_message: Variant = null, p_seconds: Variant = null):
	if p_seconds == null: p_seconds = 1.7
	v_game["message"] = p_message
	v_game["messageUntil"] = _plus(v_game.get("time"), p_seconds)

func part_campaign_166159():
	return (_value((_value(_plus(_plus(10, floori((_value(_plus(v_game.get("hit"), 1e-09)) / float(20)))), floori((_value(v_game.get("tier").get("points")) / float(10))))) / float(10))) * _value((0.7 if _ok(v_game.get("tier").get("penalty")) else 1)))

func part_campaign_166298(p_rank):
	return (_last if _test(_read({11: "J", 12: "Q", 13: "K", 14: "A", 15: "2"}, p_rank)) else _text(p_rank))

func part_campaign_166422(p_card):
	return _has(v_selected, p_card.get("id"))

func part_campaign_166399():
	return Masks.resolve(_filter(v_game.get("hand"), part_campaign_166422))

const Atelier=preload("res://atelier.gd")
const Masks=preload("res://masks.gd")
const HandIndex=preload("res://hand_index.gd")

func v_listLegalGroups(hand: Array):
	return HandIndex.groups(hand)

func v_orderFinderGroups(groups: Array):
	return HandIndex.finder(groups)

func v_groupsForHand():
	return _legalGroups_cached()

func v_groupsForFinder():
	return _finderGroups_cached()

func v_findHand():
	if ((((((not _same(v_mode, "playing")) or _ok(v_game.get("transition"))) or _ok(v_pointer)) or _ok(v_thumbAim)) or _ok(v_padAim)) or _ok(v_game.get("siege").get("placing"))):
		return null
	v_pickAffordableGroup()
	v_refreshSelection()
	_invoke(v_soundscape.get("play"), ["select"])

const Advice=preload("res://hand_advice.gd")

func v_recommendedHand(groups,foes,target):
	return Advice.choose(self,groups,foes,target)

func part_pickAffordableGroup_169904(p_group):
	return (_value(_read(v_spells, p_group.get("type")).get("cost")) <= _value(v_game.get("player").get("mana")))

func part_pickAffordableGroup_170025(p_bits, p_card, p_i):
	return ((_bits(p_bits) | _bits((_bits(1) << _bits(p_i)))) if _ok(_has(v_selected, p_card.get("id"))) else p_bits)

func part_pickAffordableGroup_170135(p_group, from_mask):
	return (_same(p_group.get("mask"), from_mask))

func part_pickAffordableGroup_170211(p_e):
	return (v_insideCastArea(p_e) if _test((_value(p_e.get("hp")) > _value(0))) else _last)

func part_pickAffordableGroup_170457(p_group, from_mask):
	return (_same((_bits(p_group.get("mask")) & _bits(from_mask)), from_mask))

func part_pickAffordableGroup_170555(p_card, p_i, from_next):
	if _ok((_bits(from_next.get("mask")) & _bits((_bits(1) << _bits(p_i))))):
		_add(v_selected, p_card.get("id"))

func v_pickAffordableGroup():
	var v_affordable = _filter(v_groupsForFinder(), part_pickAffordableGroup_169904)
	if (not _ok(_length(v_affordable))):
		return null
	var v_mask = _reduce(v_game.get("hand"), part_pickAffordableGroup_170025, 0)
	var v_current = _findIndex(v_affordable, part_pickAffordableGroup_170135.bind(v_mask))
	var v_foes = ([] if _ok(v_mask) else _filter(v_game.get("enemies"), part_pickAffordableGroup_170211))
	var v_suggested = (v_recommendedHand(v_affordable, v_foes, v_nearest(v_game.get("player"), v_foes)) if v_foes.size()>0 else null)
	if not v_mask and not v_foes and pending_barrage():
		v_suggested=Advice.intercept(self,v_affordable)
	var v_next = (_last if _test(v_suggested) else (_read(v_affordable, _mod(_plus(v_current, 1), _length(v_affordable))) if _ok((_value(v_current) >= _value(0))) else (_last if _test(_find(v_affordable, part_pickAffordableGroup_170457.bind(v_mask))) else _read(v_affordable, 0))))
	_clear(v_selected)
	_forEach(v_game.get("hand"), part_pickAffordableGroup_170555.bind(v_next))

func part_refreshSelection_170913(p_bits, p_card, p_i):
	return ((_bits(p_bits) | _bits((_bits(1) << _bits(p_i)))) if _ok(_has(v_selected, p_card.get("id"))) else p_bits)

func part_refreshSelection_171366(p_card, p_i, from_allowed):
	if _ok((_bits(from_allowed) & _bits((_bits(1) << _bits(p_i))))):
		_add(v_allowedCards, p_card.get("id"))

var v_card_guide=null
func v_refreshSelection():
	v_selectionMana = v_game.get("player").get("mana")
	v_cancelHandButton["disabled"] = (_same(_read(v_selected, "size"), 0))
	var v_canPick = ((_value(v_selectionMana) >= _value(v_spells.get("single").get("cost"))) if _test((_value(_length(v_game.get("hand"))) > _value(0))) else _last)
	v_findHandButton["disabled"] = (not _ok(v_canPick))
	var v_mask = _reduce(v_game.get("hand"), part_refreshSelection_170913, 0)
	var v_allowed = 0
	if not v_mask and v_canPick:
		for group in v_groupsForHand():
			if v_spells[group.type].cost<=v_selectionMana:v_allowed|=group.mask
	var v_hint = null
	if _ok(v_mask):
		v_allowed = 0
		for u_171097 in _items(v_groupsForHand()):
			var v_group = u_171097
			if (v_group.mask & v_mask) != v_mask or v_spells[v_group.type].cost > v_selectionMana:
				continue
			v_allowed |= v_group.get("mask")
			if ((not _ok(v_hint)) and (not _same(v_group.get("mask"), v_mask))):
				v_hint = v_group
	v_card_guide=v_hint
	_clear(v_allowedCards)
	_forEach(v_game.get("hand"), part_refreshSelection_171366.bind(v_allowed))

func v_changeSelection(p_cardId: Variant = null):
	if _ok(_has(v_selected, p_cardId)):
		_delete(v_selected, p_cardId)
	else:
		if _ok(_has(v_allowedCards, p_cardId)):
			_add(v_selected, p_cardId)
		else:
			return null
	_invoke(v_soundscape.get("play"), ["select"])
	v_refreshSelection()

func v_insideCastArea(p_point: Variant = null):
	return ((_value(p_point.get("y")) <= _value(v_WALL_BOTTOM)) if _test(((_value(p_point.get("y")) >= _value(24)) if _test(((_value(p_point.get("x")) <= _value(v_RIGHT)) if _test((_value(p_point.get("x")) >= _value(v_LEFT))) else _last)) else _last)) else _last)

func v_battleSpeed():
	return (2 if _ok((_same(_read(v_game, "speedFactor"), 2))) else 1)

func v_castWait(p_forHand: Variant = null, p_now: Variant = null):
	if p_forHand == null: p_forHand = false
	if p_now == null: p_now = v_playClockMs()
	var v_end = (max(v_game.get("castReadyMs"), v_game.get("handReadyMs")) if _ok(p_forHand) else v_game.get("castReadyMs"))
	return (max(0, (v_end - p_now)) / float(1000))

func v_castStillCooling(p_forHand: Variant = null):
	if p_forHand == null: p_forHand = false
	var v_now = v_playClockMs()
	var v_wait = v_castWait(p_forHand, v_now)
	if (_same(v_wait, 0)):
		return false
	v_game["castFeedbackUntilMs"] = _plus(v_now, min((v_wait * 1000), 450))
	return true

func v_startCastRecovery(p_handRecoverySeconds: Variant = null):
	if p_handRecoverySeconds == null: p_handRecoverySeconds = 0
	v_game["castReadyMs"] = _plus(v_playClockMs(), v_globalCastMs)
	if (_value(p_handRecoverySeconds) > _value(0)):
		v_game["handReadyMs"] = _plus(v_game.get("castReadyMs"), (p_handRecoverySeconds * 1000))
	v_game["castFeedbackUntilMs"] = 0

func v_useHandShortcut():
	if (((((not _same(v_mode, "playing")) or _ok(v_pointer)) or _ok(v_thumbAim)) or _ok(v_padAim)) or _ok(v_game.get("siege").get("placing"))):
		return null
	if _ok(v_assistSetting.get("checked")):
		v_castAssistedHand()

func part_castAssistedHand_173242(p_e):
	return (v_insideCastArea(p_e) if _test((_value(p_e.get("hp")) > _value(0))) else _last)

func part_castAssistedHand_173685(p__, p_i, from_next):
	return (_bits(from_next.get("mask")) & _bits((_bits(1) << _bits(p_i))))

func part_castAssistedHand_173730(p_g):
	return (_value(_read(v_spells, p_g.get("type")).get("cost")) <= _value(v_game.get("player").get("mana")))

# Map spells may defend an empty lane after the last attacker dies.
# Return through v_castAt for the same legality, cooldown and mana checks.
func pending_barrage() -> bool:
	return not v_game.bullets.is_empty() or not v_game.mortars.is_empty() or not v_game.volley.is_empty() or not v_game.get("rays",[]).is_empty()

func intercept_without_target(chosen: Array):
	if not pending_barrage():return v_reject("戰場暫時冇敵人")
	var point={"x":v_game.player.x,"y":v_WALL_TOP-48.}
	if chosen:
		if Masks.black(chosen) or v_fieldType(v_handType(chosen),chosen):return v_castAt(point,chosen)
		return v_reject("只有敵彈 · 請選全場法術")
	var group=Advice.intercept(self,v_groupsForFinder())
	if group==null:return v_reject("沒有可用的全場法術")
	return v_castAt(point,_filter(v_game.hand,part_castAssistedHand_173685.bind(group)))

func v_castAssistedHand():
	if ((((((not _same(v_mode, "playing")) or _ok(v_orientationBlocked)) or _ok(v_pointer)) or _ok(v_thumbAim)) or _ok(v_padAim)) or _ok(v_game.get("transition"))):
		return null
	if _ok(v_game.get("siege").get("placing")):
		return v_reject("請先完成部署")
	if _ok(v_castStillCooling(true)):
		return null
	if (_value(v_game.get("player").get("mana")) < _value(v_spells.get("single").get("cost"))):
		return v_reject("Mana 不足")
	var v_foes = _filter(v_game.get("enemies"), part_castAssistedHand_173242)
	var v_target = v_nearest(v_game.get("player"), v_foes)
	var v_current = v_chosenCards.call()
	if (not _ok(v_target)):return intercept_without_target(v_current)
	var v_point = {"x": v_target.get("x"), "y": v_target.get("y")}
	if _ok(_length(v_current)):
		return v_castAt(v_point, v_current)
	var v_groups = v_groupsForFinder()
	var v_next = v_recommendedHand(v_groups, v_foes, v_target)
	if _ok(v_next):
		return v_castAt(v_point, _filter(v_game.get("hand"), part_castAssistedHand_173685.bind(v_next)))
	if (not _ok(_some(v_groups, part_castAssistedHand_173730))):
		return v_reject("暫時冇可施放牌型")
	v_reject("敵人未入射程")

func v_aiming(p_spell: Variant = null, p_point: Variant = null, p_origin: Variant = null):
	if p_origin == null: p_origin = v_game.get("player")
	var v_stats = (v_game if _ok((_same(p_origin, v_game.get("player")))) else p_origin)
	var v_gear = (v_game.get("siege") if _ok((_same(p_origin, v_game.get("player")))) else p_origin)
	var v_relay = (v_game.get("devices").get("portal") if _test(((_same(p_spell, v_spells.get("triple"))) if _test((_same(p_origin, v_game.get("player")))) else _last)) else _last)
	if _ok(v_relay):
		p_origin = v_game.get("devices").get("portal")
	var v_north = ((_value(abs((_value(p_point.get("x")) - _value(p_origin.get("x"))))) <= _value((_value((_value(p_origin.get("y")) - _value(p_point.get("y")))) * tan((PI / float(15)))))) if _test(((_value(p_point.get("y")) < _value(p_origin.get("y"))) if _test((_includes([v_spells.get("single"), v_spells.get("pair"), v_spells.get("triple")], p_spell) if _test((_same(_read(v_gear.get("charm"), "passive"), "compass"))) else _last)) else _last)) else _last)
	var v_reach = min(v_CAST_LIMIT, _plus(_plus(_plus(_plus(p_spell.get("reach"), v_stats.get("rangeBonus")), (_last if _test(_read(v_gear.get("charm"), "reach")) else 0)), ((25 * _value(v_game.get("devices").get("levels").get("relay"))) if _ok(v_relay) else 0)), (95 if _ok(v_north) else 0)))
	return {"relayed": (not _ok((not _ok(v_relay)))), "origin": {"x": p_origin.get("x"), "y": p_origin.get("y")}, "point": p_point, "reach": v_reach, "size": (_value(_read(p_spell, "size")) * _value(_plus(_plus(_plus(1, v_stats.get("areaBonus")), (_last if _test(_read(v_gear.get("charm"), "area")) else 0)), (0.15 if _ok((_same(_read(v_gear.get("weapon"), "name"), _read(v_weapons, 2).get("name")))) else 0)))), "spell": p_spell, "angle": (((-PI) / float(2)) if _ok(((_value(_dist(p_point, p_origin)) < _value(1)) if _test(v_relay) else _last)) else atan2((_value(p_point.get("y")) - _value(p_origin.get("y"))), (_value(p_point.get("x")) - _value(p_origin.get("x"))))), "legal": v_insideCastArea(p_point) and (p_spell.shape=="global" or is_same(p_spell,v_spells.flush) or _dist(p_point,p_origin)<=v_reach)}

func part_cardRates_175021(p_rate, p_w, p_i, from_fatigue, from_hitByLayer):
	return _plus(p_rate, (p_w * _value(_read(from_hitByLayer, _read(from_fatigue, p_i)))))

func part_cardRates_175097(p_rate, p_w, p_i, from_fatigue, from_damageByLayer):
	return _plus(p_rate, (p_w * _value(_read(from_damageByLayer, _read(from_fatigue, p_i)))))

func v_cardRates(p_weights: Variant = null, p_fatigue: Variant = null, p_weapon: Variant = null):
	var v_hitByLayer = [1, 0.9, 0.7, 0.5, 0.3, 0.2]
	var v_damageByLayer = [1, 1, 0.95, 0.9, 0.85, 0.8]
	var v_hitRate = _reduce(p_weights, part_cardRates_175021.bind(p_fatigue, v_hitByLayer), 0)
	var v_damage = _reduce(p_weights, part_cardRates_175097.bind(p_fatigue, v_damageByLayer), 0)
	return {"hitRate": v_hitRate, "damageRate": (v_damage * _plus(1, ((0.15 * _value(_read(p_weights, 0))) if _ok((_same(_read(p_weapon, "element"), 0))) else 0)))}

func part_nextFatigue_175295(p_layer, p_i, from_weights):
	return clamp(_plus(p_layer, (1 if _ok(_read(from_weights, p_i)) else (-1))), 0, 5)

func v_nextFatigue(p_fatigue: Variant = null, p_weights: Variant = null):
	return _map(p_fatigue, part_nextFatigue_175295.bind(p_weights))

func part_castAt_175950(p_card, from_element):
	return (_same(p_card.get("element"), from_element))

func part_castAt_175921(p__, p_element, from_cards):
	return (_length(_filter(from_cards, part_castAt_175950.bind(p_element))) / float(_length(from_cards)))

func part_castAt_177141(p_e):
	return p_e.get("clone").get("spellCombo")

# Commit a legal cast exactly once, before queuing followers or delayed impacts.
func v_castAt(p_point: Variant = null, p_cards: Variant = null):
	if p_cards == null: p_cards = v_chosenCards.call()
	if _ok(v_game.get("transition")):
		return null
	p_cards=Masks.resolve(p_cards)
	var v_type = v_handType(p_cards)
	var v_spell = _read(v_spells, v_type)
	if (not _ok(v_spell)):
		return v_reject("牌型未成立")
	if Masks.black(p_cards):
		if v_game.player.mana<v_spell.cost:return v_reject("Mana 不足")
		if v_castStillCooling(true):return null
		return Masks.unleash(self,p_cards)
	var v_aim = v_aiming(v_spell, p_point)
	if (not _ok(v_aim.get("legal"))):
		return v_reject("超出施法範圍")
	if (_value(v_game.get("player").get("mana")) < _value(v_spell.get("cost"))):
		return v_reject("Mana 不足")
	if _ok(v_castStillCooling(true)):
		return null
	v_stopMouseAim()
	var v_siege = v_game.get("siege")
	if (_same(v_type, "four")):
		v_faceDirection(v_game.get("player"), 0, (-1))
	else:
		v_faceDirection(v_game.get("player"), (_value(p_point.get("x")) - _value(v_game.get("player").get("x"))), (_value(p_point.get("y")) - _value(v_game.get("player").get("y"))))
	var v_weights = _map(v_elements, part_castAt_175921.bind(p_cards))
	var v_element = _indexOf(v_weights, _items(v_weights).max())
	var v_elementMask = v_cardElementMask(p_cards)
	var v_cast = _combine([v_aim, {"cards": p_cards, "rankFactor": _plus(1, v_rankBonus(p_cards, v_type)), "baseTargets": Ledger.new(false, []), "element": v_element, "elementMask": v_elementMask, "weights": v_weights}, v_cardRates(v_weights, v_game.get("fatigue"), v_siege.get("weapon")), {"pulse": 0, "next": v_game.get("time"), "totalHits": 0, "start": v_game.get("time")}])
	if ((not _ok((_bits(v_elementMask) & _bits((v_elementMask - 1))))) and _ok(_has(v_game.get("inscribed"), v_element))):
		Weave.record(v_game,v_elementalSets[v_element][2])
		_change(v_cast, "damageRate", "*=", 1.08)
	var v_echoes = v_prepareEchoes(v_type, p_cards, v_weights)
	if (not _ok(v_game.get("firstCast"))):
		v_game["firstCast"] = true
		if (_same(v_game.get("wave"), 0)):
			v_showNotice("施法成功 · 手牌已刷新", 1.8)
	else:
		v_game["messageUntil"] = v_game.get("time")
	v_startCastRecovery((0.23 / float(_value(_plus(_plus(1, v_game.get("castSpeed")), (_last if _test(_read(v_siege.get("charm"), "haste")) else 0))))))
	_write(v_game.get("player"), "castAt", v_game.get("time"))
	_write(v_game.get("player"), "poseKind", "card")
	_write(v_game.get("player"), "castMask", v_elementMask)
	_bump(v_game, "handsPlayed", 1, false)
	_invoke(v_soundscape.get("hero"), [("draw" if _ok((_same(_mod(v_game.get("handsPlayed"), 3), 2))) else "cast")])
	v_scoreTier(v_type)
	Bazaar.trigger(self,v_cast,v_type,p_cards)
	v_cast["mapOnly"] = (_last if _test((_same(v_type, "royal"))) else (not _ok((not _ok(v_fieldType(v_type, p_cards))))))
	if v_type=="straight" and v_cast.mapOnly:Weave.record(v_game,"沙塵暴")
	_write(v_game.get("player"), "castMapOnly", v_cast.get("mapOnly"))
	# A protected one-shot stays a one-shot even if its delayed copy
	# arrives just after the previous straight flush expires.
	if v_type=="flush" and protected_field(v_fieldType(v_type,p_cards)):
		v_cast.instantField=true
	if (_ok(v_game.get("spellCombo")) and (_value(v_runRandom()) < _value(0.5))):
		Weave.record(v_game,"法術連擊")
		_push(v_game.get("followUps"), [{"cast": _combine([v_cast, {"point": p_point}]), "type": v_type, "cards": _slice(p_cards), "echoes": _filter(v_echoes, part_castAt_177141), "due": _plus(v_game.get("time"), 0.35)}])
	if _ok(v_cast.get("mapOnly")):
		var v_debris = v_dispelBarrage()
		if v_type in ["flush","royal"] and v_element==3:
			v_cast["dispelled"] = v_debris
	v_startSignatureRite(v_cast, v_type)
	v_triggerHandDevices(v_cast, v_type, p_cards)
	v_launchMagic(v_cast, v_type, p_cards, v_echoes)
	_change(v_game.get("player"), "mana", "-=", v_spell.get("cost"))
	Bazaar.after(v_game,v_cast,v_type)
	v_treasureCast(v_cast, v_type, p_cards)
	if _ok(v_game.get("hasResonance")):
		if (((not _same(v_game.get("lastHandElement"), null)) and (not _same(v_game.get("lastHandElement"), v_element))) and (_value(v_game.get("time")) >= _value(v_game.get("resonanceReady")))):
			_write(v_game.get("player"), "mana", min(v_game.get("player").get("maxMana"), _plus(v_game.get("player").get("mana"), 1)))
			v_game["resonanceReady"] = _plus(v_game.get("time"), 8)
			v_showNotice("異色共鳴 · 回復 1 MP", 1.1)
		v_game["lastHandElement"] = v_element
	v_game["fatigue"] = v_nextFatigue(v_game.get("fatigue"), v_weights)
	_invoke(v_soundscape.get("play"), ["cast", v_element])
	_invoke(v_soundscape.get("play"), [_read(["release", "hiss", "cloth", "release", "splash", "trigger", "phase", "summon"], _indexOf(_keys(v_spells), v_type)), v_element])
	v_animateHandRelease(v_type, p_cards)
	deal.advance(v_game,v_type)
	finish_deal()
	_invoke(v_soundscape.get("play"), ["draw"])

func v_reject(p_message: Variant = null):
	v_showNotice(p_message)
	_invoke(v_soundscape.get("play"), ["cancel"])

func v_spellOverlaps(p_cast: Variant = null, p_enemy: Variant = null):
	var u_178262 = p_cast
	var v_origin = _read(u_178262, "origin")
	var v_point = _read(u_178262, "point")
	var v_spell = _read(u_178262, "spell")
	var v_size = _read(u_178262, "size")
	var v_angle = _read(u_178262, "angle")
	var v_reach = _read(u_178262, "reach")
	if (_same(v_spell.get("shape"), "global")):
		return true
	if (_same(v_spell.get("shape"), "area")):
		return (_value(_dist(v_point, p_enemy)) <= _value(_plus(v_size, p_enemy.get("radius"))))
	if (not _same(v_spell.get("shape"), "cone")):
		return v_pathTouches(p_cast, p_enemy, p_cast.get("stage"))
	var v_x = (_value(p_enemy.get("x")) - _value(v_origin.get("x")))
	var v_y = (_value(p_enemy.get("y")) - _value(v_origin.get("y")))
	var v_forward = _plus((v_x * cos(v_angle)), (v_y * sin(v_angle)))
	var v_side = abs(((v_x * sin(v_angle)) - (v_y * cos(v_angle))))
	return ((_value(v_side) <= _value(_plus((tan(v_size) * v_forward), p_enemy.get("radius")))) if _test(((_value(_dist(v_origin, p_enemy)) <= _value(_plus(v_reach, p_enemy.get("radius")))) if _test((_value(v_forward) >= _value(0))) else _last)) else _last)

func part_advanceCasts_179699(p_g, from_cast):
	return (v_spellOverlaps(from_cast, p_g) if _test((not _ok(p_g.get("done")))) else _last)

func part_advanceCasts_181832(p_cast):
	return (_last if _test((_value(p_cast.get("pulse")) < _value((4 if _ok((_same(p_cast.get("spell"), v_spells.get("four")))) else p_cast.get("spell").get("pulses"))))) else (_value((_value(v_game.get("time")) - _value(p_cast.get("start")))) < _value(0.69)))

func v_advanceCasts():
	while (_ok(_length(v_game.get("followUps"))) and (_value(_read(v_game.get("followUps"), 0).get("due")) <= _value(v_game.get("time")))):
		var u_178948 = _shift(v_game.get("followUps"))
		var v_cast = _read(u_178948, "cast")
		var v_type = _read(u_178948, "type")
		var v_cards = _read(u_178948, "cards")
		var v_echoes = _read(u_178948, "echoes")
		v_cast["start"] = _write(v_cast, "next", v_game.get("time"))
		v_launchMagic(v_cast, v_type, v_cards, v_echoes, true)
		_invoke(v_soundscape.get("play"), ["cast", v_cast.get("element")])
		v_showNotice("法術連擊", 0.8)
	for u_179157 in _items(v_game.get("casts")):
		var v_cast_loc4 = u_179157
		var v_sweep = (_same(v_cast_loc4.get("spell"), v_spells.get("four")))
		var v_pulses = (4 if _ok(v_sweep) else v_cast_loc4.get("spell").get("pulses"))
		if ((_value(v_cast_loc4.get("pulse")) >= _value(v_pulses)) or (_value(v_game.get("time")) < _value(v_cast_loc4.get("next")))):
			continue
		if _ok(v_sweep):
			v_cast_loc4["stage"] = v_cast_loc4.get("pulse")
			if _ok(v_cast_loc4.get("sweepTimes")):
				_write(v_cast_loc4.get("sweepTimes"), v_cast_loc4.get("stage"), (_value(v_game.get("time")) - _value(v_cast_loc4.get("start"))))
			if ((not _ok(v_cast_loc4.get("echo"))) and (_same(v_game.get("siege").get("role"), 2))):
				v_reserveCast(v_cast_loc4, "four", v_cast_loc4.get("cards"), null)
		var v_connected = false
		for u_179580 in _items(v_game.get("enemies")):
			var v_enemy = u_179580
			if (_value(v_enemy.get("hp")) <= _value(0)):
				continue
			var v_gills = _filter(_read(v_enemy.get("telegraph"), "gills"), part_advanceCasts_179699.bind(v_cast_loc4))
			if ((not _ok(_length(v_gills))) and (not _ok(v_spellOverlaps(v_cast_loc4, v_enemy)))):
				continue
			if _ok(v_sweep):
				_ensure(v_cast_loc4, "swept", Ledger.new(false, []))
				if _ok(_has(v_cast_loc4.get("swept"), v_enemy)):
					continue
				_add(v_cast_loc4.get("swept"), v_enemy)
			v_connected = true
			var v_power = ((_value(v_cast_loc4.get("echoPower")) * _value(v_cast_loc4.get("echoMultiplier"))) if _ok(v_cast_loc4.get("echo")) else (_value(v_game.get("power")) * v_multiplier.call()))
			var v_damage = v_rankedPower(v_cast_loc4, roundi((_value((_value((_value((_value(v_cast_loc4.get("spell").get("power")) * v_power)) * _value(v_cast_loc4.get("damageRate")))) * v_enemyPower(v_enemy, v_cast_loc4))) * _value(v_spellAffinity(v_cast_loc4.get("weights"), v_enemy)))))
			var v_before = v_enemy.get("hp")
			Weave.activate(self,v_enemy,v_cast_loc4.get("elementMask",0),v_cast_loc4.get("form",""),v_cast_loc4.get("critical",false))
			v_applyEnemyDamage(v_enemy, ((v_damage * v_cloneOutput) if _ok(v_cast_loc4.get("echo")) else v_damage), ("分身" if _ok(v_cast_loc4.get("echo")) else "手牌法術"))
			if _ok(v_gills):
				for u_180334 in _items(v_gills):
					var v_g = u_180334
					_change(v_g, "charge", "+=", (v_before - _value(v_enemy.get("hp"))))
			v_markImpact(v_enemy, v_cast_loc4.get("elementMask"))
			if _ok(v_enemy.get("contact")):
				var v_contact = v_enemy.get("contact")
				if _ok(v_cast_loc4.get("mapOnly")):
					v_contact["mapOnly"] = true
				v_bind(v_contact, v_cast_loc4, v_enemy)
			if _ok(v_enemy.get("part")):
				if (_value(v_enemy.get("hp")) <= _value(0)):
					v_defeat(v_enemy)
				continue
			v_snakeBounce(v_cast_loc4, v_enemy, ((v_damage * v_cloneOutput) if _ok(v_cast_loc4.get("echo")) else v_damage))
			if _ok((_bits(v_cast_loc4.get("elementMask")) & _bits((_value(v_cast_loc4.get("elementMask")) - 1)))):
				_ensure(v_cast_loc4, "fusedTargets", Ledger.new(false, []))
				if (not _ok(_has(v_cast_loc4.get("fusedTargets"), v_enemy))):
					v_applyFusion(v_cast_loc4.get("elementMask"), v_enemy, v_cast_loc4.get("point"), ((_value((3 * _value(v_cast_loc4.get("echoPower")))) * v_cloneOutput) if _ok(v_cast_loc4.get("echo")) else null), v_cast_loc4.get("weights"))
					_add(v_cast_loc4.get("fusedTargets"), v_enemy)
			else:
				if (not _ok(_has(v_cast_loc4.get("baseTargets"), v_enemy))):
					v_baseEffect(v_enemy, v_cast_loc4.get("element"), ((_value(v_cast_loc4.get("echoPower")) * v_cloneOutput) if _ok(v_cast_loc4.get("echo")) else v_game.get("power")))
					_add(v_cast_loc4.get("baseTargets"), v_enemy)
			v_enemy["flash"] = 0.13
			_change(v_game, "hit", "+=", v_cast_loc4.get("hitRate"))
			v_game["missTimer"] = 0
			_bump(v_cast_loc4, "totalHits", 1, false)
			if ((_ok(v_cast_loc4.get("mapOnly")) and _ok(v_enemy.get("ember"))) and (_same(v_cast_loc4.get("element"), 0))):
				_write(v_enemy.get("ember"), "mapOnly", true)
			v_addSparks(v_enemy.get("x"), v_enemy.get("y"), _read(v_elements, v_cast_loc4.get("element")).get("light"), 5, "ember", v_cast_loc4.get("mapOnly"))
			if (_value(v_enemy.get("hp")) <= _value(0)):
				v_defeat(v_enemy)
		if _ok(v_connected):
			_invoke(v_soundscape.get("play"), ["hit", v_cast_loc4.get("element")])
		_bump(v_cast_loc4, "pulse", 1, false)
		if (_same(v_cast_loc4.get("pulse"), v_pulses)):
			_invoke(v_soundscape.get("play"), ["tail", v_cast_loc4.get("element")])
		v_cast_loc4["next"] = _plus(v_game.get("time"), 0.14)
		if (((not _ok(v_cast_loc4.get("echo"))) and (_same(v_cast_loc4.get("pulse"), v_pulses))) and (not _ok(v_cast_loc4.get("totalHits")))):
			_change(v_game, "hit", "*=", 0.95)
	v_game["casts"] = _filter(v_game.get("casts"), part_advanceCasts_181832)

func v_isRangedWave():
	return _includes([7, 12, 17], _plus(v_game.get("wave"), 1))

func v_spawnEnemy(p_laneX: Variant = null):
	if p_laneX==null:p_laneX=Director.flank(self)
	var v_first = _length(v_game.get("enemies"))
	if (_value(v_game.get("wave")) >= _value(40)):
		v_spawnFrontier(p_laneX)
		return v_prepareArrival(v_first)
	var v_wave = _read(v_waves, v_game.get("wave"))
	var v_last = (_same(v_game.get("spawned"), (_value(v_wave.get("count")) - 1)))
	var v_boss = ((_same(v_wave.get("kind"), "boss")) if _test(v_last) else _last)
	var v_captain = ((_same(v_wave.get("kind"), "captain")) if _test(v_last) else _last)
	var v_training = (_same(v_game.get("wave"), 0))
	var v_rare = ((_same(v_game.get("spawned"), v_wave.get("rareAt"))) if _test((not _ok(v_last))) else _last)
	var v_rangedWave = v_isRangedWave()
	var v_shooter = (_last if _test((_last if _test((_last if _test((_last if _test(v_rangedWave) else v_boss)) else v_captain)) else v_rare)) else ((_last if _test((_same(v_game.get("spawned"), 4))) else (_same(v_game.get("spawned"), 9))) if _ok(v_training) else (_same(_mod(v_game.get("spawned"), 3), 1))))
	var v_normalHp = _plus((24 if _ok(v_training) else _plus(34, (_value(v_game.get("wave")) * 5))), (12 if _ok(v_shooter) else 0))
	var v_siegeTier = floori((_value(_plus(v_game.get("wave"), 1)) / float(3)))
	var v_baseHp = (_plus(630, (_value(v_game.get("wave")) * 25)) if _ok(v_boss) else (_plus(215, (_value(v_game.get("wave")) * 16)) if _ok(v_captain) else ((v_normalHp * 2.5) if _ok(v_rare) else v_normalHp)))
	var v_reinforcement = (0 if _ok(v_training) else (_value(v_game.get("spawned")) / float(_value((_value(v_wave.get("count")) - 1)))))
	var v_veteranBonus = (max(0, (v_siegeTier - 1)) * 0.025)
	var v_hp = roundi((((v_baseHp * _plus(1, (v_siegeTier * 0.2))) * _plus(1, (v_reinforcement * 0.12))) * _plus(1, v_veteranBonus)))
	var v_x = (_plus((v_W / float(2)), _read([0, (-110), 120], v_game.get("spawned"))) if _ok(((_value(v_game.get("spawned")) < _value(3)) if _test(v_training) else _last)) else _range_random(_plus(v_LEFT, 40), (v_RIGHT - 40)))
	var v_baseSkin = (5 if _ok(v_boss) else (4 if _ok(v_captain) else (3 if _ok(v_rare) else (1 if _ok(v_shooter) else (2 if _ok((_same(_mod(v_game.get("spawned"), 3), 2))) else 0)))))
	var v_skin = v_campaignSkin(v_baseSkin, (_last if _test((_last if _test(v_boss) else v_captain)) else v_rare), v_rangedWave)
	var v_defenderHp = (roundi((v_hp * 2.6)) if _ok((_same(v_skin, 9))) else v_hp)
	var v_flankSlot = (_value(_mod(v_game.get("spawned"), 12)) - 3)
	var v_flank = ((not _ok(v_captain)) if _test(((not _ok(v_boss)) if _test(((_value(v_flankSlot) < _value(3)) if _test(((_value(v_flankSlot) >= _value(0)) if _test((_value(v_game.get("wave")) >= _value(3))) else _last)) else _last)) else _last)) else _last)
	var v_leftFlank = (_same(_mod(_plus(floori((_value(v_game.get("spawned")) / float(12))), v_game.get("wave")), 2), 0))
	var v_entryX = (_plus((_plus(v_LEFT, 170) if _ok(v_leftFlank) else (v_RIGHT - 170)), ((v_x - (v_W / float(2))) * 0.12)) if _ok(v_flank) else v_x)
	_push(v_game.get("enemies"), [{"x": (_last if _defined(p_laneX) else ((v_W / float(2)) if _ok((_last if _test(v_boss) else v_captain)) else v_entryX)), "y": 26, "carriesEquipment": (_same(v_game.get("spawned"), _read(v_game.get("siege").get("gearCarriers"), v_game.get("wave")))), "breacher": ((_same(v_flankSlot, 0)) if _test((v_flank if _test((not _ok(v_rangedWave))) else _last)) else _last), "speed": (_value((25 if _ok(v_boss) else _invoke(v_random, _items(v_wave.get("speed"))))) * _plus(1, (v_siegeTier * 0.015))), "siegeTier": v_siegeTier, "radius": (34 if _ok(v_boss) else (25 if _ok(v_captain) else (20 if _ok(v_rare) else (14 if _ok(v_shooter) else 13)))), "skin": v_skin, "siegeTime": null, "hp": v_defenderHp, "maxHp": v_defenderHp, "boss": v_boss, "captain": v_captain, "rare": v_rare, "shooter": (_includes([7, 11, 12, 13], v_skin) if _ok((_value(v_skin) >= _value(6))) else v_shooter), "shot": (0.72 if _ok(v_boss) else _range_random(0.9, 1.7)), "element": _read(v_enemySpecies, v_skin).get("element"), "phase": _range_random(0, v_TAU), "flash": 0}])
	var v_swarmWave = (_last if _test((_same(v_game.get("wave"), 4))) else (_same(v_game.get("wave"), 14)))
	if (((((not _ok(v_training)) and (_ok(v_swarmWave) or (_same(_mod(v_game.get("spawned"), 2), 0)))) and (not _ok(v_rare))) and (not _ok(v_boss))) and (not _ok(v_captain))):
		var v_leader = _at(v_game.get("enemies"), (-1))
		var v_normalPackSize = (4 if _ok((_value(v_game.get("wave")) < _value(5))) else (5 if _ok((_value(v_game.get("wave")) < _value(10))) else 6))
		var v_count = _plus(v_normalPackSize, (2 if _ok(v_swarmWave) else 0))
		var v_i = 0
		while (_value(v_i) < _value(v_count)):
			var v_packSkin = (1 if _ok(v_rangedWave) else (2 if _ok(_mod(v_i, 2)) else 0))
			var v_bodyHp = max(1, roundi((v_hp * 0.22)))
			_push(v_game.get("enemies"), [_combine([v_leader, {"carriesEquipment": false, "x": clamp(_plus(v_leader.get("x"), ((v_i - ((v_count - 1) / float(2))) * 33)), _plus(v_LEFT, 16), (v_RIGHT - 16)), "y": _plus(_plus(v_leader.get("y"), 12), (12 * _mod(v_i, 2))), "skin": v_packSkin, "element": _read(v_enemySpecies, v_packSkin).get("element"), "hp": v_bodyHp, "maxHp": v_bodyHp, "phase": _range_random(0, v_TAU), "shot": _range_random(0.9, 2.4), "shooter": v_rangedWave, "breacher": false, "pack": true, "radius": 12}])])
			v_i += 1
	v_prepareArrival(v_first)
	if (_ok(v_boss) or _ok(v_captain)):
		_invoke(v_soundscape.get("creature"), [_at(v_game.get("enemies"), (-1)), "arrive"])
	if _ok(v_boss):
		v_showNotice(_plus(_read(v_enemySpecies, v_skin).get("name"), " · Boss"), 3)
	else:
		if _ok(v_captain):
			v_showNotice("裂縫守衛 · 小王", 2)
	_bump(v_game, "spawned", 1, false)

func v_enemyAim(p_enemy: Variant = null):
	var v_lure = v_game.get("devices").get("shade")
	var v_target = (_last if _test((_last if _test((_last if _test(v_nearestFort(p_enemy, 250)) else (v_lure if _ok(((_value(v_lure.get("end")) > _value(v_game.get("time"))) if _test(((_value(_read(v_lure, "hp")) > _value(0)) if _test((not _ok(p_enemy.get("boss")))) else _last)) else _last)) else null))) else v_nearest(p_enemy, v_game.get("siege").get("clones")))) else v_game.get("player"))
	return atan2((_value(v_target.get("y")) - _value(p_enemy.get("y"))), (_value(v_target.get("x")) - _value(p_enemy.get("x"))))

func v_attack(p_enemy: Variant = null, p_lockedAngle: Variant = null, p_burst: Variant = null):
	p_enemy["attackedAt"] = v_game.get("time")
	var v_angle = (_last if _defined((_last if _defined(p_lockedAngle) else p_enemy.get("aimAngle"))) else v_enemyAim(p_enemy))
	p_enemy["releaseBearing"] = v_angle
	var v_angles = (_last if _test(p_burst) else v_planVolley(p_enemy, v_angle))
	_invoke(v_soundscape.get("creature"), [p_enemy, "attack"])
	_invoke(v_soundscape.get("play"), ["enemy", p_enemy.get("element")])
	for u_186023 in _items(v_angles):
		var v_offset = u_186023
		var v_speed = (230 if _ok(p_enemy.get("boss")) else (147 if _ok((_same(v_game.get("wave"), 0))) else 210))
		_push(v_game.get("bullets"), [{"source": p_enemy, "freezeUntil": 0. if p_enemy.get("boss") else v_game.devices.get("glassEnd",0.), "birth": v_game.get("time"), "skin": p_enemy.get("skin"), "element": p_enemy.get("element"), "x": p_enemy.get("x"), "y": p_enemy.get("y"), "vx": (cos(_plus(v_angle, v_offset)) * v_speed), "vy": (sin(_plus(v_angle, v_offset)) * v_speed), "r": (5 if _ok(p_enemy.get("boss")) else 4), "damage": _plus((16 if _ok(p_enemy.get("boss")) else (5 if _ok(p_enemy.get("pack")) else (6 if _ok((_value(v_game.get("wave")) < _value(3))) else 10))), (_last if _test(p_enemy.get("siegeTier")) else 0))}])

func v_enemyGold(p_enemy: Variant = null):
	if _ok(p_enemy.get("boss")):
		return 30
	if _ok(p_enemy.get("captain")):
		return 15
	if _ok(p_enemy.get("rare")):
		return 6
	var group = _ok(p_enemy.get("pack"))
	if not group and v_game.wave == 0:
		return 1
	# Keep the two streaks across waves. A PC15 checkpoint can already have
	# 15–19 small kills banked, so pay the quotient and carry the remainder.
	var progress_key = "packKillsForCoin" if group else "regularKillsForCoin"
	var quota = 15 if group else 3
	var kills = int(v_game.get(progress_key, 0)) + 1
	v_game[progress_key] = kills % quota
	return floori(kills / float(quota))

func v_defeat(p_enemy: Variant = null):
	Atelier.note_defeat(v_game,p_enemy)
	v_frontierDefeat(p_enemy)
	if _ok(p_enemy.get("part")):
		return null
	_invoke(v_soundscape.get("creature"), [p_enemy, "death"])
	_invoke(v_soundscape.get("play"), ["death", p_enemy.get("skin")])
	v_rememberFall("enemy", p_enemy)
	_bump(v_game, "defeated", 1, false)
	if (_ok(v_game.get("devices").get("levels").get("bounty")) and (_same(_bump(v_game.get("devices"), "bountyKills", 1, true), 100))):
		_write(v_game.get("devices"), "bountyKills", 0)
		Weave.record(v_game,"賞金沙漏","money",1+v_game.devices.levels.bounty)
		_change(v_game, "gold", "+=", _plus(1, v_game.get("devices").get("levels").get("bounty")))
		v_addSparks(p_enemy.get("x"), p_enemy.get("y"), "#ffda80", 8, "star")
	_push(v_game.get("drops"), [{"x": p_enemy.get("x"), "y": p_enemy.get("y"), "age": 0, "gear": (null if _ok(p_enemy.get("pack")) else v_rollEquipment(p_enemy, v_game.get("defeated"))), "xp": (4 if _ok(p_enemy.get("pack")) else (75 if _ok(p_enemy.get("boss")) else (55 if _ok(p_enemy.get("captain")) else (45 if _ok(p_enemy.get("rare")) else 24)))), "gold": v_enemyGold(p_enemy), "reward": ("boss" if _ok(p_enemy.get("boss")) else ("captain" if _ok(p_enemy.get("captain")) else ("rare" if _ok(p_enemy.get("rare")) else null)))}])
	v_addSparks(p_enemy.get("x"), p_enemy.get("y"), "#f6d795", (32 if _ok(p_enemy.get("boss")) else 14), "star")

func v_advanceLoot(p_drop: Variant = null, p_player: Variant = null, p_dt: Variant = null):
	_change(p_drop, "age", "+=", p_dt)
	if (_value(p_drop.get("age")) <= _value(0.15)):
		return false
	if (not _ok(p_drop.get("flight"))):
		var v_span = _dist(p_drop, p_player)
		var v_midpoint = (_value(_plus(p_drop.get("x"), p_player.get("x"))) / float(2))
		var v_side = (1 if _ok((_value(v_midpoint) < _value((v_W / float(2))))) else (-1))
		var v_bend = clamp(_plus(68, (v_span * 0.42)), 72, 210)
		p_drop["flight"] = {"startX": p_drop.get("x"), "startY": p_drop.get("y"), "bendX": clamp(_plus(v_midpoint, (v_side * v_bend)), (v_LEFT - 102), _plus(v_RIGHT, 102)), "archY": max(16, (_value(min(p_drop.get("y"), p_player.get("y"))) - (v_bend * 0.68))), "duration": clamp(_plus(0.46, (v_span / float(780))), 0.48, 1.45)}
	var v_f = p_drop.get("flight")
	var v_t = clamp((_value((_value(p_drop.get("age")) - 0.15)) / float(_value(v_f.get("duration")))), 0, 1)
	var v_u = (1 - v_t)
	p_drop["x"] = _plus(_plus((((v_u * v_u) * v_u) * _value(v_f.get("startX"))), (((3 * v_u) * v_t) * _value(v_f.get("bendX")))), (((v_t * v_t) * v_t) * _value(p_player.get("x"))))
	p_drop["y"] = _plus(_plus(_plus((((v_u * v_u) * v_u) * _value(v_f.get("startY"))), ((((3 * v_u) * v_u) * v_t) * _value(v_f.get("archY")))), ((((3 * v_u) * v_t) * v_t) * _value((_value(p_player.get("y")) - 50)))), (((v_t * v_t) * v_t) * _value(p_player.get("y"))))
	return (_same(v_t, 1))

func v_collect(p_drop: Variant = null):
	if _ok(p_drop.get("gear")):
		_push(v_game.get("siege").get("gearQueue"), [p_drop.get("gear")])
		for u_188715 in _items(([v_game.get("player")] + _items(v_game.get("siege").get("clones")))):
			var v_actor = u_188715
			if (_value(v_actor.get("hp")) <= _value(0)):
				continue
			var v_heal = (v_game.get("pickupHeal") if _ok((_same(v_actor, v_game.get("player")))) else v_actor.get("pickupHeal"))
			var v_armor = (v_game.get("siege").get("armor") if _ok((_same(v_actor, v_game.get("player")))) else v_actor.get("armor"))
			if is_same(v_actor,v_game.player) and _value(v_heal)>0:Weave.record(v_game,"護身藥囊","hp",minf(v_actor.maxHp-v_actor.hp,v_heal*(2 if v_actor.hp<30 else 1)))
			v_actor["hp"] = min(v_actor.get("maxHp"), _plus(_plus(v_actor.get("hp"), (v_heal * _value((2 if _ok((_value(v_actor.get("hp")) < _value(30))) else 1)))), (_last if _test(_read(v_armor, "pickupHeal")) else 0)))
	_change(v_game, "gold", "+=", p_drop.get("gold"))
	if (_ok(p_drop.get("gear")) or _ok(p_drop.get("reward"))):
		_bump(v_game, "shards", 1, false)
	_change(v_game, "xp", "+=", p_drop.get("xp"))
	while (_value(v_game.get("xp")) >= _value(v_game.get("xpNeeded"))):
		_change(v_game, "xp", "-=", v_game.get("xpNeeded"))
		_bump(v_game, "level", 1, false)
		v_game["levelGlowAt"] = v_game.get("time")
		if (_same(v_game.get("siege").get("role"), 1)):
			v_puppetLevelUp()
		_change(v_game, "xpNeeded", "+=", (24 if _ok((_value(v_game.get("level")) < _value(5))) else 32))
		if ((_same(_mod(v_game.get("level"), 6), 0)) and (_value(v_game.get("level")) <= _value(18))):
			var v_s = v_game.get("siege")
			_bump(v_s, "tier", 1, false)
			v_s["rankGlowAt"] = v_game.get("time")
			if (_same(v_s.get("role"), 0)):
				v_addClones(v_s.get("summonFactor"))
			if (_same(v_s.get("role"), 1)):
				v_musterPuppets()
			if (_same(v_s.get("role"), 3)):
				v_upgradeTowers(v_s)
			v_showNotice(_plus(_plus(_read(v_signatureNames, v_s.get("role")), " · Lv "), _plus(v_s.get("tier"), 1)), 2)
	if (_ok(p_drop.get("reward")) and ((not _same(p_drop.get("reward"), "rare")) or (_same(_mod(_plus(v_game.get("wave"), 1), 5), 3)))):
		_push(v_game.get("rewards"), [p_drop.get("reward")])
	_invoke(v_soundscape.get("play"), ["drop"])

func part_hurtActor_191384(p_c, from_actor):
	return (not _same(p_c, from_actor))

func v_hurtActor(p_actor: Variant = null, p_amount: Variant = null, p_source: Variant = null):
	if p_source == null: p_source = null
	if ((((_same(p_actor, v_game.get("player"))) and (_value(v_game.get("wardUntil")) > _value(v_game.get("time")))) and _ok(v_game.get("reflectWard"))) and (_value(_read(p_source, "hp")) > _value(0))):
		v_game["reflectWard"] = false
		v_sharedHit(p_source, 0.45, 4, "星紋護盾")
	if ((_value(p_actor.get("hp")) <= _value(0)) or ((_same(p_actor, v_game.get("player"))) and _ok(v_phaseActive.call()))):
		return false
	if (_value(p_actor.get("invulnerable")) > _value(0)):
		if (_value(v_game.get("wardUntil")) > _value(v_game.get("time"))):
			_invoke(v_soundscape.get("play"), ["block"])
		return false
	var v_echo = (not _same(p_actor, v_game.get("player")))
	var v_armor = (p_actor.get("armor") if _ok(v_echo) else v_game.get("siege").get("armor"))
	var v_ward = (p_actor.get("ward") if _ok(v_echo) else v_game.get("ward"))
	var v_normal = max(1, (p_amount - (_last if _test(_read(v_armor, "guard")) else 0)))
	var v_taken = ((v_normal * v_cloneVulnerability) if _ok(v_echo) else v_useFeedback(v_normal))
	if (_value(v_taken) <= _value(0)):
		return false
	if (not _ok(v_echo)):
		_change(v_performanceLog(), "wounds", "+=", min(v_taken, p_actor.get("hp")))
	p_actor["hp"] = max(0, (_value(p_actor.get("hp")) - v_taken))
	if (not _ok(v_echo)):
		v_relicHurt(v_taken)
		v_checkPhase()
	p_actor["hitAt"] = v_game.get("time")
	if (((not _ok(v_echo)) and (_value(p_actor.get("hp")) > _value(0))) and (_value(p_actor.get("hp")) <= _value((_value(p_actor.get("maxHp")) * 0.3)))):
		_invoke(v_soundscape.get("hero"), ["warning", 3])
	_invoke(v_soundscape.get("play"), ["hurt", (1 if _ok(v_echo) else v_game.get("siege").get("role"))])
	p_actor["invulnerable"] = _plus(_plus(0.65, v_ward), (_last if _test(_read(v_armor, "grace")) else 0))
	if _ok(_read(v_armor, "thorns")):
		for u_191058 in _items(v_game.get("enemies")):
			var v_enemy = u_191058
			if ((_value(v_enemy.get("hp")) > _value(0)) and (_value(_dist(v_enemy, p_actor)) <= _value(160))):
				v_strike(v_enemy, (_value(v_armor.get("thorns")) * (v_cloneOutput if _ok(v_echo) else 1)), "#a0d8aa", 0, ("分身" if _ok(v_echo) else "荊棘反擊"))
	if (_ok(v_echo) and (_same(p_actor.get("hp"), 0))):
		v_retireClone(p_actor)
		v_addSparks(p_actor.get("x"), p_actor.get("y"), "#9ce4ea", 12, "star")
		_write(v_game.get("siege"), "clones", _filter(v_game.get("siege").get("clones"), part_hurtActor_191384.bind(p_actor)))
	return true

func v_damagePlayer(p_amount: Variant = null, p_source: Variant = null):
	if (not _ok(v_hurtActor(v_game.get("player"), p_amount, p_source))):
		return null
	if (_value(v_game.get("hurtPenalty")) <= _value(0)):
		_change(v_game, "hit", "*=", 0.9)
		v_game["hurtPenalty"] = 2
	v_game["impact"] = 0.29

func part_movePlayer_191687(p_code):
	return (_has(v_keys, p_code) if _test((not _same(_read(v_wallAim, "input"), "key"))) else _last)

func v_movePlayer(p_dt: Variant = null):
	var v_player = v_game.get("player")
	var v_arrow = part_movePlayer_191687
	var v_keyboardX = (_number((_last if _test(_has(v_keys, "KeyD")) else _invoke(v_arrow, ["ArrowRight"]))) - _number((_last if _test(_has(v_keys, "KeyA")) else _invoke(v_arrow, ["ArrowLeft"]))))
	var v_keyboardY = (_number((_last if _test(_has(v_keys, "KeyS")) else _invoke(v_arrow, ["ArrowDown"]))) - _number((_last if _test(_has(v_keys, "KeyW")) else _invoke(v_arrow, ["ArrowUp"]))))
	var v_x = _plus(_plus(v_keyboardX, v_touchMove.get("x")), v_padMove.get("x"))
	var v_y = _plus(_plus(v_keyboardY, v_touchMove.get("y")), v_padMove.get("y"))
	var v_length = max(Vector2(v_x, v_y).length(), 1)
	var v_speed = (_value((_value(v_player.get("speed")) * _value(_plus(1, (_last if _test(_read(v_game.get("siege").get("armor"), "stride")) else 0))))) * (1.5 if _ok(v_phaseActive.call()) else 1))
	var v_previousX = v_player.get("x")
	var v_previousY = v_player.get("y")
	v_player["x"] = clamp(_plus(v_player.get("x"), (((v_x / float(v_length)) * v_speed) * p_dt)), v_walkableWall.get("left"), v_walkableWall.get("right"))
	v_player["y"] = clamp(_plus(v_player.get("y"), (((v_y / float(v_length)) * v_speed) * p_dt)), v_walkableWall.get("top"), v_walkableWall.get("bottom"))
	var v_travelled = Vector2((_value(v_player.get("x")) - v_previousX), (_value(v_player.get("y")) - v_previousY)).length()
	if _ok(v_game.get("devices").get("levels").get("wheel")):
		_write(v_game.get("devices"), "travel", min(180, _plus(v_game.get("devices").get("travel"), v_travelled)))
	v_player["moving"] = (_value(v_travelled) > _value(0))
	if _ok(v_travelled):
		v_relicMove(v_travelled, (_value(v_player.get("x")) - v_previousX))
	if _ok(v_player.get("moving")):
		v_advanceStride(v_player, (_value(v_player.get("x")) - v_previousX), (_value(v_player.get("y")) - v_previousY))
	var v_aim = v_liveHandAim()
	if (_ok(v_game.get("siege").get("placing")) or (_ok(v_aim) and (_same(v_handType(v_chosenCards.call()), "four")))):
		v_faceDirection(v_player, 0, (-1))
	else:
		if _ok(v_aim):
			v_faceDirection(v_player, (_value(v_aim.get("x")) - _value(v_player.get("x"))), (_value(v_aim.get("y")) - _value(v_player.get("y"))))
		else:
			if (_value((_value(v_game.get("time")) - _value((_last if _defined(v_player.get("castAt")) else (-1))))) >= _value(0.36)):
				v_faceDirection(v_player, v_x, v_y)

func v_advanceStride(p_actor: Variant = null, p_dx: Variant = null, p_dy: Variant = null):
	var v_distance = Vector2(p_dx, p_dy).length()
	var v_step = floori((_value(p_actor.get("walkPhase")) * 2))
	p_actor["walkPhase"] = _mod(_plus(p_actor.get("walkPhase"), (v_distance / float(86))), 1)
	if (not _same(v_step, floori((_value(p_actor.get("walkPhase")) * 2)))):
		_invoke(v_soundscape.get("play"), [("servo" if _ok((_same(v_game.get("siege").get("role"), 3))) else "step"), v_game.get("siege").get("role")])
	var v_previousFacing = p_actor.get("walkFacing")
	p_actor["walkFacing"] = _mod(_plus(roundi((atan2(p_dx, (-p_dy)) / float((PI / float(4))))), 8), 8)
	if ((not _same(v_previousFacing, null)) and (_value(cos((_value((_value((_value(p_actor.get("walkFacing")) - v_previousFacing)) * PI)) / float(4)))) < _value(0.01))):
		_invoke(v_soundscape.get("play"), ["turn"])

func v_faceDirection(p_player: Variant = null, p_dx: Variant = null, p_dy: Variant = null):
	if (_ok(p_dx) or _ok(p_dy)):
		p_player["facing"] = _mod(_plus(roundi((atan2(p_dx, (-p_dy)) / float((PI / float(4))))), 8), 8)

func v_interruptBreach(p_enemy: Variant = null):
	p_enemy["breachStart"] = null
	p_enemy["breachSpent"] = true
	p_enemy["siegeTime"] = _plus(v_game.get("time"), 2.7)
	v_addSparks(p_enemy.get("x"), p_enemy.get("y"), "#88e8ff", 12, "shard")

func v_recoverActor(p_actor: Variant = null, p_stats: Variant = null, p_gear: Variant = null, p_dt: Variant = null):
	if (_value(p_actor.get("hp")) <= _value(0)):
		return null
	var v_resting = ((not _ok(p_actor.get("moving"))) if _test((_same(p_actor, v_game.get("player")))) else _last)
	p_actor["hp"] = min(p_actor.get("maxHp"), _plus(p_actor.get("hp"), ((3 if _ok(v_resting) else 0.4) * p_dt)))
	_change(p_actor, "invulnerable", "-=", p_dt)
	if (_value(p_actor.get("mana")) >= _value(p_actor.get("maxMana"))):
		if (_same(p_actor, v_game.get("player"))):
			v_overflowMana(p_dt)
		p_stats["manaTimer"] = 0
		return null
	_change(p_stats,"manaTimer","+=",natural_mana(p_dt,v_resting,p_stats,p_gear))
	if p_stats.manaTimer+1e-9>=MANA_UNIT:
		_bump(p_actor, "mana", 1, false)
		p_stats.manaTimer=maxf(0.,p_stats.manaTimer-MANA_UNIT)

func part_update_194783(p_f):
	return (_value((_value(v_game.get("time")) - _value(p_f.get("at")))) < _value(0.42))

func part_update_195089(p_f, from_kind):
	return (_same(p_f.get("kind"), from_kind))

func part_update_195058(p_kind):
	return _some(v_game.get("siege").get("fields"), part_update_195089.bind(p_kind))

func part_update_201231(p_enemy):
	return (_value(p_enemy.get("hp")) > _value(0))

func part_update_201310(p_enemy):
	return (_value(p_enemy.get("hp")) > _value(0))

func part_update_202230(p_bullet):
	return ((_value(p_bullet.get("x")) < _value(v_RIGHT)) if _test(((_value(p_bullet.get("x")) > _value(v_LEFT)) if _test(((_value(p_bullet.get("y")) > _value(0)) if _test(((_value(p_bullet.get("y")) < _value(_plus(v_WALL_BOTTOM, 20))) if _test((not _ok(p_bullet.get("spent")))) else _last)) else _last)) else _last)) else _last)

func part_update_202511(p_drop):
	return (not _ok(p_drop.get("collected")))

func part_update_202722(p_particle):
	return (_value(p_particle.get("life")) > _value(0))

# Simulation loop. The renderer may shed decorations but never skips this step.
func v_update(p_dt: Variant = null):
	if _ok(v_game.get("transition")):
		v_advanceChapter(p_dt)
		return null
	var u_194495 = v_game
	var v_player = _read(u_194495, "player")
	_change(v_game, "time", "+=", p_dt)
	v_tickDuo(p_dt)
	v_updateStrategy()
	v_updateSignatureRites()
	v_game["impact"] = max(0, (_value(v_game.get("impact")) - p_dt))
	_change(v_game, "hurtPenalty", "-=", p_dt)
	v_movePlayer(p_dt)
	v_recoverActor(v_player, v_game, v_game.get("siege"), p_dt)
	if _ok(v_game.get("shotEnds")):
		v_game["shotEnds"] = _filter(v_game.get("shotEnds"), part_update_194783)
	v_updateVolleys()
	Weave.tick(self)
	Director.tick(self)
	if ((_value(v_game.get("spawned")) < _value(_read(v_waves, v_game.get("wave")).get("count"))) and ((_value(v_game.get("time")) >= _value(v_game.get("nextSpawn"))) or (_ok(v_game.get("spawned")) and (not _ok(_length(v_game.get("enemies"))))))):
		v_spawnBatch()
		Director.cadence(self)
	v_tickSiege(p_dt)
	v_tickIceBook()
	v_updateFrontier(p_dt)
	v_tickRelics()
	var v_storm = part_update_195058
	var v_sandstorm = _invoke(v_storm, ["sand"])
	var v_fieldMoveScale = (0.5 if _ok(_invoke(v_storm, ["frost"])) else (0.8 if _ok(v_sandstorm) else 1))
	for u_195212 in _items(v_game.get("enemies")):
		var v_enemy = u_195212
		if (_value(v_enemy.get("hp")) <= _value(0)):
			continue
		var v_s = v_game.get("siege")
		if (_ok(v_enemy.get("ember")) and (_value(v_game.get("time")) >= _value(v_enemy.get("ember").get("at")))):
			v_registerContact(v_enemy, 1)
			if _ok(v_enemy.get("ember").get("mapOnly")):
				_write(v_enemy.get("contact"), "mapOnly", true)
			v_strike(v_enemy, v_enemy.get("ember").get("damage"), "#ff9360", 0, "餘燼", v_enemy.get("ember").get("mapOnly"))
			v_enemy["ember"] = null
			if (_value(v_enemy.get("hp")) <= _value(0)):
				continue
		var v_burn = v_enemy.get("fusionBurn")
		if (_ok(v_burn) and (_value(v_game.get("time")) >= _value(v_burn.get("next")))):
			v_registerContact(v_enemy, (_last if _test(v_burn.get("mask")) else 1))
			v_strike(v_enemy, (_value((_last if _defined(v_burn.get("damage")) else (3 * _value(v_game.get("power"))))) * _value((_last if _defined(v_burn.get("affinity")) else 1))), "#ff9565", 0, v_burn.get("source"))
			_change(v_burn, "next", "+=", 1)
			if (_value(v_burn.get("next")) > _value(v_burn.get("end"))):
				v_enemy["fusionBurn"] = null
			if (_value(v_enemy.get("hp")) <= _value(0)):
				continue
		var v_blind = v_blinded(v_enemy)
		if _ok(v_stunned(v_enemy)):
			v_enemy["aimAngle"] = null
			v_enemy["lockedFan"] = null
			v_enemy["siegeTime"] = null
			v_enemy["siegingGate"] = false
			_change(v_enemy, "flash", "-=", p_dt)
			continue
		var v_moveScale = (1 if _ok(v_airborne(v_enemy)) else min(v_fieldMoveScale, (v_enemy.get("chill") if _ok((_value(v_enemy.get("chillUntil")) > _value(v_game.get("time")))) else 1), (0.55 if _ok((_value(v_enemy.get("mineSlowUntil")) > _value(v_game.get("time")))) else 1)))
		var v_barrier = v_enemyFront(v_enemy)
		var v_beforeX = v_enemy.get("x")
		var v_beforeY = v_enemy.get("y")
		var v_wall = v_blockingWall(v_enemy)
		if ((_ok(v_wall) and (not _ok(v_blind))) and (_value((_last if _defined(v_enemy.get("nextWall")) else 0)) <= _value(v_game.get("time")))):
			v_enemy["nextWall"] = _plus(v_game.get("time"), 1.35)
			v_enemy["attackedAt"] = v_game.get("time")
			_change(v_wall, "hp", "-=", (12 if _ok(v_enemy.get("boss")) else (1 if _ok(v_enemy.get("pack")) else 4)))
			v_wall["hit"] = v_game.get("time")
			_invoke(v_soundscape.get("play"), ["armor"])
		var v_special = (v_frontierStep(v_enemy, (p_dt * v_moveScale), v_blind, (not _ok((not _ok(v_wall))))) if _test((_value(v_enemy.get("skin")) >= _value(14))) else _last)
		if ((_same(v_special, "hold")) or (_ok(v_wall) and (not _ok(v_enemy.get("shooter"))))):
			v_constrainEntry(v_enemy)
			_change(v_enemy, "flash", "-=", p_dt)
			if ((_same(v_enemy.get("skin"), 36)) and (_value(abs((v_beforeX - _value(v_enemy.get("x"))))) > _value(0.02))):
				v_enemy["direction"] = (2 * _value(sign((_value(v_enemy.get("x")) - v_beforeX))))
			continue
		if (((((not _ok(v_wall)) and (not _ok(v_special))) and (_value(v_enemy.get("y")) < _value(v_barrier))) and (not (_value(v_enemy.get("rootUntil")) > _value(v_game.get("time"))))) and (not _ok(v_contactFort(v_enemy)))):
			var v_inward = (0 if _ok((_value(v_enemy.get("skin")) >= _value(14))) else clamp((_value(((v_W / float(2)) - _value(v_enemy.get("x")))) * 0.037), (-15), 15))
			v_enemy["x"] = clamp(_plus(v_enemy.get("x"), (_value((_value(_plus(v_inward, (_value((0 if _ok((_value(v_enemy.get("skin")) >= _value(14))) else 12)) * _value(sin(_plus((_value(v_game.get("time")) * 2), v_enemy.get("phase"))))))) * p_dt)) * v_moveScale)), _plus(v_LEFT, v_enemy.get("radius")), (v_RIGHT - _value(v_enemy.get("radius"))))
			var v_previousY = v_enemy.get("y")
			v_enemy["y"] = min(v_barrier, _plus(v_enemy.get("y"), (_value((_value(v_enemy.get("speed")) * p_dt)) * v_moveScale)))
			var v_stride = (_last if _defined(v_enemy.get("stride")) else v_enemy.get("phase"))
			v_enemy["stride"] = _plus(v_stride, (_value((_value(v_enemy.get("y")) - v_previousY)) / float(_value((_value(v_enemy.get("radius")) * 2)))))
			if (not _same(floori(v_stride), floori(v_enemy.get("stride")))):
				_invoke(v_soundscape.get("play"), [("flap" if _ok((_same(v_enemy.get("skin"), 12))) else ("wing" if _ok(v_airborne(v_enemy)) else ("tread" if _ok((_last if _test(v_enemy.get("boss")) else v_enemy.get("captain"))) else ("scurry" if _ok(v_enemy.get("pack")) else "stone")))), v_enemy.get("skin")])
			v_enemy["siegeTime"] = null
		v_marchToGate(v_enemy, (p_dt * v_moveScale), v_barrier, v_wall)
		v_constrainEntry(v_enemy)
		if _ok(v_isWinged(v_enemy.get("skin"))):
			var v_dx = (_value(v_enemy.get("x")) - v_beforeX)
			var v_dy = (_value(v_enemy.get("y")) - v_beforeY)
			if (_value(_plus(abs(v_dx), abs(v_dy))) > _value(0.005)):
				v_enemy["direction"] = roundi(((atan2(v_dx, v_dy) * 4) / float(PI)))
			if (not _same(v_enemy.get("aimAngle"), null)):
				v_enemy["direction"] = roundi((_value((_value(atan2(cos(v_enemy.get("aimAngle")), sin(v_enemy.get("aimAngle")))) * 4)) / float(PI)))
		_change(v_enemy, "flash", "-=", p_dt)
		if (_ok(v_blind) and _ok(v_enemy.get("shooter"))):
			v_enemy["aimAngle"] = null
			if _ok(v_enemy.get("boss")):
				v_enemy["lockedFan"] = null
			v_enemy["shot"] = max(v_enemy.get("shot"), 0.55)
		if not v_enemy.get("signal") and ((not _ok(v_blind)) and _ok(v_enemy.get("shooter"))):
			_change(v_enemy, "shot", "-=", p_dt)
			if ((_value(v_enemy.get("shot")) <= _value((0.72 if _ok(v_enemy.get("boss")) else 0.55))) and (_same(v_enemy.get("aimAngle"), null))):
				if _ok(v_enemy.get("boss")):
					v_enemy["lockedFan"] = v_bossPattern(v_enemy)
				_invoke(v_soundscape.get("creature"), [v_enemy, "charge"])
				v_enemy["aimAngle"] = lock_target(v_enemy)
				_invoke(v_soundscape.get("play"), ["charge", v_enemy.get("element")])
			if (_value(v_enemy.get("shot")) <= _value(0)):
				v_attack(v_enemy)
				v_enemy["aimAngle"] = null
				if _ok(v_enemy.get("boss")):
					v_enemy["lockedFan"] = null
				v_enemy["shot"] = (1.2 if _ok(v_enemy.get("boss")) else (_range_random(3, 4.2) if _ok(v_enemy.get("pack")) else (_range_random(2.5, 3.3) if _ok((_value(v_game.get("wave")) < _value(3))) else _range_random(1.6, 2.4))))
		if (_ok(v_wall) or _ok(v_siegeBehavior(v_enemy, v_blind, v_barrier, p_dt))):
			continue
		var v_fort = v_contactFort(v_enemy)
		var v_decoy = (v_nearest(v_enemy, v_s.get("clones"), _plus(v_enemy.get("radius"), 30)) if _test((not _ok(v_fort))) else _last)
		if ((_ok(v_decoy) and (not _ok(v_blind))) and (_value((_last if _defined(v_enemy.get("nextMelee")) else 0)) <= _value(v_game.get("time")))):
			v_enemy["attackedAt"] = v_game.get("time")
			v_hurtActor(v_decoy, (12 if _ok(v_enemy.get("boss")) else 4))
			v_enemy["nextMelee"] = _plus(v_game.get("time"), 1.8)
			v_addSparks(v_decoy.get("x"), v_decoy.get("y"), "#b3e8fd", 6)
		var v_atDefense = (_last if _test(v_fort) else (v_inGateMouth(v_enemy.get("x")) if _test((_value(v_enemy.get("y")) >= _value(v_barrier))) else _last))
		if ((not _same(v_enemy.get("breachStart"), null)) and (((((not _ok(v_atDefense)) or _ok(v_blind)) or _ok(v_decoy)) or (_value(v_enemy.get("rootUntil")) > _value(v_game.get("time")))) or (_value((_value(v_enemy.get("breachHp")) - _value(v_enemy.get("hp")))) >= _value((_value(v_enemy.get("maxHp")) * 0.15))))):
			v_interruptBreach(v_enemy)
		v_enemy["siegingGate"] = ((not _ok(v_decoy)) if _test(((not _ok(v_blind)) if _test(((not _ok(v_fort)) if _test(v_atDefense) else _last)) else _last)) else _last)
		if ((_ok(v_atDefense) and (not _ok(v_blind))) and (not _ok(v_decoy))):
			var v_breachBonus = 0
			if (_ok(v_enemy.get("breacher")) and (not _ok(v_enemy.get("breachSpent")))):
				if (_value(v_enemy.get("rootUntil")) > _value(v_game.get("time"))):
					continue
				if (_same(v_enemy.get("breachStart"), null)):
					v_enemy["breachStart"] = v_game.get("time")
					v_enemy["breachHp"] = v_enemy.get("hp")
				if (_value((_value(v_game.get("time")) - _value(v_enemy.get("breachStart")))) < _value(v_breachWindup)):
					continue
				v_enemy["breachSpent"] = true
				v_enemy["breachStart"] = null
				v_breachBonus = _plus(2, floori((_value(v_enemy.get("siegeTier")) / float(2))))
				v_enemy["siegeTime"] = v_game.get("time")
			if (_same(v_enemy.get("siegeTime"), null)):
				v_enemy["siegeTime"] = _plus(v_game.get("time"), (2.5 if _ok(v_enemy.get("pack")) else 1.6))
			if (_value(v_game.get("time")) >= _value(v_enemy.get("siegeTime"))):
				if (_ok(v_enemy.get("pack")) and (not _ok(v_fort))):
					var v_section = floori((_value((_value(v_enemy.get("x")) - v_LEFT)) / float(128)))
					var v_opening = (_last if _test(_read(v_game.get("gateFront"), v_section)) else 0)
					if (_value(v_opening) > _value(v_game.get("time"))):
						v_enemy["siegeTime"] = v_opening
						continue
					_write(v_game.get("gateFront"), v_section, _plus(v_game.get("time"), 1.4))
				var v_damage = (_plus(1, floori((_value(v_enemy.get("siegeTier")) / float(3)))) if _ok(v_enemy.get("pack")) else _plus(_plus((7 if _ok(v_enemy.get("boss")) else (4 if _ok(v_enemy.get("captain")) else (1 if _ok((_same(v_game.get("wave"), 0))) else 2))), floori((_value((_last if _test(v_enemy.get("siegeTier")) else 0)) / float(2)))), v_breachBonus))
				v_enemy["attackedAt"] = v_game.get("time")
				_invoke(v_soundscape.get("creature"), [v_enemy, "siege"])
				if _ok(v_fort):
					v_damageFort(v_fort, v_damage)
				else:
					if _ok(v_gateHit(v_damage, v_enemy)):
						v_enemy["gateImpactAt"] = v_game.get("time")
						if ((_value(v_game.get("gate")) <= _value(25)) and (not _ok(v_game.get("warnedGate")))):
							v_game["warnedGate"] = true
							_invoke(v_soundscape.get("play"), ["warning"])
							_invoke(v_soundscape.get("hero"), ["warning", 3])
				v_enemy["siegeTime"] = _plus(v_game.get("time"), (4 if _ok(v_enemy.get("pack")) else 2.7))
				v_addSparks(v_enemy.get("x"), _plus(v_enemy.get("y"), 10), "#ffba6d", 8)
	v_game["enemies"] = _filter(v_game.get("enemies"), part_update_201231)
	v_advanceCasts()
	v_game["enemies"] = _filter(v_game.get("enemies"), part_update_201310)
	for u_201417 in _items(v_game.get("enemies")):
		var v_enemy_loc26 = u_201417
		v_constrainEntry(v_enemy_loc26)
	separate_ground(v_game.enemies,p_dt)
	if ((not _ok(_length(v_game.get("enemies")))) and (_value(v_game.get("spawned")) >= _value(_read(v_waves, v_game.get("wave")).get("count")))):
		_ensure(v_performanceLog(), "cleared", v_game.get("time"))
	if (_ok(_length(v_game.get("enemies"))) and (_value(v_player.get("mana")) >= _value(1))):
		_change(v_game, "missTimer", "+=", p_dt)
		if (_value(v_game.get("missTimer")) >= _value(_plus(_plus(v_game.get("hitDelay"), (_last if _test(_read(v_game.get("siege").get("charm"), "linger")) else 0)), 1))):
			v_game["hit"] = max(0, (_value(v_game.get("hit")) - _value(ceili((_value(v_game.get("hit")) * 0.1)))))
			if (not _ok(v_game.get("hit"))):
				v_game.stormPeak=0
				_merge(v_game.get("tier"), {"points": 0, "peak": 0, "low": 0, "threshold": 0, "penalty": false})
			_change(v_game, "missTimer", "-=", 1)
	for u_201957 in _items(v_game.get("bullets")):
		var v_bullet = u_201957
		if ((not _ok(v_bullet.get("rushing"))) and (_value((_value(v_game.get("time")) - _value(v_bullet.get("birth")))) > _value(0.12))):
			v_bullet["rushing"] = true
			_invoke(v_soundscape.get("play"), ["flyby", v_bullet.get("element")])
		var until=v_bullet.get("freezeUntil",0.)
		if until>v_game.time:continue
		var moving_dt=minf(p_dt,v_game.time-until)
		if moving_dt>0.:v_moveHostileShot(v_bullet, moving_dt)
	v_game["bullets"] = _filter(v_game.get("bullets"), part_update_202230)
	for u_202344 in _items(v_game.get("drops")):
		var v_drop = u_202344
		if _ok(v_advanceLoot(v_drop, v_player, p_dt)):
			v_drop["collected"] = true
			v_collect(v_drop)
	v_game["drops"] = _filter(v_game.get("drops"), part_update_202511)
	for u_202539 in _items(v_game.get("particles")):
		var v_particle = u_202539
		_change(v_particle, "life", "-=", p_dt)
		_change(v_particle, "x", "+=", (_value(v_particle.get("vx")) * p_dt))
		_change(v_particle, "y", "+=", (_value(v_particle.get("vy")) * p_dt))
	v_game["particles"] = _filter(v_game.get("particles"), part_update_202722)
	if (_value(v_game.get("gate")) > _value(25)):
		v_game["warnedGate"] = false
	else:
		if (not _ok(v_game.get("warnedGate"))):
			v_game["warnedGate"] = true
			_invoke(v_soundscape.get("play"), ["warning"])
			_invoke(v_soundscape.get("hero"), ["warning", 3])
	if ((not _ok(v_player.get("hp"))) or (not _ok(v_game.get("gate")))):
		return v_finish(false)
	if _ok(_length(v_game.get("siege").get("gearQueue"))):
		v_equipLoot()
		if (not _same(v_mode, "playing")):
			return null
	if _ok(_length(v_game.get("rewards"))):
		return v_displayReward()
	if v_game.get("prizes"):
		return Atelier.offer_gift(self)
	if (((((_value(v_game.get("spawned")) >= _value(_read(v_waves, v_game.get("wave")).get("count"))) and (not _ok(_length(v_game.get("enemies"))))) and (not _ok(_length(v_game.get("drops"))))) and (not _ok(_length(v_game.get("bullets"))))) and (not _ok(_length(v_game.get("mortars"))))):
		if (_same(v_game.get("intermission"), null)):
			# One award on a natural clear, before the next wave's shop opens.
			# A saved intermission resumes past this edge. Test skips bypass it.
			var opening_gold = 10 if v_game.wave < 3 else 0
			v_game.gold += opening_gold
			var v_quick = ((not _same(_read(v_waves, _plus(v_game.get("wave"), 1)).get("kind"), "boss")) if _test(((not _same(_mod(_plus(v_game.get("wave"), 1), 10), 0)) if _test(((_value(_plus(v_game.get("wave"), 1)) < _value(v_campaignLimit())) if _test((_value(v_game.get("wave")) >= _value(20))) else _last)) else _last)) else _last)
			v_game["intermission"] = _plus(v_game.get("time"), (0.7 if _ok(v_quick) else 1.15))
			var v_nextWave = _plus(v_game.get("wave"), 2)
			var v_scout = (v_frontierScout(v_nextWave) if _ok(((_value(v_nextWave) <= _value(60)) if _test((_value(v_nextWave) > _value(40))) else _last)) else ("繁殖潮將至 · 留 MP，用圓陣守密集敵群" if _ok(_includes([5, 15], v_nextWave)) else ("下一波全員遠攻 · 留出橫移避彈的空間" if _ok(_includes([7, 12, 17], v_nextWave)) else ("領主將至 · 留意兩翼的破城兵" if _ok((_same(_mod(v_nextWave, 10), 0))) else "敵軍重整 · 準備下一手牌"))))
			if opening_gold:v_scout="守城 +%d 金  ·  "%opening_gold+v_scout
			v_showNotice(("裂縫正在閉合" if _ok((_value(v_nextWave) > _value(v_campaignLimit()))) else v_scout), 2.4)
		if (_value(v_game.get("time")) >= _value(v_game.get("intermission"))):
			if (_same(v_game.get("wave"), (v_campaignLimit() - 1))):
				return v_finish(true)
			var v_nextDelta = v_nextPressure()
			for u_203964 in _items(([v_player] + _items(v_game.get("siege").get("clones")))):
				var v_actor = u_203964
				if (_value(v_actor.get("hp")) > _value(0)):
					if is_same(v_actor,v_player) and v_game.devices.levels.get("supply"):Weave.record(v_game,"城門補給站","hp",minf(v_actor.maxHp-v_actor.hp,4*v_game.devices.levels.supply),false)
					v_actor["hp"] = min(v_actor.get("maxHp"), _plus(_plus(v_actor.get("hp"), (v_game.get("waveHeal") if _ok((_same(v_actor, v_player))) else v_actor.get("waveHeal"))), (12 if _ok((_value(v_game.get("wave")) < _value(4))) else 0)))
			var gate_before_supply=v_game.gate
			v_game["gate"] = min(100, _plus(_plus(v_game.get("gate"), v_game.get("gateRepair")), ((_last if _test(v_game.get("devices").get("levels").get("supply")) else 0) if _ok((_value(v_game.get("gate")) < _value(50))) else 0)))
			Weave.ward(v_game,v_game.gate-gate_before_supply)
			v_launchNextWave(v_nextDelta)

func v_launchNextWave(p_nextDelta: Variant = null):
	v_game.erase("cinders")
	v_game.erase("beatAt")
	v_beginNextWave(p_nextDelta)
	Bazaar.grant(v_game)
	v_game.mailCount=0
	v_game["frontier"] = null
	if (_same(_mod(v_game.get("wave"), 10), 0)):
		v_enterChapter()
	if (_same(_read(v_waves, v_game.get("wave")).get("kind"), "boss")):
		_invoke(v_soundscape.get("alert"), ["boss"])
	else:
		_invoke(v_soundscape.get("play"), ["wave"])
	if _ok(v_isRangedWave()):
		v_showNotice("遠攻軍團 · 全員發射飛行道具", 4)
	if ((_value(v_game.get("wave")) >= _value(40)) and (not _ok(v_game.get("transition")))):
		v_showNotice(v_frontierScout(_plus(v_game.get("wave"), 1)), 2.2)
	if ((_same(v_game.get("wave"), 4)) or (_same(v_game.get("wave"), 14))):
		v_showNotice("超大量繁殖 · 敵群湧入", 4)
	if (_same(v_game.get("wave"), 3)):
		v_showNotice("側翼破城兵 · 橙圈蓄力時集中攻擊或定身", 4)
	if ((((_value(v_game.get("wave")) < _value(40)) and (_same(_mod(_plus(v_game.get("wave"), 1), 3), 0))) and (not _same(v_game.get("wave"), 14))) and (not _ok(v_isRangedWave()))):
		v_showNotice(_plus(_plus("敵軍強化 · 第 ", floori((_value(_plus(v_game.get("wave"), 1)) / float(3)))), " 階"), 2.8)
	v_game["nextSpawn"] = _plus(v_game.get("time"), 0.4)
	v_game["intermission"] = null
	v_game["spawned"] = 0
	_invoke(v_checkpoint.get("write"), [])

func v_canSkipWave():
	return ((_value(_plus(v_game.get("wave"), 1)) < _value(v_campaignLimit())) if _test(((not _ok(v_game.get("transition"))) if _test((v_game if _test(((not _ok(v_orientationBlocked)) if _test(((_same(v_mode, "playing")) if _test(v_trialActive) else _last)) else _last)) else _last)) else _last)) else _last)

func v_skipWave():
	if (not _ok(v_canSkipWave())):
		return null
	if (not _ok(_invoke(v_checkpoint.get("current"), []))):
		return _skip()
	var v_delta = v_performanceLog().get("delta")
	v_dispelBarrage()
	for u_205555 in _items(v_game.get("enemies")):
		var v_enemy = u_205555
		v_enemy["hp"] = 0
	_write(v_game.get("enemies"), "length", 0)
	_write(v_game.get("siege"), "focusEnemy", null)
	_write(v_game.get("siege").get("chains"), "length", 0)
	v_game["messageUntil"] = 0
	v_launchNextWave(v_delta)
	v_refreshHud()

func part_campaign_205855():
	return _read(["本局每次使用技 1，召喚雙倍分身。", "本局額外召喚等量進階傀儡，升技自動補員。普通傀儡可彼此合擊，進階傀儡獨立作戰。", "充能上限六格，每格雙投。配陷阱升級時每格六枚，每枚引爆次數上限翻倍。", "充能及場上上限增至六，每格部署雙塔，相隔約 6.5 個身位。"], v_game.get("siege").get("role"))

func part_campaign_206058():
	return (_same(v_game.get("siege").get("summonFactor"), 1))

func part_campaign_206101():
	var v_s = v_game.get("siege")
	v_s["summonFactor"] = 2
	if (_value(v_s.get("role")) >= _value(2)):
		v_s["deployCharges"] = min(v_chargeCapacity.call(v_s), _plus(v_s.get("deployCharges"), v_baseDeployCharges))
	v_musterPuppets()

func part_campaign_206351():
	return "每次成功打出牌型，有 50% 機率向原位免費再施放一次。"

func part_campaign_206401():
	return (not _ok(v_game.get("spellCombo")))

func part_campaign_206433():
	v_game["spellCombo"] = true

func part_campaign_206533():
	return "角色固定技能冷卻縮短 30%（每局一次）"

func part_campaign_206578():
	return (_same(v_game.get("siege").get("skillCooldownScale"), 1))

func part_campaign_206632():
	var v_s = v_game.get("siege")
	v_s["skillCooldownScale"] = 0.7
	if (_value(v_game.get("extraReady")) > _value(v_game.get("time"))):
		v_game["extraReady"] = _plus(v_game.get("extraStarted"), (_value(v_game.get("extraSkill").get("cd")) * 0.7))
	if (_value(v_s.get("cloneReady")) > _value(v_game.get("time"))):
		v_s["cloneReady"] = _plus(v_s.get("skillStartedAt"), (_value((_value(v_s.get("cloneReady")) - _value(v_s.get("skillStartedAt")))) * _value(v_s.get("skillCooldownScale"))))

func part_campaign_206993(p_n):
	return _plus(_plus(_plus(_plus("MP 上限 +", p_n), "，自然回復速度 +"), (p_n * 10)), "%。滿 MP 出三張或以上，消去身旁一發敵彈。")

func part_campaign_207062(p_n):
	_change(v_game.get("player"), "maxMana", "+=", p_n)
	_change(v_game.get("player"), "mana", "+=", p_n)
	_change(v_game, "manaRegen", "+=", (p_n * 0.1))
	_write(v_game.get("devices").get("levels"), "spring", 1)

func part_campaign_207213(p_n):
	return _plus(_plus(_plus(_plus("額外出牌回復速度 +", (p_n * 15)), "%，HIT 衰減延後 "), p_n), " 秒")

func part_campaign_207266(p_n):
	_change(v_game, "castSpeed", "+=", (p_n * 0.15))
	_change(v_game, "hitDelay", "+=", p_n)

func part_campaign_207361(p_n):
	return _plus(_plus(_plus(_plus("受擊無敵 +", _toFixed((p_n * 0.12), 2)), " 秒，拾裝回 "), (p_n * 2)), " HP，低於 30 HP 時藥囊療量加倍。")

func part_campaign_207441(p_n):
	_change(v_game, "ward", "+=", (p_n * 0.12))
	_change(v_game, "pickupHeal", "+=", (p_n * 2))

func part_campaign_207536(p_n):
	return _plus(_plus(_plus(_plus(_plus(_plus("每波結束回復 ", (p_n * 4)), " HP，修城 "), (p_n * 3)), "。守過一波時城門低於一半，額外修復 "), (p_n * 2)), "。")

func part_campaign_207607(p_n):
	_change(v_game, "waveHeal", "+=", (p_n * 4))
	_change(v_game, "gateRepair", "+=", (p_n * 3))
	_write(v_game.get("devices").get("levels"), "supply", _plus((_last if _test(v_game.get("devices").get("levels").get("supply")) else 0), (p_n * 2)))

func part_campaign_207769(p_n):
	return _plus(_plus(_plus(_plus("移速 +", (p_n * 7)), "%，普攻及武器攻速 +"), (p_n * 20)), "%")

func part_campaign_207817(p_n):
	_change(v_game.get("player"), "speed", "*=", _plus(1, (p_n * 0.07)))
	_change(v_game.get("siege"), "attackSpeed", "+=", (0.2 * p_n))

func part_campaign_207929(p_n):
	return _plus(_plus(_plus(_plus("施法距離 +", (p_n * 14)), "，範圍 +"), (p_n * 8)), "%。瞄準 300 距離外，落點附近一敵的射擊至少延遲 1 秒。")

func part_campaign_208003(p_n):
	_change(v_game, "rangeBonus", "+=", (p_n * 14))
	_change(v_game, "areaBonus", "+=", (p_n * 0.08))
	_write(v_game.get("devices").get("levels"), "lens", 1)

func part_campaign_208131(p_n):
	return _plus(_plus("柵欄耐久 +", (p_n * 32)), "，城門修復 20，攻城傷害減 1（最低 1）")

func part_campaign_208184(p_n):
	_change(v_game.get("siege"), "fence", "+=", (32 * p_n))
	_clear(v_game.get("siege").get("chippedFence"))
	Weave.record(v_game,"城防工事","gate",minf(20,100-v_game.gate))
	v_game["gate"] = min(100, _plus(v_game.get("gate"), 20))
	_bump(v_game.get("siege"), "wallArmor", 1, false)

func part_campaign_208373():
	return _plus(_plus("每棄一張未出手的水牌，隨機向一敵落下一枚冰錐，基礎水傷 ", v_iceBookDamage), "。")

func part_campaign_208436():
	return (not _ok(v_game.get("siege").get("ice")))

func part_campaign_208462():
	return _write(v_game.get("siege"), "ice", true)

func part_campaign_208518():
	return "城牆部署連射弩塔"

func part_campaign_208539():
	return v_addTower("tower")

func part_campaign_208593():
	return "部署範圍轟擊炮塔"

func part_campaign_208614():
	return v_addTower("cannon")

func part_campaign_208669(p_n):
	return _plus(_plus("魔法傷害 +", (p_n * 7)), "%")

func part_campaign_208695(p_n):
	return _change(v_game, "power", "+=", (p_n * 0.07))

func part_rollRarity_208909(p_weight, from_roll):
	return (_value(_advance(from_roll, -(p_weight), true)) < _value(0))

func v_rollRarity(p_source: Variant = null):
	var v_roll = [(v_runRandom() * 100)]
	return _findIndex((_last if _test(_read(v_rarityWeights, p_source)) else v_rarityWeights.get("level")), part_rollRarity_208909.bind(v_roll))

func part_displayReward_209268(p_r):
	return (_last if _test((not _ok(p_r.get("available")))) else _invoke(p_r.get("available"), []))

func part_displayReward_209561(p_a, from_part):
	return (_same(p_a.get("name"), from_part))

func part_displayReward_209514(p_part, from_option):
	return (_some(v_game.get("augments"), part_displayReward_209561.bind(p_part)) if _test((not _same(p_part, from_option.get("name")))) else _last)

func part_displayReward_209401(p_recipe, from_option):
	return (_some(p_recipe.get("parts"), part_displayReward_209514.bind(from_option)) if _test((_includes(p_recipe.get("parts"), from_option.get("name")) if _test((not _ok(_has(v_game.get("devices").get("evolved"), p_recipe.get("id"))))) else _last)) else _last)

func part_displayReward_209371(p_option):
	return _some(v_deviceEvolutions, part_displayReward_209401.bind(p_option))

func part_displayReward_209734(p_option, from_rarity):
	if p_option.has("grade"):return p_option.grade==from_rarity
	return ((_last if _test((not _ok(p_option.get("purpleOnly")))) else (_same(from_rarity, 3))) if _test((_last if _test((not _ok(p_option.get("legendaryOnly")))) else (_same(from_rarity, 4)))) else _last)

func part_displayReward_209896(p_option, from_canFinish, from_eligible):
	return (_invoke(from_canFinish, [p_option]) if _test(_invoke(from_eligible, [p_option])) else _last)

func part_displayReward_211520(p_r):
	return p_r.get("name")

func part_displayReward_210878(from_source, from_option, from_label, from_color, from_potency, from_button, from_effect, from_iconIndex):
	if ((not _same(v_mode, "reward")) or (not _ok(from_button.get("isConnected")))):
		return null
	if not part_displayReward_209268(from_option):return
	v_game.erase("offer")
	_push(v_game.get("augments"), [{"name": from_option.get("name"), "rarity": from_label, "color": from_color, "iconIndex": from_iconIndex, "skillRole": from_option.get("skillRole"), "effect": from_effect}])
	_invoke(from_option.get("apply"), [from_potency])
	Weave.acquired(v_game,from_option.name)
	var v_evolved = v_evolveDevices()
	if _ok(from_option.get("conduit")):
		return v_chooseConduit()
	if _ok(_length(v_game.get("rewards"))):
		v_displayReward()
	else:
		v_showNotice((_plus(_plus("技 1 · ", _read(v_kitNames, v_game.get("siege").get("role"))), ("自動巡守" if _ok((_same(v_game.get("siege").get("role"), 1))) else ("，沿牆架塔後出牌指揮" if _ok((_same(v_game.get("siege").get("role"), 3))) else "，按住蓄力，放手朝正北拋雷"))) if _ok((v_game.get("siege").get("role") if _test((_same(from_source, "opening"))) else _last)) else _plus("已獲得 · ", from_option.get("name"))))
		if _ok(_length(v_evolved)):
			v_showNotice(_plus("進化 · ", _join(_map(v_evolved, part_displayReward_211520), "、")), 2.5)
		v_setMode("playing")

func part_displayReward_209623(p__, p_slot, from_pending, from_source, from_options, from_picks, from_canFinish):
	var v_rarity = (_read(from_pending.get("picks"), p_slot).get("rarity") if _ok(from_pending) else v_rollRarity(from_source))
	var v_eligible = part_displayReward_209734.bind(v_rarity)
	var v_partner = (_findIndex(from_options, part_displayReward_209896.bind(from_canFinish, v_eligible)) if _ok(((_value(v_runRandom()) < _value(0.5)) if _test(((_same(p_slot, 1)) if _test((not _ok(from_pending))) else _last)) else _last)) else (-1))
	var v_index = ((-1) if _ok(from_pending) else v_nextChoice(from_options, v_eligible, v_partner, from_picks))
	var v_option = (_read(v_rewards, _read(from_pending.get("picks"), p_slot).get("id")) if _ok(from_pending) else _read(_splice(from_options, v_index, 1), 0))
	_push(from_picks, [{"id": _indexOf(v_rewards, v_option), "rarity": v_rarity}])
	var u_210172 = _read(v_rarities, v_rarity)
	var v_label = _read(u_210172,0)
	var v_color = _read(u_210172,1)
	var v_potency = _plus(v_rarity, 1)
	var v_button = _choice()
	v_button["type"] = "button"
	_write(v_button, "tint", v_color)
	var v_effect = _invoke(v_option.get("describe"), [v_potency])
	v_button.textContent = "%s\n%s · %s\n%s"%[v_option.name,v_label,Bazaar.FAMILIES[v_option.category],v_effect]
	var v_iconIndex = (_last if _defined(v_option.get("icon")) else 19)
	_prepend(v_button, [_invoke(v_augmentIcon, [v_iconIndex, v_option.get("skillRole")])])
	var v_hint = _plus((_last if _test(v_recipeHint(v_option.get("name"))) else ""), v_resonanceHint(v_option.get("name"), true))
	if _ok(v_hint):
		var v_note = _choice()
		v_note["className"] = "recipe-hint"
		v_note["textContent"] = v_hint
		_append(v_button, [v_note])
	v_button["onclick"] = part_displayReward_210878.bind(from_source, v_option, v_label, v_color, v_potency, v_button, v_effect, v_iconIndex)
	return v_button

func part_displayReward_211768(p_p):
	return _read(v_rewards, p_p.get("id")).get("name")

func v_displayReward(p_pending: Variant = null):
	if p_pending == null: p_pending = null
	v_setMode("reward")
	_invoke(v_soundscape.get("play"), ["level"])
	var v_source = (_last if _defined(_read(p_pending, "source")) else _shift(v_game.get("rewards")))
	v_showPanel(("開局三選一" if _ok((_same(v_source, "opening"))) else "三選一增幅"), _plus(_read(v_rewardSources, v_source), " · 選擇一項增幅"), _plus(_plus("手牌上限 ", v_game.get("handLimit")), " 張"))
	var v_options = _filter(v_rewards, part_displayReward_209268)
	if p_pending and p_pending.picks.any(func(pick):return not part_displayReward_209268(v_rewards[pick.id])):p_pending=null
	if (not _ok(p_pending)):
		v_shuffle(v_options)
	var v_picks = []
	var v_canFinish = part_displayReward_209371
	var v_buttons = _enumerate({"length": 3}, part_displayReward_209623.bind(p_pending, v_source, v_options, v_picks, v_canFinish))
	var v_actions = v_byId("actions")
	v_actions["className"] = "choices"
	if (not _ok(p_pending)):
		_write(v_game.get("devices"), "recent", (_items(_slice((_last if _test(v_game.get("devices").get("recent")) else []), (-3))) + _items(_map(v_picks, part_displayReward_211768))))
	v_game["offer"] = {"source": v_source, "picks": v_picks}
	_invoke(v_checkpoint.get("write"), [])
	_replaceChildren(v_actions, _items(v_buttons))
	_skip()

func v_addSparks(p_x: Variant = null, p_y: Variant = null, p_color: Variant = null, p_count: Variant = null, p_shape: Variant = null, p_mapOnly: Variant = null):
	if p_shape == null: p_shape = "ember"
	if p_mapOnly == null: p_mapOnly = false
	var v_index = 0
	while (_value(v_index) < _value(p_count)):
		var v_angle = _range_random(0, v_TAU)
		var v_speed = _range_random(18, 133)
		var v_life = _range_random(0.21, 0.52)
		_push(v_game.get("particles"), [{"mapOnly": p_mapOnly, "x": p_x, "y": p_y, "color": p_color, "shape": p_shape, "size": _range_random(1.5, 4), "life": v_life, "maxLife": v_life, "vx": (cos(v_angle) * v_speed), "vy": ((sin(v_angle) * v_speed) - 19)}])
		v_index += 1

func v_gearName(p_item: Variant = null):
	return _plus(p_item.get("name"), (_plus(" +", p_item.get("level")) if _ok(p_item.get("level")) else ""))

func v_resale(p_item: Variant = null):
	return (_plus(floori((_value(_read(v_shopPrices, p_item.get("rarity"))) / float(3))), (3 * _value((_last if _test(p_item.get("level")) else 0)))) if _ok(p_item) else 0)

func v_upgradeItem(p_item: Variant = null):
	var v_base = (_last if _test(p_item.get("base")) else p_item)
	var v_level = _plus((_last if _test(p_item.get("level")) else 0), 1)
	var v_upgraded = _combine([v_base, {"base": v_base, "level": v_level}])
	var v_bonus = null
	if (_same(p_item.get("slot"), "weapon")):
		v_upgraded["damage"] = _plus((_last if _defined(v_base.get("damage")) else (10 if _ok((_same(v_base.get("element"), null))) else 6)), (v_level * 2))
		v_bonus = _plus("主彈傷害 +", (v_level * 2))
	else:
		if (_same(p_item.get("slot"), "armor")):
			v_upgraded["guard"] = _plus((_last if _test(v_base.get("guard")) else 0), v_level)
			v_bonus = _plus("受傷減免 +", v_level)
		else:
			v_upgraded["regen"] = _plus((_last if _test(v_base.get("regen")) else 0), (v_level * 0.05))
			v_bonus = _plus(_plus("回魔速度 +", (v_level * 5)), "%")
	v_upgraded["effect"] = _plus(_plus(v_base.get("effect"), " · 強化 "), v_bonus)
	return v_upgraded

func part_openShop_213649(p_item, from_slot):
	return ((_value(_read(v_shopPrices, p_item.get("rarity"))) <= _value(_plus(24, (_value(v_game.get("wave")) * 12)))) if _test((_same(p_item.get("slot"), from_slot))) else _last)

func v_openShop():
	if (not _ok(_includes(["playing", "paused"], v_mode))):
		return null
	v_shopReturn = v_mode
	counter=0
	Bazaar.stock(self)
	Atelier.stock(self)
	Bazaar.refine(self)
	v_pendingTrade = ""
	v_shopSlot = "weapon"
	if Atelier.period(_read(v_game.get("shopStock"),"wave") if v_game.get("shopStock") else -3)!=Atelier.period(v_game.wave):
		var v_stock = {"wave": v_game.get("wave")}
		for u_213579 in _items(v_shopSlots):
			var v_slot = u_213579
			var v_pool = _filter(v_gearCatalog, part_openShop_213649.bind(v_slot))
			_write(v_stock, v_slot, _read(v_pool, floori((v_runRandom() * _length(v_pool)))))
		v_game["shopStock"] = v_stock
	v_setMode("shop")
	v_renderShop()

func v_shopBack():
	if v_game.get("newCards") or v_game.get("draft") or v_game.market.get("attune"):
		v_game.market.notice="請先選擇導流元素" if v_game.market.get("attune") else "請選擇獎勵，或按「略過此包」"
		return
	if _ok(v_pendingTrade):
		v_pendingTrade = ""
		return v_renderShop()
	if (_same(v_shopReturn, "paused")):
		v_setMode("playing")
		v_setMode("paused")
	else:
		v_setMode("playing")

func v_gearPlate(p_caption: Variant = null, p_item: Variant = null, p_empty: Variant = null):
	var v_panel = _choice()
	var v_heading = _choice()
	v_heading["textContent"] = p_caption
	_append(v_panel, [v_heading])
	if (not _ok(p_item)):
		var v_text = _choice()
		v_text["textContent"] = p_empty
		_append(v_panel, [v_text])
		return v_panel
	var v_icon = _choice()
	v_setGearArt(v_icon, p_item)
	var v_name = _choice()
	v_name["textContent"] = v_gearName(p_item)
	var v_rarity = _choice()
	v_rarity["textContent"] = p_item.get("rarity")
	_write(v_rarity.get("style"), "color", _read(v_gearColors, p_item.get("rarity")))
	var v_effect = _choice()
	v_effect["textContent"] = p_item.get("effect")
	_append(v_panel, [v_icon, v_name, v_rarity, v_effect])
	return v_panel

func part_renderShop_215831(from_run, from_b):
	if (((_same(v_mode, "shop")) and _ok(from_b.get("isConnected"))) and (not _ok(from_b.get("disabled")))):
		_invoke(from_run, [])

func part_renderShop_215615(p_icon, p_label, p_run, p_disabled, from_actions):
	if p_disabled == null: p_disabled = false
	var v_b = _choice()
	_write(v_b.get("dataset"), "ui", p_icon)
	v_b["type"] = "button"
	v_b["textContent"] = p_label
	v_b["disabled"] = p_disabled
	v_b["onclick"] = part_renderShop_215831.bind(p_run, v_b)
	_append(from_actions, [v_b])
	return v_b

func part_renderShop_216447(from_stock, from_held, from_offer, from_forging, from_coins, from_shards, from_net, from_order):
	if (((_same(from_order, "buy")) and _ok(from_offer)) and (_value(v_game.get("gold")) >= _value(from_net))):
		_change(v_game, "gold", "-=", from_net)
		_write(v_game.get("siege"), v_shopSlot, from_offer)
		_write(from_stock, v_shopSlot, null)
	else:
		if ((_same(from_order, "sell")) and _ok(from_held)):
			_change(v_game, "gold", "+=", v_resale(from_held))
			_write(v_game.get("siege"), v_shopSlot, null)
		else:
			if ((((_same(from_order, "forge")) and _ok(from_forging)) and (_value(v_game.get("gold")) >= _value(from_coins))) and (_value(v_game.get("shards")) >= _value(from_shards))):
				_change(v_game, "gold", "-=", from_coins)
				_change(v_game, "shards", "-=", from_shards)
				_write(v_game.get("siege"), v_shopSlot, from_forging)
	v_pendingTrade = ""
	_invoke(v_checkpoint.get("write"), [])
	_invoke(v_soundscape.get("play"), ["select"])
	v_refreshHud()
	v_renderShop()

func part_renderShop_217103(from_slot):
	v_shopSlot = from_slot
	v_renderShop()

func part_renderShop_217253(p_order):
	v_pendingTrade = p_order
	v_renderShop()

func part_renderShop_217366(from_review):
	return _invoke(from_review, ["buy"])

func part_renderShop_217465(from_review):
	return _invoke(from_review, ["sell"])

func part_renderShop_217570(from_review):
	return _invoke(from_review, ["forge"])

func v_renderShop():
	var v_stock = v_game.get("shopStock")
	var v_held = _read(v_game.get("siege"), v_shopSlot)
	var v_offer = _read(v_stock, v_shopSlot)
	var v_level = (_last if _test(_read(v_held, "level")) else 0)
	var v_forging = (v_upgradeItem(v_held) if _ok(((_value(v_level) < _value(9)) if _test(v_held) else _last)) else null)
	var v_coins = _plus(8, (4 * v_level))
	var v_shards = _plus(1, floori((v_level / float(3))))
	var v_net = ((_value(_read(v_shopPrices, v_offer.get("rarity"))) - v_resale(v_held)) if _ok(v_offer) else 0)
	# One quote for both the counter and its confirmation. Never persisted in the run.
	trade_quote={"held":v_held,"offer":v_offer,"upgrade":v_forging,"sell":v_resale(v_held),
		"coins":v_coins,"iron":v_shards,"net":v_net}
	v_showPanel("城門商店", _plus(_plus(_plus("金幣 ", v_game.get("gold")), "　符鐵 "), v_game.get("shards")), ("方向鍵選擇 · 右側動作鍵確認 · 下方動作鍵返回" if _ok(v_padActive) else "每三波換貨 · 吸收裝備或精英戰利品可得符鐵"))
	var v_shelf = v_byId("shop-shelf")
	_replaceChildren(v_shelf, [v_gearPlate("已裝備", v_held, "裝備欄空置"), (v_gearPlate("強化後", v_forging, "已達上限") if _ok((_same(v_pendingTrade, "forge"))) else v_gearPlate("本期貨品", v_offer, "本期售罄"))])
	var v_actions = v_byId("actions")
	v_actions["className"] = "shop-actions"
	_replaceChildren(v_actions, [])
	var v_button = part_renderShop_215615.bind(v_actions)
	if _ok(v_pendingTrade):
		var v_order = v_pendingTrade
		var v_summary = (_plus(_plus(_plus(_plus(_plus("售價 ", _read(v_shopPrices, v_offer.get("rarity"))), "・舊裝折抵 "), v_resale(v_held)), (_plus("・支付 ", v_net) if _ok((_value(v_net) >= _value(0))) else _plus("・收取 ", (-v_net)))), " 金幣") if _ok((_same(v_order, "buy"))) else (_plus(_plus(_plus(_plus("出售「", v_gearName(v_held)), "」收取 "), v_resale(v_held)), " 金幣") if _ok((_same(v_order, "sell"))) else _plus(_plus(_plus(_plus(_plus(_plus("強化至 +", v_forging.get("level")), "・支付 "), v_coins), " 金幣及 "), v_shards), " 符鐵")))
		v_stat("footnote", v_summary)
		_skip()
		_invoke(v_button, ["confirm", _plus("確認", _read({"buy": "購買", "sell": "出售", "forge": "強化"}, v_order)), part_renderShop_216447.bind(v_stock, v_held, v_offer, v_forging, v_coins, v_shards, v_net, v_order)])
		return null
	for u_217027 in _items(v_shopSlots):
		var v_slot = u_217027
		var v_b = _invoke(v_button, [v_slot, _read(v_slotLabels, v_slot), part_renderShop_217103.bind(v_slot)])
		_skip()
		if (_same(v_slot, v_shopSlot)):
			_skip()
	var v_review = part_renderShop_217253
	_invoke(v_button, ["buy", (_plus("買入 · ", _read(v_shopPrices, v_offer.get("rarity"))) if _ok(v_offer) else "售罄"), part_renderShop_217366.bind(v_review), (_last if _test((not _ok(v_offer))) else (_value(v_game.get("gold")) < _value(v_net)))])
	_invoke(v_button, ["sell", (_plus("賣出 · ", v_resale(v_held)) if _ok(v_held) else "賣出"), part_renderShop_217465.bind(v_review), (not _ok(v_held))])
	_invoke(v_button, ["forge", ("強化已滿" if _ok((_same(v_level, 9))) else _plus(_plus(_plus(_plus("強化 · ", v_coins), " 金／"), v_shards), " 鐵")), part_renderShop_217570.bind(v_review), (_last if _test((_last if _test((not _ok(v_forging))) else (_value(v_game.get("gold")) < _value(v_coins)))) else (_value(v_game.get("shards")) < _value(v_shards)))])
	_invoke(v_button, ["back", "離開商店", v_shopBack])

func part_stress_220376(p_e, p_i):
	return _merge(p_e, {"hp": 3000, "maxHp": 3000, "x": _plus(235, (_mod(p_i, 8) * 115)), "y": _plus(70, (floori((p_i / float(8))) * 80)), "shot": 999, "speed": 3})

func part_stress_220991(p_e):
	return v_attack(p_e, (PI / float(2)), [(-0.2), 0, 0.2])

func v_stress(p_stage: Variant = null):
	if (_value(p_stage) < _value(0)):
		return null
	if (_value(v_previousStage) < _value(0)):
		v_game["wave"] = 26
		v_game["nextSpawn"] = 999
		v_game["enemies"] = []
		var v_j = 0
		while (_value(v_j) < _value(11)):
			v_spawnEnemy()
			v_j += 1
		v_game["enemies"] = _slice(v_game.get("enemies"), 0, 32)
		_forEach(v_game.get("enemies"), part_stress_220376)
	if (not _same(v_previousStage, p_stage)):
		if (_same(p_stage, 2)):
			_write(v_game.get("siege"), "fields", [{"kind": "frost", "start": v_game.get("time"), "end": _plus(v_game.get("time"), 8), "next": 999, "turn": 0.38}])
		v_previousStage = p_stage
		v_lastSpell = (-1)
	if (_value(v_game.get("time")) <= _value(_plus(v_lastSpell, 0.65))):
		return null
	v_lastSpell = v_game.get("time")
	var v_j_loc1 = 0
	while (_value(v_j_loc1) < _value((5 if _ok(p_stage) else 1))):
		var v_point = {"x": _plus(480, (v_j_loc1 * 58)), "y": 300}
		var v_type = _read(["straight", "triple", "house", "four", "royal"], v_j_loc1)
		_write(v_queueBattleSpell(v_game.get("player"), v_point, v_type, 0, _read([10, 9, 11, 4, 15], v_j_loc1)), "geometry", v_aiming(_read(v_spells, v_type), v_point))
		v_j_loc1 += 1
	if _ok(p_stage):
		_forEach(_slice(v_game.get("enemies"), 0, 8), part_stress_220991)

func part_campaign_221070(p_v):
	return clamp(p_v, 0, 1)

func v_resumeSlot():
	if (not _ok(v_slot)):
		return null
	v_game = v_unpack(v_slot.get("nodes"))
	# Add each missing physical mask to the spent pile once. Never disturb
	# the current hand or silently reroll a reward from an older checkpoint.
	var all_ids={}
	for card in v_game.hand+v_game.deck+v_game.discard:all_ids[int(card.id)]=true
	for id in [52,53]:
		if not all_ids.has(id):v_game.discard.append(Masks.physical(id))
	for f in v_game.siege.fields:
		if not f.has("royal"): f.legacy = true
	deal.warm(v_game)
	v_resizeBattlefield()
	marked=-1
	v_selected = Ledger.new(false, v_slot.get("selected"))
	v_renderHand()
	v_measureIngress()
	v_setMode("playing")
	if v_game.get("newCards") or v_game.get("draft") or v_game.get("market",{}).get("attune"):
		return v_openShop()
	if _ok(v_game.get("choosingElement")):
		v_setMode("reward")
		v_chooseConduit()
	else:
		if _ok(v_game.get("offer")):
			v_displayReward(v_game.get("offer"))
		else:
			if _ok(v_game.get("offerGear")):
				v_equipLoot()

func v_finish(p_won: Variant = null):
	if _ok(_includes(["win", "lose"], v_mode)):
		return null
	v_setMode(("win" if _ok(p_won) else "lose"))
	v_slot = null
	var v_id = v_game.get("runId")
	var v_role = v_game.get("siege").get("role")
	var v_cleared = (v_campaignLimit() if _ok(p_won) else v_game.get("wave"))
	v_game["income"] = floori((_value((_value(v_game.get("gold")) * v_carryPercent)) / float(100)))
	v_game.payout=0
	if (not _ok(_includes(v_paid, v_id))):
		v_game.payout=v_game.income
		_change(v_academyProfile, "gold", "+=", v_game.get("income"))
		_write(v_academyProfile.get("best"), v_role, max(_read(v_academyProfile.get("best"), v_role), v_cleared))
		_push(v_paid, [v_id])
	_invoke(v_soundscape.get("play"), [("win" if _ok(p_won) else "lose")])
	_invoke(v_soundscape.get("hero"), [("win" if _ok(p_won) else "lose")])

func part_purchase_223049(p_t, from_id):
	return (_same(p_t.get("id"), from_id))

func v_purchase(p_id: Variant = null):
	var v_v = v_academyProfile
	var v_i = _find(v_academyItems, part_purchase_223049.bind(p_id))
	if (not _ok(v_i)):
		return null
	var v_key = (p_id if _ok((_same(v_i.get("role"), null))) else _read(v_rolePurchases, v_i.get("role")))
	if ((not _same(v_i.get("role"), null)) and _ok(v_roleAvailable(v_i.get("role")))):
		return null
	if _ok(_includes(v_v.get("owned"), v_key)):
		if _ok(v_i.get("cd")):
			v_v["equipped"] = p_id
			v_warning = _plus("已裝備 · ", v_i.get("name"))
			v_pendingSave = true
		return null
	if (_ok(v_i.get("requires")) and (not _ok(_includes(v_v.get("owned"), v_i.get("requires"))))):
		v_warning = "請先學習前置天賦"
		return null
	if (_value(v_v.get("gold")) < _value(v_i.get("cost"))):
		v_warning = "金庫金幣不足"
		return null
	_change(v_v, "gold", "-=", v_i.get("cost"))
	_push(v_v.get("owned"), [v_key])
	if (_ok(v_i.get("cd")) and (not _ok(v_v.get("equipped")))):
		v_v["equipped"] = p_id
	v_warning = _plus("已解鎖 · ", v_i.get("name"))
	v_pendingSave = true
	v_audio("level")

func v_input(p_cmd: Variant = null, p_r: Variant = null):
	var u_223579 = p_cmd
	var v_a = _read(u_223579,0)
	var v_b = _read(u_223579,1)
	var v_p = {"x": p_r.get("x"), "y": p_r.get("y")}
	v_warning = ""
	if v_a=="credit" and v_trialActive and v_game!=null and v_mode=="paused" and _integer(v_b):
		v_game.gold=clampi(v_b,0,99999999)
		v_pendingSave=true
		return
	if ((_same(v_a, "purchase")) and (not _ok(v_game))):
		return v_purchase(v_b)
	if (((((_same(v_a, "credit")) and _ok(v_trialActive)) and (not _ok(v_game))) and _ok(_integer(v_b))) and (_value(v_b) >= _value(0))):
		v_academyProfile["gold"] = v_b
		v_pendingSave = true
		return null
	if ((_same(v_a, "resume")) and (not _ok(v_game))):
		return v_resumeSlot()
	if ((_same(v_a, "start")) and _ok(v_roleAvailable(v_b))):
		v_prevRate = 1
		v_slot = null
		v_wallAim = null
		v_aimingPC = false
		_clear(v_selected)
		release_run()
		v_startGame(v_b)
		_invoke(v_soundscape.get("hero"), ["intro"])
		return null
	if (_same(v_a, "back")):
		if (_same(v_mode, "paused")):
			v_persist()
		if (((_same(v_mode, "lose")) or (_same(v_mode, "win"))) or (_same(v_b, "forfeit"))):
			v_slot = null
		release_run()
		_clear(v_selected)
		v_setMode("title")
		return null
	if (not _ok(v_game)):
		return null
	if (_same(v_a, "save")):
		v_pendingSave = true
		return null
	if v_a=="atelier":return Atelier.act(self,v_b)
	if v_a=="market" and v_mode=="shop":
		Bazaar.act(self,v_b)
		Atelier.finish_gift(self)
		return
	if v_a=="swap" and v_mode=="paused":
		if v_b is Array and v_b.size()==2 and v_b[0] in range(v_game.augments.size()) and v_b[1] in range(v_game.augments.size()):
			marked=v_b[0]
			Bazaar.order(self,v_b[1])
		return
	if v_a=="order" and v_mode=="paused":return Bazaar.order(self,v_b)
	if v_mode=="shop" and v_a=="choice" and (counter!=1 or v_game.get("newCards") or v_game.get("draft") or v_game.market.get("attune")):return
	if ((_same(v_a, "choice")) and _ok(_includes(["reward", "equipment", "shop"], v_mode))):
		var v_c = _read(v_byId("actions").get("children"), v_b)
		if (_ok(v_c) and (not _ok(v_c.get("disabled")))):
			_invoke(v_c.get("onclick"), [])
		return null
	if (_same(v_a, "pause")):
		if (_same(v_mode, "shop")):
			return v_shopBack()
		if (_same(v_mode, "playing")):
			v_setMode("paused")
		else:
			if (_same(v_mode, "paused")):
				v_setMode("playing")
		return null
	if v_mode=="paused" and v_a=="shop":
		v_openShop()
		return null
	if (not _same(v_mode, "playing")):
		return null
	if _ok(v_game.get("transition")):
		if (_same(v_a, "skip")):
			_write(v_game.get("transition"), "skip", true)
		return null
	var v_s = v_game.get("siege")
	if ((_same(v_a, "skip")) and _ok(v_trialActive)):
		v_skipWave()
	if (_same(v_a, "speed")):
		v_game["speedFactor"] = (2 if _ok((_same(v_battleSpeed(), 1))) else 1)
	if (_same(v_a, "shop")):
		v_openShop()
	if v_a=="end_preview":
		v_wallAim=null
		v_s.placing=false
		v_aimingPC=false
		return
	if v_a=="wall_release":
		if v_wallAim and v_legalRampart(v_p):v_useExtraSkill(v_p)
		v_wallAim=null
		return
	if v_a in ["select","find","assist","aim","space","fan"] and (v_wallAim or v_s.get("placing")):return
	var central=p_r.get("central",false)
	if v_a=="fan" and central:
		v_game.spread=true
		return
	if v_a=="space":
		if v_aimingPC:
			v_a="cast"
		elif central and not v_game.get("spread"):
			v_game.spread=true
			v_audio("draw")
			return
		elif central and not v_handType(v_chosenCards.call()):
			v_game.spread=false
			v_audio("cancel")
			return
		else:v_a="aim"
	if central and v_a in ["select","find"]:v_game.spread=true
	if v_a=="cancel":
		v_game.spread=false
		v_wallAim = null
		v_s["placing"] = false
		v_aimingPC = false
		_clear(v_selected)
		v_refreshSelection()
		v_audio("cancel")
	if ((_same(v_a, "select")) and _ok(_read(v_game.get("hand"), v_b))):
		v_aimingPC = false
		v_refreshSelection()
		v_changeSelection(_read(v_game.get("hand"), v_b).get("id"))
	if (_same(v_a, "find")):
		v_aimingPC = false
		v_findHand()
	if ((_same(v_a, "assist")) and _ok(p_r.get("assist"))):
		v_castAssistedHand()
	if (_same(v_a, "aim")):
		var spell=_read(v_spells,v_handType(v_chosenCards.call()))
		v_aimingPC=_ok(spell)
		if v_aimingPC and v_game.player.mana<spell.cost:
			v_aimingPC=false
			v_reject("MP 不足")
			return
		if (not _ok(v_aimingPC)):
			v_reject("請先組成合法牌型")
	if (_same(v_a, "cast")):
		if _ok(v_wallAim):
			if _ok(v_legalRampart(v_p)):
				v_useExtraSkill(v_p)
				v_wallAim = null
			else:
				v_reject("在近城半場選址")
		else:
			if (_ok(v_aimingPC) and _ok(v_insideCastArea(v_p))):
				v_castAt(v_p)
	if v_a=="skill":
		if v_wallAim:return
		v_aimingPC=false
		v_beginClone()
	if (_same(v_a, "release")):
		v_releaseMine()
	if v_a=="extra":
		if v_s.get("placing") or v_wallAim or v_game.get("extraReady",0)>v_game.time:return
		v_aimingPC=false
		if _read(v_game.get("extraSkill"),"id")=="rampart":
			if not v_castStillCooling():v_wallAim={"input":v_b}
		else:
			v_useExtraSkill(v_p)
	if (_same(v_a, "field")):
		v_deployField()

func v_actor(p_p: Variant = null, p_t: Variant = null):
	return [p_p.get("x"), p_p.get("y"), p_p.get("facing"), (_last if _defined(p_p.get("walkFacing")) else p_p.get("facing")), (_last if _test(p_p.get("moving")) else false), (_last if _test(p_p.get("walkPhase")) else 0), (p_t - _value((_last if _defined(p_p.get("castAt")) else (-10)))), (_last if _test(p_p.get("poseKind")) else ""), p_p.get("hp"), p_p.get("maxHp"), (_last if _test((_value(p_p.get("end")) - p_t)) else 0), (_last if _test((_value(p_p.get("end")) - _value(p_p.get("bornAt")))) else 0), (_last if _test(p_p.get("castMask")) else 1), p_p.get("idlePhase",0)+p_p.get("bornAt",0), p_t-p_p.get("puppetPoseAt",-10)]

func v_geom(p_g: Variant = null):
	return ([p_g.get("origin").get("x"), p_g.get("origin").get("y"), p_g.get("angle"), p_g.get("reach"), _read(p_g, "size"), p_g.get("point",p_g.origin).x, p_g.get("point",p_g.origin).y, (not _same(p_g.get("legal"), false))] if _ok(p_g) else [])

func part_snapshot_226178(p_a):
	return ((_value((_value(v_game.get("time")) - _value(_read(p_a, 4)))) < _value(0.62)) if _test((_value(_read(p_a, 4)) <= _value(v_game.get("time")))) else _last)

func part_snapshot_226696(p_u):
	return [p_u.get("x"), p_u.get("y")]

func part_snapshot_227009(p_b, p_i, from_g):
	var meta=p_b.children[0] if p_b.children and p_b.children[0] is Dictionary else {}
	return [_text(p_b),p_b.get("disabled",false),p_b.get("tint","#e6bf73"),meta.get("icon",0),meta.get("treasury",-1),meta.get("relic",-1)]

func part_snapshot_227155(p_k, from_s):
	var item=from_s.get(p_k)
	if not item:return []
	var meta={}
	v_setGearArt(meta,item)
	return [v_gearName(item),item.get("effect"),meta.icon,item.get("rarity"),meta.treasury,meta.relic]

func part_snapshot_227289(p_c):
	var meta=p_c.children[1] if p_c.children.size()>=5 else {}
	return [_text(p_c),meta.get("icon",-1),meta.get("treasury",-1),meta.get("relic",-1)]

func part_snapshot_227380(p_e, from_t, from_tele):
	if _ok(p_e.get("telegraph")):
		var v_a = p_e.get("telegraph")
		_push(from_tele, [[v_a.get("x",p_e.x), v_a.get("y",p_e.y), (v_a.get("at",from_t) - from_t), p_e.get("skin"), (_last if _test(v_a.get("columns")) else []), p_e.get("x"), p_e.get("y")]])
	return [p_e.get("x"), p_e.get("y"), p_e.get("skin"), (_value(p_e.get("radius")) * v_enemyZoom.call(p_e)), (_value(p_e.get("hp")) / float(_value(p_e.get("maxHp")))), (_last if _defined(p_e.get("stride")) else p_e.get("phase")), (_value(p_e.get("flash")) > _value(0)), (_last if _test((_last if _test(p_e.get("boss")) else p_e.get("captain"))) else false), (_last if _test(p_e.get("part")) else ""), p_e.get("element"), v_stunned(p_e), (from_t - _value((_last if _defined(p_e.get("attackedAt")) else (-5)))), (_last if _defined(p_e.get("aimAngle")) else null), ((_value(p_e.get("fuse")) - from_t) if _ok(p_e.get("fuse")) else 0), (_last if _test(p_e.get("shield")) else 0), p_e.get("phase"), (_last if _test(p_e.get("direction")) else 0), p_e.get("fallState"), windup(p_e,from_t), volley_offsets(p_e) if p_e.get("aimAngle")!=null else [], p_e.get("releaseBearing",PI/2.),p_e]

func windup(e,clock):
	if e.get("signal"):
		return clampf(1.-(e.signal.end-clock)/e.signal.delay,0.,1.)
	if e.get("breachStart")!=null:
		return clampf((clock-e.breachStart)/v_breachWindup,0.,1.)
	if e.get("siegingGate") and e.get("siegeTime")!=null:
		return clampf(1.-(e.siegeTime-clock)/.47,0.,1.)
	if e.get("aimAngle")!=null:
		return clampf(1.-e.shot/(.72 if e.get("boss") else .55),0.,1.)
	var mark=e.get("telegraph")
	if mark and mark.has("at") and mark.has("start"):
		return clampf((clock-mark.start)/maxf(.001,mark.at-mark.start),0.,1.)
	if e.get("prayer"):return clampf(1.-(e.prayer.end-clock)/1.6,0.,1.)
	if e.get("fuse"):return clampf(1.-(e.fuse-clock)/1.8,0.,1.)
	return 0.

func part_snapshot_227771(p_f, from_t):
	return [p_f.get("type"), (_last if _test(p_f.get("mask")) else (_bits(1) << _bits(p_f.get("element")))), (from_t - _value(p_f.get("start"))), p_f.get("ox"), p_f.get("oy"), (_last if _defined(_read(p_f.get("target"), "x")) else p_f.get("x")), (_last if _defined(_read(p_f.get("target"), "y")) else p_f.get("y")), v_geom(p_f.get("geometry")), p_f.get("turn"), (_last if _test(p_f.get("blastRadius")) else 0), (not _ok((not _ok(p_f.get("echo"))))), (_last if _test(_read(p_f.get("geometry"), "sweepTimes")) else [0.14, 0.28, 0.42, 0.56])]

func part_snapshot_227983(p_u, from_t, from_role):
	var v_x = p_u.get("x")
	var v_y = p_u.get("y")
	if _ok(p_u.get("flight")):
		var v_f = p_u.get("flight")
		var v_k = clamp((_value((from_t - _value(v_f.get("release")))) / float(_value(v_f.get("duration")))), 0, 1)
		v_x = _plus(v_f.get("x"), (_value((v_x - _value(v_f.get("x")))) * v_k))
		v_y = (_value(_plus(v_f.get("y"), (_value((v_y - _value(v_f.get("y")))) * v_k))) - _value((sin((v_k * PI)) * _value(v_f.get("height")))))
	return [v_x, v_y, (_last if _test((_last if _test(p_u.get("aspect")) else p_u.get("enchantment"))) else (_bits(1) << _bits(p_u.get("element")))), (_last if _test((_value(p_u.get("hp")) / float(_value((_last if _test(p_u.get("maxHp")) else 1))))) else 0), (_last if _test(p_u.get("facing")) else 0), (v_blastRadius(p_u) if _ok((_same(from_role, 2))) else 0), (not _ok((not _ok(p_u.get("flight"))))), (_last if _test(p_u.get("bearing")) else 0), (_last if _test(p_u.get("shieldPct")) else 0), (from_t - _value((_last if _defined(p_u.get("firedAt")) else (-10)))), (not _ok((not _ok(p_u.get("moving"))))), (_last if _test(p_u.get("element")) else 0), p_u.get("stride",0), from_role==1 and (v_overdriven.call(p_u) or v_protecting.call()), p_u.get("commandUntil",0)-from_t,p_u]

func part_snapshot_228383(p_b, from_t):
	return [p_b.get("a").get("x"), p_b.get("a").get("y"), p_b.get("b").get("x"), p_b.get("b").get("y"), p_b.get("mask"), (from_t - _value(p_b.get("at")))]

func part_snapshot_229115(p_a):
	return [p_a.get("name"), p_a.get("effect"), p_a.get("iconIndex"), p_a.get("color")]

func part_snapshot_229606(p_c,p_i):
	var hint=v_card_guide.type if v_card_guide and int(v_card_guide.mask)&(1<<p_i) else ""
	return [p_c.get("face",p_c.id), _has(v_selected,p_c.id), _has(v_allowedCards,p_c.id),hint,v_sealFor(p_c)]

func part_snapshot_230004(p_c, from_t):
	return v_actor(p_c, from_t)

func part_snapshot_230039(p_c):
	return [p_c.get("x"), p_c.get("y"), p_c.get("kind"), (_value(p_c.get("hp")) / float(_value(p_c.get("maxHp")))), (_last if _test(p_c.get("bearing")) else 0), v_game.time-p_c.get("firedAt",-10)]

func part_snapshot_230170(p_c):
	return [p_c.get("x"), p_c.get("y"), p_c.get("mask")]

func part_snapshot_230216(p_f, from_t):
	return [p_f.get("kind"), (from_t - _value(p_f.get("start"))), (_value(p_f.get("end")) - from_t), p_f.get("turn"),p_f.get("royal",false)]

func part_snapshot_230277(p_d):
	return [p_d.get("x"), p_d.get("y"), (_last if _test(p_d.get("gold")) else 0), (not _ok((not _ok(p_d.get("gear")))))]

func part_snapshot_230337(p_b):
	return [p_b.get("x"), p_b.get("y"), p_b.get("r"), p_b.get("element"), atan2(p_b.get("vy"), p_b.get("vx")), p_b.get("birth",-1.), p_b.get("skin",-1)]

func part_snapshot_230414(p_b, from_t):
	return [p_b.get("x"), p_b.get("y"), p_b.get("r"), (_value(_plus(_plus(p_b.get("start"), p_b.get("delay")), 1.08)) - from_t), p_b.get("origin").get("x"), p_b.get("origin").get("y"),p_b.get("element",1),p_b.get("gate",false)]

func part_snapshot_230521(p_c, from_t):
	var repeat_age=from_t-p_c.get("pulse",p_c.start)
	return [p_c.get("target").get("x"), p_c.get("target").get("y"), p_c.get("mask"), (from_t - _value(p_c.get("start"))), (not _ok((not _ok(p_c.get("weak"))))), (_last if _test(p_c.get("dir")) else 0), (_last if _test(p_c.get("travel")) else 0), (not _ok((not _ok((_last if _test(p_c.get("weather")) else p_c.get("mapOnly")))))),repeat_age,p_c.get("seed",0.),p_c.get("hostileShot",false)]

func part_snapshot_230647(p_a, from_t):
	return [p_a.x,p_a.y,p_a.mask,from_t-p_a.start,p_a.radius,p_a.node.hero,true if p_a.get("mapOnly") else false,p_a.angle]

func v_snapshot(p_r: Variant = null):
	var v_message = {"mode": v_mode, "profile": v_academyProfile, "trial": v_trialActive, "slot": (not _ok((not _ok(v_slot)))), "info": v_warning, "events": v_sounds}
	if _ok(p_r.get("init")):
		v_message["db"] = v_db
	if (_ok(v_pendingSave) or ((_ok(v_game) and (_same(v_mode, "playing"))) and (_value((v_now - v_lastSave)) > _value(12000)))):
		v_message["save"] = v_persist()
	if (not _ok(v_game)):
		return v_message
	v_floaters = _slice(_filter(v_floaters, part_snapshot_226178), (-18))
	var v_g = v_game
	var v_s = v_g.get("siege")
	var v_t = v_g.get("time")
	var v_p = v_g.get("player")
	var v_role = v_s.get("role")
	var v_chosen = v_chosenCards.call()
	var v_type = v_handType(v_chosen)
	if (not _same(v_selectionMana, v_p.get("mana"))):
		v_refreshSelection()
	var v_mask = v_cardElementMask(v_chosen)
	var v_ability = (_read(v_spells, v_type) if _ok(v_type) else null)
	if Masks.black(v_chosen):
		v_ability=v_spells.royal.duplicate()
		v_ability.name="雙王夜宴" if v_chosen.size()==2 else "黑王反噬"
		v_ability.cost=v_chosen.size()
		v_mask=15 if v_chosen.size()==2 else 10
	var v_field = (v_fieldType(v_type, v_chosen) if _ok(v_type) else null)
	var instant = v_type=="flush" and protected_field(v_field)
	var v_target = {"x": p_r.get("x"), "y": p_r.get("y")}
	var v_aim = (v_geom(v_aiming(v_ability, v_target)) if _ok((v_ability if _test(v_aimingPC) else _last)) else [])
	var v_indicator = ([p_r.get("x"), p_r.get("y"), v_legalRampart(v_target)] if _ok(v_wallAim) else (_map(v_skillSites(v_s, v_mineCursor()), part_snapshot_226696) if _ok(v_s.get("placing")) else []))
	var v_ratio = v_multiplier.call()
	if (not _same(floori(v_ratio), floori(v_prevRate))):
		v_audio(("milestone" if _ok((_value(v_ratio) > _value(v_prevRate))) else "decline"))
	else:
		if (_value(floori((v_ratio * 2))) > _value(floori((v_prevRate * 2)))):
			v_audio("half")
	v_prevRate = v_ratio
	var v_choices = (_map(v_byId("actions").get("children"), part_snapshot_227009.bind(v_g)) if _ok(_includes(["reward", "equipment", "shop"], v_mode)) else [])
	var v_items = _map(v_shopSlots, part_snapshot_227155.bind(v_s))
	if (_same(v_mode, "shop")):
		v_message["shop"] = [_map(v_byId("shop-shelf").get("children"), part_snapshot_227289), v_byId("footnote").get("textContent")]
	v_message["extraDetail"]=v_g.extraSkill.detail if v_g.get("extraSkill") else ""
	v_message["projectiles"]=v_g.get("shotEnds",[])
	v_message["specks"]=v_g.get("particles",[])
	v_message["motes"]=v_s.get("duoFx",[])
	v_message["shatter"]=v_g.get("dispel",[])
	v_message["ghosts"]=v_s.get("fadingClones",[])
	v_message["chargeWait"]=maxf(0,v_s.cloneReady-v_t)
	v_message["joker"]=2 if Masks.black(v_chosen) else 1 if v_chosen.any(func(c):return c.id==52) else 0
	v_message["ratioBonus"]=v_rankBonus(v_chosen,v_type) if v_type else 0
	v_message["hintCards"]=[]
	for card in v_chosen:
		v_message.hintCards.append("黑王" if card.id==53 else "紅王" if card.id==52 and not card.get("wild") else ("紅王 → " if card.id==52 else "")+v_elements[card.element].name+v_rankName.call(card.rank))
	var v_tele = []
	var v_enemies = _map(v_g.get("enemies"), part_snapshot_227380.bind(v_t, v_tele))
	# Sort draw copies only. Never change simulation order or retarget a spell.
	v_enemies.sort_custom(depth_before)
	var v_spellsOut = _map(v_s.get("spellShows"), part_snapshot_227771.bind(v_t))
	var v_units = _map(v_s.get("units"), part_snapshot_227983.bind(v_t, v_role))
	var v_beams = _map((_last if _test(v_g.get("beamTraces")) else []), part_snapshot_228383.bind(v_t))
	for u_228430 in _items(v_s.get("shots")):
		var v_a = u_228430
		_push(v_beams, [[v_a.get("from").get("x"), v_a.get("from").get("y"), v_a.get("to").get("x"), v_a.get("to").get("y"), (_last if _test(v_a.get("mask")) else (_bits(1) << _bits(v_a.get("element")))), (v_t - _value(v_a.get("start")))]])
	for u_228533 in _items((_last if _test(v_g.get("rays")) else [])):
		var v_f = u_228533
		var v_i = 1
		while (_value(v_i) < _value(_length(v_f.get("joints")))):
			var v_a_loc25 = _read(v_f.get("joints"), (v_i - 1))
			var v_b = _read(v_f.get("joints"), v_i)
			_push(v_beams, [[v_a_loc25.get("x"), v_a_loc25.get("y"), v_b.get("x"), v_b.get("y"), v_f.get("mask"), (v_t - _value(v_f.get("start")))]])
			v_i += 1
	var v_projected = (v_g.get("release") if _ok(((_value((v_t - _value(v_g.get("release").get("time")))) < _value(0.5)) if _test(v_g.get("release")) else _last)) else null)
	return _merge(v_message, {"time": v_t, "map": (_last if _test(v_g.get("map")) else 0), "wave": _plus(v_g.get("wave"), 1), "transition": (_last if _test(v_g.get("transition")) else null), "gate": v_g.get("gate"), "gateFlash": (v_t - _value((_last if _defined(v_g.get("gateHitAt")) else (-2)))), "floaters": v_floaters, "role": v_role, "player": v_actor(v_p, v_t), "level": v_g.get("level"), "xp": (_value(v_g.get("xp")) / float(_value(v_g.get("xpNeeded")))), "mana": v_p.get("mana"), "maxMana": v_p.get("maxMana"), "gold": v_g.get("gold"), "shards": v_g.get("shards"), "hit": v_g.get("hit"), "ratio": v_ratio, "title": _read(v_panel, 0), "subtitle": _read(v_panel, 1), "choices": v_choices, "gear": v_items, "augments": _map(v_g.get("augments"), part_snapshot_229115), "fatigue": v_g.get("fatigue"), "extra": (_last if _test(_read(v_g.get("extraSkill"), "name")) else ""), "extraWait": max(0, (_value(v_g.get("extraReady")) - v_t)), "extraId": (_last if _test(_read(v_g.get("extraSkill"), "id")) else ""), "projector": (not _ok((not _ok(v_g.get("projector"))))), "zoneWait": (_value(v_g.get("zoneReady")) - v_t), "tier": _plus(v_s.get("tier"), 1), "wait": max(0, (_value(v_s.get("cloneReady")) - v_t)), "charge": v_s.get("deployCharges"), "cap": v_chargeCapacity.call(v_s), "roleTitle": _read(v_kitNames, v_role), "cool": v_castWait(true), "defeated": v_g.get("defeated"), "played": v_g.get("handsPlayed"), "income": (_last if _test(v_g.get("income")) else 0), "speed": v_battleSpeed(), "notice": (v_g.get("message") if _ok((_value(v_g.get("messageUntil")) > _value(v_t))) else ""), "hand": _map(v_g.get("hand"), part_snapshot_229606), "mask": v_mask, "type": (_last if _test(v_type) else ""), "aim": v_aim, "placing": v_indicator, "wall": (not _ok((not _ok(v_wallAim)))), "castName": (field_name(v_field,v_type=="royal") if _ok(v_field) else (_last if _test(_read(v_ability, "name")) else "")), "hint": (_plus(_plus(v_ability.get("cost"), " MP · "), (("清彈＋追擊一次" if instant else _plus(_plus("全場 ", field_duration(v_field,v_type=="royal")), " 秒")) if _ok(v_field) else ("全場" if _ok((_same(v_ability.get("shape"), "global"))) else _plus((_last if _test(_read(v_aim, 3)) else v_ability.get("reach")), " 射程")))) if _ok(v_ability) else ""), "release": v_projected, "enemies": v_enemies, "tele": v_tele, "units": v_units, "beams": v_beams, "spells": v_spellsOut, "clones": _map(v_s.get("clones"), part_snapshot_230004.bind(v_t)), "towers": _map(v_s.get("towers"), part_snapshot_230039), "fence": v_s.get("fence"), "rampart": ([v_g.get("rampart").get("x"), v_g.get("rampart").get("y")] if _ok(v_g.get("rampart")) else []), "zones": _map(v_g.get("zones"), part_snapshot_230170), "fields": _map(v_s.get("fields"), part_snapshot_230216.bind(v_t)), "drops": _map(v_g.get("drops"), part_snapshot_230277), "bullets": _map(v_g.get("bullets"), part_snapshot_230337), "mortars": _map(v_g.get("mortars"), part_snapshot_230414.bind(v_t)), "sparks": _map(_slice((_last if _test(v_s.get("contacts")) else []), (-60)), part_snapshot_230521.bind(v_t)), "fx": _map(v_g.get("riteEffects"), part_snapshot_230647.bind(v_t)), "slow": focus_slow(p_r), "spread":v_g.get("spread",false), "drawLeft":v_g.deck.size(), "spentCards":v_g.discard.size(), "hurt": v_g.get("impact"), "shield": (_value(v_g.get("wardUntil")) > _value(v_t)), "guard": (_last if _test(v_s.get("shield")) else 0), "towerReach": v_towerRange()})

# Advance at most 1/60 simulation second per substep. Chapter cuts freeze game time.
func focus_slow(p_r):
	if not p_r.get("slow") or v_mode!="playing" or v_game.get("transition"):return false
	if v_wallAim or v_game.siege.get("placing") or v_aimingPC:return true
	return bool(v_game.get("spread",false)) if p_r.get("central") else not v_selected.items.is_empty()

func v_tick(p_r: Variant = null):
	ground_entries.clear()
	v_mousePosition = {"x": p_r.get("x"), "y": p_r.get("y")}
	v_sounds = []
	v_now = _plus(v_now, (_value((_last if _test(p_r.get("dt")) else 0)) * 1000))
	if _ok(p_r.get("init")):
		v_setup(p_r)
	for u_230921 in _items((_last if _test(p_r.get("commands")) else [])):
		var v_cmd = u_230921
		v_input(v_cmd, p_r)
	if ((_ok(v_game) and (_same(v_mode, "playing"))) and (not _ok(p_r.get("init")))):
		if p_r.get("bench",-1)>=0:
			v_stress(p_r.get("bench"))
		if deal.task != -1: deal.poll(v_game)
		v_padMove["x"] = (_last if _test(p_r.get("dx")) else 0)
		v_padMove["y"] = (_last if _test(p_r.get("dy")) else 0)
		var v_slow=focus_slow(p_r)
		var v_steps = v_battleSpeed()
		var v_dt = min(0.1, (_last if _test(p_r.get("dt")) else 0))
		_change(v_game, "playElapsedMs", "+=", ((v_dt * 1000) * v_steps))
		# Chapter cinematics use real frame time once, independent of selection and speed.
		if v_game.get("transition"):
			v_advanceChapter(v_dt)
			return v_snapshot(p_r)
		var v_n = max(1, ceili((v_dt * 60)))
		var v_i = 0
		while ((_value(v_i) < _value((v_steps * v_n))) and (_same(v_mode, "playing"))):
			var v_cut = v_game.get("transition")
			v_update(((v_dt * (p_r.get("focusRate",.5) if v_slow else 1)) / float(v_n)))
			if (_ok(v_cut) or _ok(v_game.get("transition"))):
				break
			v_i += 1
	return v_snapshot(p_r)

var v_signatureNames=["幻影分身","傀儡巡守","元素地雷","元素箭塔"]
func v_byId(id):
	if v_slots==null:v_slots={}
	if not v_slots.has(id):v_slots[id]=_choice()
	return v_slots[id]

func _legalGroups_cached():
	if v_legalGroups==null:v_legalGroups=v_listLegalGroups(v_game.hand)
	return v_legalGroups

func _finderGroups_cached():
	if v_finderGroups==null:v_finderGroups=v_orderFinderGroups(_legalGroups_cached())
	return v_finderGroups

func v_augmentIcon(index,role=null):
	return {"icon":index,"role":role}

func v_structuredClone(obj):
	if obj is Ledger:return Ledger.new(obj.pairs,obj.items)
	if obj is Dictionary or obj is Array:return obj.duplicate(true)
	return obj

func v_audio(key,volume=1,element=null,weather=null):
	if not key or v_soundTimes.get(key,-1000)>v_now:return
	v_soundTimes[key]=v_now+(105 if key in ["step","stone","hit","impact","enemy","release"] else 70)
	if v_sounds.size()<14 or key.begins_with("@") or key in ["boss","milestone","decline","half"]:v_sounds.append([key,volume,int(element) if element is float or element is int else 0,weather])

func v_initialProfile():
	return {"gold":0,"owned":[],"equipped":null,"best":[0,0,0,0]}

func v_setup(req):
	v_card_guide=null
	release_run()
	v_selected=Ledger.new()
	v_pendingSave=false
	v_mode="title"
	v_aimingPC=false
	v_wallAim=null
	v_slot=null
	v_paid=[]
	v_trialActive=req.get("trial",false)
	v_academyProfile=v_initialProfile()
	v_warning=""
	v_floaters=[]
	if req.get("saved","")=="" :return
	var env=JSON.parse_string(req.saved)
	failure="無法識別此存檔，已保留原檔。"
	if not env is Dictionary or env.get("schema")!=2:return
	var blob=env.get("content","")
	if not blob is String or blob.sha256_text()!=env.get("checksum"):return
	var doc=Marshalls.base64_to_variant(blob,false)
	if not doc is Dictionary or doc.get("trial")!=v_trialActive:return
	if not v_validProfile(doc.get("profile")) or not doc.get("receipts") is Array:return
	v_paid=doc.receipts
	v_slot=doc.get("battle")
	v_academyProfile=doc.profile
	if v_slot!=null:
		if not v_slot is Dictionary or not v_slot.get("nodes") is Array or not v_slot.get("selected") is Array:return
		if v_unpack(v_slot.nodes)==null:return
	failure=""

func v_persist():
	v_lastSave=v_now
	v_pendingSave=false
	if v_game!=null and not v_mode in ["win","lose"]:
		v_slot={"nodes":v_pack(v_game),"selected":v_selected.items.duplicate()}
	var content=Marshalls.variant_to_base64({"profile":v_academyProfile,"trial":v_trialActive,"battle":v_slot,"receipts":v_paid},false)
	return JSON.stringify({"schema":2,"content":content,"checksum":content.sha256_text()})

# Snapshot identities once, including the spell table used in collision dispatch.
func _encode(obj,nodes,marked,arrays):
	if obj is not Dictionary and obj is not Array and obj is not Ledger:
		return null if obj is Callable else obj
	var i=nodes.size()
	if obj is Dictionary:
		if obj.has("__node"):return {"ref":obj.__node}
		obj["__node"]=i
		marked.append(obj)
	else:
		for item in arrays:
			if is_same(item[0],obj):return {"ref":item[1]}
		arrays.append([obj,i])
	nodes.append(null)
	var data=[]
	if obj is Dictionary:
		for k in v_spells:
			if is_same(v_spells[k],obj):
				nodes[i]=["spell",k]
				return {"ref":i}
		for k in obj:
			if k!="__node":data.append([k,_encode(obj[k],nodes,marked,arrays)])
		nodes[i]=["object",data]
	elif obj is Array:
		for el in obj:data.append(_encode(el,nodes,marked,arrays))
		nodes[i]=["array",data]
	else:
		for el in obj.items:
			if obj.pairs:data.append([_encode(el[0],nodes,marked,arrays),_encode(el[1],nodes,marked,arrays)])
			else:data.append(_encode(el,nodes,marked,arrays))
		nodes[i]=["map" if obj.pairs else "set",data]
	return {"ref":i}

func v_pack(obj):
	var nodes=[]
	var marked=[]
	_encode(obj,nodes,marked,[])
	for d in marked:d.erase("__node")
	return nodes

func _resolve(el,all):
	if el is Dictionary and el.has("ref"):return _read(all,el.ref)
	return el

func v_unpack(nodes):
	var all=[]
	if not nodes:return null
	for node in nodes:
		if not node is Array or node.size()!=2:return null
		match node[0]:
			"spell":
				if not v_spells.has(node[1]):return null
				all.append(v_spells[node[1]])
			"array":all.append([])
			"object":all.append({})
			"map","set":all.append(Ledger.new(node[0]=="map"))
			_:return null
	for i in nodes.size():
		var kind=nodes[i][0]
		if kind=="spell":continue
		if not nodes[i][1] is Array:return null
		for el in nodes[i][1]:
			if kind in ["object","map"] and (not el is Array or el.size()!=2):return null
			match kind:
				"array":all[i].append(_resolve(el,all))
				"set":all[i].items.append(_resolve(el,all))
				"map":all[i].items.append([_resolve(el[0],all),_resolve(el[1],all)])
				"object":all[i][el[0]]=_resolve(el[1],all)
	var battle=all[0]
	if not battle is Dictionary or not battle.has("runId") or not battle.get("damageTotals") is Ledger:return null
	if not battle.get("hand") is Array or not battle.get("enemies") is Array or not battle.get("player") is Dictionary:return null
	if not battle.get("campaignLimit") in [40,60] or battle.wave>=battle.campaignLimit:return null
	return battle


func v_random_fraction():
	return v_runRandom()


# Break references kept by role controllers or completed choice callbacks.
func release_run():
	deal.finish()
	if v_slots!=null:
		for control in v_slots.values():
			for child in control.get("children",[]):
				if child is Dictionary:child.erase("onclick")
			control.erase("onclick")
			control.children=[]
	if v_game!=null:
		for c in v_game.siege.get("contacts",[]):
			if c.target is Dictionary:c.target.erase("contact")
		for unit in v_game.siege.units:
			unit.erase("beam")
			unit.erase("link")
			unit.erase("target")
		for e in v_game.enemies:
			e.erase("contact")
			e.erase("telegraph")
			e.erase("parent")
		v_game=null
	_last=null
