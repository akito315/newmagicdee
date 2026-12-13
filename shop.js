'use strict';

const shopSlots = Object.keys(slotLabels);
const shopPrices = {普通:12, 精良:24, 稀有:42, 史詩:70, 傳說:140};
let shopSlot = 'weapon';
let shopReturn = 'playing';
let pendingTrade = '';

function gearName(item) {
  return item.name + (item.level ? ' +' + item.level : '');
}

function resale(item) {
  return item ? Math.floor(shopPrices[item.rarity] / 3) + 3 * (item.level || 0) : 0;
}

function upgradeItem(item) {
  const base = item.base || item;
  const level = (item.level || 0) + 1;
  const upgraded = {...base, base, level};
  let bonus;
  if (item.slot === 'weapon') {
    upgraded.damage = (base.damage ?? (base.element === null ? 10 : 6)) + level * 2;
    bonus = '主彈傷害 +' + level * 2;
  } else if (item.slot === 'armor') {
    upgraded.guard = (base.guard || 0) + level;
    bonus = '受傷減免 +' + level;
  } else {
    upgraded.regen = (base.regen || 0) + level * .05;
    bonus = '回魔速度 +' + level * 5 + '%';
  }
  upgraded.effect = base.effect + ' · 強化 ' + bonus;
  return upgraded;
}

function openShop() {
  if (!['playing','paused'].includes(mode)) return;
  shopReturn = mode;
  pendingTrade = '';
  shopSlot = 'weapon';
  if (game.shopStock?.wave !== game.wave) {
    const stock = {wave:game.wave};
    for (const slot of shopSlots) {
      const pool = gearCatalog.filter(item => item.slot === slot && shopPrices[item.rarity] <= 24 + game.wave * 12);
      stock[slot] = pool[Math.floor(runRandom() * pool.length)];
    }
    game.shopStock = stock;
  }
  setMode('shop');
  renderShop();
}

function shopBack() {
  if (pendingTrade) {
    pendingTrade = '';
    return renderShop();
  }
  if (shopReturn === 'paused') {
    setMode('playing');
    pause();
  } else setMode('playing');
}

function gearPlate(caption, item, empty) {
  const panel = document.createElement('article');
  const heading = document.createElement('small');
  heading.textContent = caption;
  panel.append(heading);
  if (!item) {
    const text = document.createElement('p');
    text.textContent = empty;
    panel.append(text);
    return panel;
  }
  const icon = document.createElement('i');
  setGearArt(icon,item);
  const name = document.createElement('strong');
  name.textContent = gearName(item);
  const rarity = document.createElement('small');
  rarity.textContent = item.rarity;
  rarity.style.color = gearColors[item.rarity];
  const effect = document.createElement('p');
  effect.textContent = item.effect;
  panel.append(icon,name,rarity,effect);
  return panel;
}

function renderShop() {
  const stock = game.shopStock, held = game.siege[shopSlot], offer = stock[shopSlot];
  const level = held?.level || 0;
  const forging = held && level < 9 ? upgradeItem(held) : null;
  const coins = 8 + 4 * level, shards = 1 + Math.floor(level / 3);
  const net = offer ? shopPrices[offer.rarity] - resale(held) : 0;
  showPanel('城門商店','金幣 ' + game.gold + '　符鐵 ' + game.shards,padActive ? '方向鍵選擇 · 右側動作鍵確認 · 下方動作鍵返回' : '每波換貨 · 吸收裝備或精英戰利品可得符鐵');
  const shelf = byId('shop-shelf');
  shelf.replaceChildren(gearPlate('已裝備',held,'裝備欄空置'), pendingTrade === 'forge'
    ? gearPlate('強化後',forging,'已達上限')
    : gearPlate('本波貨品',offer,'本波售罄'));
  const actions = byId('actions');
  actions.className = 'shop-actions';
  actions.replaceChildren();
  function button(icon, label, run, disabled=false) {
    const b = document.createElement('button');
    b.dataset.ui=icon;
    b.type = 'button';
    b.textContent = label;
    b.disabled = disabled;
    b.onclick = () => { if (mode === 'shop' && b.isConnected && !b.disabled) run(); };
    actions.append(b);
    return b;
  }
  if (pendingTrade) {
    const order = pendingTrade;
    const summary = order === 'buy' ? '售價 ' + shopPrices[offer.rarity] + '・舊裝折抵 ' + resale(held) + (net >= 0 ? '・支付 ' + net : '・收取 ' + -net) + ' 金幣'
      : order === 'sell' ? '出售「' + gearName(held) + '」收取 ' + resale(held) + ' 金幣'
      : '強化至 +' + forging.level + '・支付 ' + coins + ' 金幣及 ' + shards + ' 符鐵';
    stat('footnote',summary);
    button('back','返回',shopBack).focus();
    button('confirm','確認' + ({buy:'購買',sell:'出售',forge:'強化'})[order], () => {
      if (order === 'buy' && offer && game.gold >= net) {
        game.gold -= net; game.siege[shopSlot] = offer; stock[shopSlot] = null;
      } else if (order === 'sell' && held) {
        game.gold += resale(held); game.siege[shopSlot] = null;
      } else if (order === 'forge' && forging && game.gold >= coins && game.shards >= shards) {
        game.gold -= coins; game.shards -= shards; game.siege[shopSlot] = forging;
      }
      pendingTrade = '';
      checkpoint.write();
      soundscape.play('select'); refreshHud(); renderShop();
    });
    return;
  }
  for (const slot of shopSlots) {
    const b = button(slot,slotLabels[slot], () => { shopSlot=slot; renderShop(); });
    b.setAttribute('aria-pressed',slot===shopSlot);
    if (slot===shopSlot) b.focus();
  }
  const review = order => { pendingTrade=order; renderShop(); };
  button('buy',offer ? '買入 · ' + shopPrices[offer.rarity] : '售罄',()=>review('buy'),!offer || game.gold < net);
  button('sell',held ? '賣出 · ' + resale(held) : '賣出',()=>review('sell'),!held);
  button('forge',level===9 ? '強化已滿' : '強化 · ' + coins + ' 金／' + shards + ' 鐵',()=>review('forge'),!forging || game.gold<coins || game.shards<shards);
  button('back','離開商店',shopBack);
}
byId('shop-open').onclick=openShop;
