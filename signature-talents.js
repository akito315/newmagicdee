'use strict';

// Each row is one branch from the hero's existing specialty. The order inside
// the row is both the learning path and the column order in the painted atlas.
const signaturePaths = [
  [
    ['鏡步', [
      ['swift-echo','逐影步','分身巡邏移速提高 15%。'],
      ['watchful-echo','鏡哨','分身每次重新評估走位提早 0.25 秒。'],
      ['quick-echo','殘光先鋒','新分身可立即嘗試普通攻擊。'],
      ['long-echo','遠望鏡','分身普通攻擊索敵距離增加 36。'],
      ['keen-echo','千面之刃','分身普通攻擊及武器射擊的攻速加成增加 18 個百分點。']]],
    ['咒紋', [
      ['mana-well','燭芯','主角開局 MP 及上限各增加 1。'],
      ['long-rune','延筆','主角及同步分身的牌型施法距離增加 20，受戰場射程上限約束。'],
      ['wide-rune','拓印','主角及同步分身的牌型作用範圍加成增加 6 個百分點。'],
      ['steady-rune','銘心','HIT 開始衰減前的等候時間延長 2 秒。'],
      ['mirror-mana','返照','每次成功召喚分身回復 1 MP，每次發動計一次。']]],
    ['守心', [
      ['blood-seal','赤心石','主角生命上限及開局生命增加 8，分身複製召喚時的生命。'],
      ['mirror-ward','護影衣','主角與分身受擊後的無敵時間延長 0.12 秒。'],
      ['field-balm','隨身藥','拾到裝備時回復量增加 2 HP，低血量沿用雙倍規則。'],
      ['return-banner','歸陣旗','完成一波時，主角及存活分身各額外回復 3 HP。'],
      ['birth-ward','初現結界','每個新分身出現時至少有 1.2 秒無敵。']]],
  ],
  [
    ['機關', [
      ['quick-feet','走絲輪','傀儡巡邏移速提高 15%。'],
      ['intent','觀陣目','傀儡重新選擇附近巡邏位置的間隔由 0.55 減至 0.38 秒。'],
      ['winding','預上發條','新傀儡首次普攻的準備時間縮短 0.35 秒。'],
      ['rhythm','雙擒縱輪','傀儡普通射擊間隔縮短 0.15 秒。'],
      ['vigil','守門機心','傀儡普攻命中正在蓄勢破門的敵人時威力增加 15%。']]],
    ['合奏', [
      ['link-span','延絲','普通傀儡尋找合擊同伴的半徑增加 25。'],
      ['duet','雙絲和音','有合適同伴時，合擊機率由 20% 升至 25%。'],
      ['ensemble','第三琴弦','邀請第三、第四名普通傀儡加入合擊的機率由 45% 升至 60%。'],
      ['encore','再奏齒輪','合擊冷卻由 3 秒縮短至 2.5 秒。'],
      ['chord','共鳴匣','普通傀儡合擊的直接傷害增加 15%。']]],
    ['導絲', [
      ['quick-thread','急收線','元素配對時傀儡準備下一次普攻的時間縮短至最多 0.09 秒。'],
      ['spool','長線軸','每隻傀儡可儲存的急射次數由 6 增至 8。'],
      ['accelerator','輕梭','連續急射之間的間隔由 0.32 減至 0.26 秒。'],
      ['inlay','銘線芯','配對元素牌給予傀儡的永久本局充能增量提高 15%。'],
      ['thread-blade','穿梭刃','傀儡繼承武器的濺射或穿透傷害增加 18%。']]],
  ],
  [
    ['佈雷', [
      ['short-fuse','短引線','地雷落地至蓄滿的時間由 1.5 秒縮短至 1.25 秒。'],
      ['fast-throw','飛星扣','投擲地雷的飛行時間縮短 20%。'],
      ['sensitive','感壓盤','原效果為啟動偵測半徑增加 8。本版偵測與爆風共用半徑，額外範圍暫未生效。'],
      ['reset-spring','復位彈簧','可重爆地雷再次武裝的等待時間縮短 0.3 秒。'],
      ['fresh-charge','輪替彈匣','技 1 每份陷阱充能的回復時間縮短 0.4 秒。']]],
    ['爆芯', [
      ['mine-core','裂紋爆芯','每次地雷爆炸基礎威力增加 3。'],
      ['tuning','疊刻','向已有地雷注入手牌時，增幅由 0.35 升至 0.40。'],
      ['pressure','雙壓盤','原效果為對子強化地雷時，基礎半徑額外增加 5，上限增至 96。本版受半徑硬上限限制，額外範圍暫未生效。'],
      ['siege-mine','斷甲釘','地雷爆炸命中小王或領主時傷害增加 12%。'],
      ['full-charge','臨界晶體','蓄滿地雷的直接爆炸傷害倍率由 1.5 升至 1.65。']]],
    ['封鎖', [
      ['cinder','餘燼彈殼','火地雷的持續燃燒延長 1 秒。'],
      ['brine','寒潮閥','水地雷的緩速延長 1 秒。'],
      ['anchor','地錨','土地雷的定身額外延長 0.5 秒。'],
      ['wind-shear','反衝翼','風地雷的擊退距離由 48 增至 60。'],
      ['null-shell','消彈幕','已蓄滿或注入元素的地雷，消除敵彈的半徑額外增加 20。']]],
  ],
  [
    ['校炮', [
      ['bore','校準膛線','元素戰塔首擊基礎威力增加 2。'],
      ['gears','快轉齒輪','受指揮的元素戰塔射擊間隔縮短 0.13 秒。'],
      ['command-time','長鳴哨','每次部署或下令後，元素戰塔的開火時間延長 0.6 秒。'],
      ['lock','鷹眼鏡','指揮落點搜尋敵人的半徑由 80 增至 100。'],
      ['conductor','黃銅指揮杖','每次指令注入戰塔首發的手牌威力加成由 65% 升至 80%。']]],
    ['跳電', [
      ['bridge','弧光橋','連鎖彈尋找下一目標的距離增加 20。'],
      ['relay','瞬導線圈','連鎖彈跳往下一目標的間隔由 0.10 減至 0.075 秒。'],
      ['overcoil','過載線圈','連鎖彈對遠攻敵人的傷害增加 12%。'],
      ['breaker','破陣電弧','連鎖彈對小王及領主的傷害增加 12%。'],
      ['endcap','尾電容','彈跳強度降至 70% 或以下時，每一跳額外造成 4 點基礎傷害，沿用該跳元素生剋。']]],
    ['工事', [
      ['rivets','鉚釘座','新架設的元素戰塔耐久度由 16 增至 20。'],
      ['bracing','斜撐甲','每次元素戰塔受擊減免 1 點傷害，最低仍受 1 點。'],
      ['field-tools','修塔扳手','向元素戰塔成功下令時回復 2 耐久，最高回到上限。'],
      ['repair-gate','榫接城門','每守完一波，額外修復 2 點城門耐久。'],
      ['quick-rack','備用炮架','技 1 每份炮架充能的回復時間縮短 0.4 秒。']]],
  ],
];

