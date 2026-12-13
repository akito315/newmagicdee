'use strict';

const materialFragments = {
  2: [
    ['polygon(0 0, 100% 0, 60% 38%, 0 20%)', -18, -16, -37],
    ['polygon(100% 0, 100% 100%, 62% 100%, 60% 38%)', 19, -8, 47],
    ['polygon(0 20%, 60% 38%, 62% 100%, 0 100%)', -11, 18, -40],
  ],
  3: [
    ['polygon(0 0, 100% 0, 100% 16%, 0 40%)', 29, -18, 50],
    ['polygon(0 40%, 100% 16%, 100% 44%, 0 67%)', 42, -6, 88],
    ['polygon(0 67%, 100% 44%, 100% 72%, 0 89%)', 47, 7, 104],
    ['polygon(0 89%, 100% 72%, 100% 100%, 0 100%)', 34, 21, 127],
  ],
};

function removeAfterEffect(node) {
  node.addEventListener('animationend', event => {
    if (event.target === node) node.remove();
  });
  node.addEventListener('animationcancel', event => {
    if (event.target === node) node.remove();
  });
}

// Only the cosmetic layer is masked. HUD hit testing and the next hand stay live.
function shieldRelease(){
  const box=ghosts.getBoundingClientRect(),scale=box.width/viewSpan;
  const rail=byId('action-rail').getBoundingClientRect();
  const cutouts=[];
  function clear(o,r,dy=0){
    const x=(o.x-viewLeft)*scale,y=(o.y+dy)*box.height/H;
    if(x+r*scale<box.width*.4 || y+r*scale<box.height*.52)return;
    cutouts.push('radial-gradient(circle at '+Math.round(x)+'px '+Math.round(y)+'px, transparent '+Math.round(r*scale)+'px, black '+Math.round((r+14)*scale)+'px)');
  }
  clear(game.player,53*modelScale,-26*modelScale);
  for(const b of game.bullets)clear(b,(b.r||6)+14);
  for(const b of game.mortars)clear(b,b.r+12);
  const aim=thumbAim?.point||padAim||pointer?.point;
  if(aim)clear(aim,26);
  ghosts.style.maskImage=cutouts.join(',')||'none';
  ghosts.style.maskComposite='intersect';
  const x=rail.left-box.left-5,y=rail.bottom-box.top+5;
  ghosts.style.clipPath='polygon(0 0,'+x+'px 0,'+x+'px '+y+'px,100% '+y+'px,100% 100%,0 100%)';
}

function animateHandRelease(type, cards) {
  const bounds = ghosts.getBoundingClientRect();
  const played = new Map(cards.map((card, index) => [card.id, {card, index}]));
  const layer = document.createDocumentFragment();
  const playerX=(game.player.x-viewLeft)*bounds.width/viewSpan+bounds.left;
  const playerTop=(game.player.y-80*modelScale)*bounds.height/H+bounds.top;
  let lift=Infinity;
  for(const node of handElement.children){
    if(!played.has(Number(node.dataset.card)))continue;
    const r=node.querySelector('.card-face').getBoundingClientRect();
    const close=playerX>=r.left-r.width && playerX<=r.right+r.width && r.top<playerTop+r.height*1.5;
    lift=Math.min(lift,r.height*(close?.24:.52));
  }
  for (const node of handElement.children) {
    const entry = played.get(Number(node.dataset.card));
    const rect = node.getBoundingClientRect();
    const effect = document.createElement('span');
    effect.style.left = (rect.left - bounds.left) / bounds.width * 100 + '%';
    effect.style.top = (rect.top - bounds.top) / bounds.height * 100 + '%';
    effect.style.setProperty('--face', getComputedStyle(node.querySelector('.card-face')).width);
    effect.style.setProperty('--angle', node.style.getPropertyValue('--angle'));
    if (entry) {
      const {card, index} = entry;
      effect.className = 'card-cast';
      effect.style.setProperty('--lift',-lift+'px');
      const turn=parseFloat(getComputedStyle(node.querySelector('.card-face')).rotate)||0;
      effect.style.setProperty('--angle',((parseFloat(node.style.getPropertyValue('--angle'))||0)+turn)+'deg');
      effect.style.setProperty('--fx-delay', index * (type === 'straight' ? 35 : 14) + 'ms');
      effect.style.setProperty('--flare', elements[card.element].light);
      if (index === Math.floor(cards.length / 2)) effect.dataset.pattern = type;
      const origin = document.createElement('span');
      origin.className = 'cast-card';
      origin.dataset.material = card.element;
      origin.append(cardNode(card));
      for (const [cut, dx, dy, turn] of materialFragments[card.element] || []) {
        const fragment = cardNode(card);
        fragment.classList.add('fragment');
        fragment.style.clipPath = cut;
        fragment.style.setProperty('--shard-x', dx / 12.8 + 'cqw');
        fragment.style.setProperty('--shard-y', dy / 12.8 + 'cqw');
        fragment.style.setProperty('--shard-turn', turn + 'deg');
        origin.append(fragment);
      }
      effect.append(origin);
    } else {
      effect.className = 'card ghost';
      effect.dataset.element = node.dataset.element;
      effect.style.setProperty('--element', elements[Number(node.dataset.element)].ink);
      effect.append(node.querySelector('.card-face').cloneNode(true));
    }
    layer.append(effect);
    removeAfterEffect(effect);
  }
  ghosts.append(layer);
  shieldRelease();
}
