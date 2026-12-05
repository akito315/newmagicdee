'use strict';

const elementFusions = {
  3:  { colors: ['#edf8f8', '#b6cbd8'], motion: 'vapor' },
  5:  { colors: ['#ffb352', '#f5532e'], motion: 'melt' },
  9:  { colors: ['#fff1a6', '#ff643a'], motion: 'spiral' },
  6:  { colors: ['#d8af75', '#957454'], motion: 'melt' },
  10: { colors: ['#b8ffee', '#53beff'], motion: 'spiral' },
  12: { colors: ['#f9d599', '#ae906b'], motion: 'dust' },
  7:  { colors: ['#fff09a', '#ed7439', '#a56d63'], motion: 'eruption' },
  11: { colors: ['#ebffff', '#b4e4ff', '#f7bb84'], motion: 'spiral' },
  13: { colors: ['#ffd16c', '#ff7146', '#9e6041'], motion: 'spiral' },
  14: { colors: ['#a6e8e1', '#9fa879', '#e2bf82'], motion: 'wave' },
  15: { colors: ['#ff976b', '#a7e5ff', '#f9d795', '#b5f3d8'], motion: 'resonance' },
};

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

function castFormation(type, cards) {
  const targetRank = type === 'house' ? cards.find(card => cards.filter(other => other.rank === card.rank).length === 3).rank : null;
  const ordered = type === 'house' ? [...cards].sort((a, b) => Number(b.rank === targetRank) - Number(a.rank === targetRank)) : cards;
  return ordered.map((card, index) => {
    const angle = -Math.PI / 2 + TAU * index / ordered.length;
    let x = Math.cos(angle) * 31;
    let y = Math.sin(angle) * 24;
    let delay = index * 16;
    switch (type) {
      case 'single': x = 0; y = 0; break;
      case 'pair': x = index ? 29 : -29; y = 0; break;
      case 'straight':
        x = (index - 2) * 18;
        y = (2 - index) * 6;
        delay = index * 44;
        break;
      case 'house':
        x = index < 3 ? -36 + (index % 2) * 18 : 21 + (index - 3) * 18;
        y = index < 3 ? [-12, 14, 16][index] : [-11, 13][index - 3];
        break;
      case 'four':
        x = index < 4 ? (index % 2 ? 24 : -24) : 0;
        y = index < 4 ? (index < 2 ? -22 : 22) : 0;
        break;
    }
    return { card, x, y, delay, angle: x * .75 };
  });
}

function removeAfterEffect(node) {
  node.addEventListener('animationend', event => {
    if (event.target === node) node.remove();
  });
  node.addEventListener('animationcancel', event => {
    if (event.target === node) node.remove();
  });
}

function animateCastCards(type, cards, aim) {
  const effect = document.createElement('span');
  effect.className = 'card-cast';
  effect.dataset.pattern = type;
  effect.style.left = clamp(aim.point.x / W * 100, 14, 86) + '%';
  effect.style.top = clamp(aim.point.y / H * 100, 11, 83) + '%';
  for (const entry of castFormation(type, cards)) {
    const { card, x, y, delay, angle } = entry;
    const origin = document.createElement('span');
    origin.className = 'cast-card';
    origin.dataset.material = card.element;
    origin.style.setProperty('--fx-x', x / 12.8 + 'cqw');
    origin.style.setProperty('--fx-y', y / 12.8 + 'cqw');
    origin.style.setProperty('--fx-angle', angle + 'deg');
    origin.style.setProperty('--fx-delay', delay + 'ms');
    origin.style.setProperty('--flare', elements[card.element].light);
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
    castSparks(aim.point.x + x, aim.point.y + y, card.element, 8);
  }
  ghosts.append(effect);
  removeAfterEffect(effect);
}

function animateDiscard(selectedCards) {
  const bounds = stage.getBoundingClientRect();
  const played = new Set(selectedCards.map(card => card.id));
  for (const node of handElement.children) {
    const id = Number(node.dataset.card);
    if (played.has(id)) continue;
    const ghost = node.cloneNode(true);
    ghost.removeAttribute('data-card');
    ghost.removeAttribute('aria-label');
    ghost.removeAttribute('aria-pressed');
    ghost.removeAttribute('title');
    ghost.className = 'card ghost';
    ghost.disabled = true;
    const rect = node.getBoundingClientRect();
    const face = node.querySelector('.card-face');
    ghost.style.setProperty('--face', getComputedStyle(face).width);
    ghost.style.left = (rect.left - bounds.left) / bounds.width * 100 + '%';
    ghost.style.top = (rect.top - bounds.top) / bounds.height * 100 + '%';
    ghosts.append(ghost);
    removeAfterEffect(ghost);
  }
}

function drawFusion(cast, age) {
  const fusion = elementFusions[cast.elementMask];
  if (!fusion || age >= 1) return;
  const { motion, colors } = fusion;
  const { x, y } = cast.point;
  const progress = Math.sqrt(age);
  const radius = (18 + cast.spell.pulses * 6) * progress;
  const reduced = matchReducedMotion.matches;
  ctx.globalAlpha = (1 - age) * .5;
  for (let index = 0; index < (reduced ? 4 : 12); index++) {
    const angle = index * Math.PI / 6 + (motion === 'spiral' ? age * 7 : age * 2);
    const dx = Math.cos(angle) * radius;
    const dy = Math.sin(angle) * radius;
    const color = colors[index % colors.length];
    switch (motion) {
      case 'vapor': ellipse(x + dx, y + dy * .6 - age * 36, 8 + age * 10, 5 + age * 7, color); break;
      case 'melt': ellipse(x + dx * 1.1, y + dy * .48 + age * 15, 7, 4, color); break;
      case 'spiral': ellipse(x + dx, y + dy - age * 16, 4.3, 3.4, color); break;
      case 'dust': ellipse(x + dx * 1.5, y + dy * .58, 3 + age * 2, 2.3, color); break;
      case 'eruption': ellipse(x + dx * .74, y + dy * .38 - age * 34, 4, 7.3, color); break;
      case 'wave': ellipse(x + dx * 1.35, y + dy * .6 + age * 22, 5.3, 2.8, color); break;
      case 'resonance':
        ctx.beginPath();
        ctx.arc(x, y, radius * (1 + .16 * (index % 3)), angle, angle + .33);
        ctx.strokeStyle = color;
        ctx.lineWidth = 2.2;
        ctx.stroke();
        break;
    }
  }
  ctx.globalAlpha = 1;
}