// The last branch confers an additional spell at the paid hand's aim point.
// Each role uses distinct motifs and a secondary effect at impact.
const signaturePatterns=[
  [['pair','雙鏡斬'],['triple','三星裂印'],['straight','逐光長蛇'],['house','赤鏡王冠'],['royal','萬象天鏡']],
  [['single','穿針引魂'],['pair','雙線繭'],['flush','五色織陣'],['house','絲庭舞會'],['royal','星幕終曲']],
  [['pair','雙生封印'],['straight','連環雷脈'],['flush','五芒禁地'],['four','四鎖葬陣'],['royal','封界深淵']],
  [['single','穿甲信標'],['triple','三角火網'],['straight','磁軌列陣'],['four','四柱轟鳴'],['royal','天頂主炮']]
];
const signatureSecondary=['隔 0.18 秒再造成半額傷害','命中時定身 0.6 秒','命中時延後敵人射擊至少 1.2 秒','命中時擊退 18 距離，領主只退 5'];
const riteHandNames={single:'單張',pair:'對子',triple:'三條',straight:'蛇',flush:'同花',house:'骷髏',four:'四條',royal:'同花順'};
const riteSizes=[36,46,57,70,85], ritePowers=[8,11,14,18,24];
function createSignatureNodes(roots){
  const nodes=[];
  signaturePaths.forEach((paths,hero)=>{
    const patterns=signaturePatterns[hero].map(([pattern,name],rank)=>[
      'rite-'+hero+'-'+pattern,name,
      '成功打出'+riteHandNames[pattern]+'，在落點半徑 '+riteSizes[rank]+' 追加 '+ritePowers[rank]+' 基礎元素傷害，'+signatureSecondary[hero]+'。',pattern
    ]);
    [...paths,['牌型秘術',patterns]].forEach(([branch,steps],column)=>{
      let requires=roots[hero].id;
      steps.forEach(([id,name,detail,pattern],depth)=>{
        nodes.push({hero,id,name,detail,pattern,requires,branch,column,depth,cost:200,
          tactic:'派生路線　'+branch+'　·　第 '+(depth+1)+' 階'});
        requires=id;
      });
    });
  });
  return nodes;
}
function trained(id){return game.signature?.has(id) || false;}
