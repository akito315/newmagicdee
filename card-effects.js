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

function animateHandRelease(type, cards) {
  const bounds = ghosts.getBoundingClientRect();
  const played = new Map(cards.map((card, index) => [card.id, {card, index}]));
  const layer = document.createDocumentFragment();
  for (const node of handElement.children) {
    const entry = played.get(Number(node.dataset.card));
    if(!entry && game.reserve.has(Number(node.dataset.card)))continue;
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
