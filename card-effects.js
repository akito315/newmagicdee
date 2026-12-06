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

function removeAfterEffect(node) {
  node.addEventListener('animationend', event => {
    if (event.target === node) node.remove();
  });
  node.addEventListener('animationcancel', event => {
    if (event.target === node) node.remove();
  });
}

function animateHandRelease(type, cards) {
  const bounds = ghosts.getBoundingClientRect();
  const played = new Map(cards.map((card, index) => [card.id, {card, index}]));
  const layer = document.createDocumentFragment();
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
