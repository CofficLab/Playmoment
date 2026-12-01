/* PlayMoment macOS workbench mock (Lumi ActivityBar shell: a sidebar entry per
   game, the active game injected into the content area). Window is laid out by
   poster.css; renderPlayMomentMac only fills #app. */

function renderPlayMomentMac({ lang = 'en', view = 'gomoku', target = '#app' } = {}) {
  const P = PM.langs[lang];
  const root = document.querySelector(target);
  if (!root) return;

  const selected = {
    gomoku: 0, xiangqi: 1, sudoku: 4, hanzi: 10, snake: 9, settings: -1,
  }[view];

  const bar = PM.order
    .map((name, i) => `<span class="ab-item ${i === selected ? 'selected' : ''}">${PM.icon(name, 19)}</span>`)
    .join('');

  const body = (() => {
    switch (view) {
      case 'gomoku':
        return gomokuScreen(P);
      case 'xiangqi':
        return xiangqiScreen(P);
      case 'sudoku':
        return sudokuScreen(P);
      case 'hanzi':
        return hanziScreen(P);
      case 'snake':
        return snakeScreen(P);
      default:
        return settingsScreen(P);
    }
  })();

  root.innerHTML = `
    <div class="mac-window">
      <div class="window-titlebar">
        <span class="traffic-light tl-red"></span>
        <span class="traffic-light tl-orange"></span>
        <span class="traffic-light tl-green"></span>
        <span class="win-title">${P.appName}</span>
        <span class="win-trail"></span>
      </div>
      <div class="window-body">
        <div class="activity-bar">${bar}</div>
        <div class="wb">
          <div class="wb-toolbar">
            <span class="wb-brand">${PM.icon('snake', 15)}<em>${P.appName}</em></span>
            <span class="wb-space"></span>
            <span class="wb-gear">${PM.gear(16)}</span>
          </div>
          <div class="wb-content">${body}</div>
        </div>
      </div>
    </div>`;
}

/* ---------- shared screen chrome ---------- */

function macHead(title, right = '') {
  return `<div class="mhead"><div class="mtitle">${title}</div><div class="mhead-right">${right}</div></div>`;
}

function pill(text) {
  return `<span class="turn-pill">${text}</span>`;
}

function smallBtn(text) {
  return `<span class="gbtn small">${text}</span>`;
}

/* ---------- screens ---------- */

function gomokuScreen(P) {
  const W = 520;
  return `
    ${macHead(P.games[0], `<span class="score-line">● 9 · ○ 9</span>`)}
    <div class="center-wrap">${gomokuBoard(W)}</div>`;
}

function xiangqiScreen(P) {
  return `
    ${macHead(P.xiangqi.title,
      `${pill(P.xiangqi.turn)}${smallBtn(P.xiangqi.undo)}${smallBtn(P.xiangqi.restart)}`)}
    <div class="center-wrap">${xiangqiBoardMac(400)}</div>`;
}

function sudokuScreen(P) {
  return `
    ${macHead(P.sudoku.title, `<span class="score-line">12:34</span>`)}
    <div class="center-wrap"><div class="board-col">
      ${sudokuBoard()}
      <div class="keypad">${[1, 2, 3, 4, 5, 6, 7, 8, 9].map((n) => `<span>${n}</span>`).join('')}</div>
    </div></div>`;
}

function hanziScreen(P) {
  return `
    ${macHead(P.hanzi.title)}
    <div class="center-wrap">
      <div class="hanzi-card mac">
        <div class="hanzi-pinyin">${P.hanzi.pinyin}</div>
        <div class="hanzi-grid"><span>山</span></div>
        <div class="hanzi-meaning">${P.hanzi.meaning}</div>
      </div>
    </div>`;
}

function snakeScreen(P) {
  return `
    ${macHead(P.snake.title,
      `<span class="score-line">${P.snake.score} 12 · ${P.snake.best} 48</span>`)}
    <div class="center-wrap"><div class="snake-wrap"><div class="snake-scale">${snakeBoard()}</div></div></div>`;
}

function settingsScreen(P) {
  const rows = PM.order.map((name, i) => `
    <div class="set-row">
      <span class="set-icon" style="color:${PM.cardColors(i).from}">${PM.icon(name, 17)}</span>
      <span class="set-name">${P.games[i]}</span>
      <span class="toggle ${i === 15 ? 'off' : 'on'}"><i></i></span>
    </div>`).join('');

  return `
    <div class="settings-page">
      <div class="set-title">${P.settings.title}</div>
      <div class="set-sub">${P.settings.games} · 16</div>
      <div class="set-grid">${rows}</div>
      <div class="set-grid single">
        <div class="set-row">
          <span class="set-name">${P.settings.theme}</span>
          <span class="set-value">${P.settings.themeName}</span>
        </div>
        <div class="set-row">
          <span class="set-name">${P.settings.about}</span>
          <span class="set-value">${P.settings.version}</span>
        </div>
      </div>
    </div>`;
}

/* ---------- boards ---------- */

function gomokuBoard(W) {
  const pad = 22;
  const step = (W - pad * 2) / 14;
  const H = W;
  const pos = (n) => pad + n * step;

  const lines = [];
  for (let i = 0; i < 15; i += 1) {
    lines.push(`<i class="g-line h" style="top:${pos(i)}px;left:${pad}px;width:${W - pad * 2}px"></i>`);
    lines.push(`<i class="g-line v" style="left:${pos(i)}px;top:${pad}px;height:${H - pad * 2}px"></i>`);
  }
  lines.push(`<i class="g-star" style="left:${pos(3)}px;top:${pos(3)}px"></i>`);
  lines.push(`<i class="g-star" style="left:${pos(11)}px;top:${pos(3)}px"></i>`);
  lines.push(`<i class="g-star" style="left:${pos(7)}px;top:${pos(7)}px"></i>`);
  lines.push(`<i class="g-star" style="left:${pos(3)}px;top:${pos(11)}px"></i>`);
  lines.push(`<i class="g-star" style="left:${pos(11)}px;top:${pos(11)}px"></i>`);

  const black = [[4, 4], [5, 4], [6, 4], [7, 4], [5, 5], [6, 6], [8, 8], [9, 7], [6, 8]];
  const white = [[3, 4], [5, 6], [6, 5], [7, 6], [8, 6], [9, 6], [7, 7], [4, 6], [7, 3]];
  const stones = [
    ...black.map(([r, c], i) => `<i class="stone b ${r === 7 && c === 4 ? 'last' : ''}" style="left:${pos(c)}px;top:${pos(r)}px"></i>`),
    ...white.map(([r, c]) => `<i class="stone w" style="left:${pos(c)}px;top:${pos(r)}px"></i>`),
  ].join('');

  return `<div class="gomoku" style="width:${W}px;height:${H}px">${lines.join('')}${stones}</div>`;
}

function xiangqiBoardMac(W) {
  const pad = 24;
  const step = (W - pad * 2) / 8;
  const river = 24;
  const H = pad * 2 + step * 9 + river;
  const x = (col) => pad + col * step;
  const y = (row) => pad + row * step + (row > 4 ? river : 0);

  const lines = [];
  for (let r = 0; r < 10; r += 1) {
    lines.push(`<i class="x-line h" style="left:${pad}px;top:${y(r)}px;width:${W - pad * 2}px"></i>`);
  }
  for (let c = 0; c < 9; c += 1) {
    lines.push(`<i class="x-line v" style="left:${x(c)}px;top:${y(0)}px;height:${y(4) - y(0)}px"></i>`);
    lines.push(`<i class="x-line v" style="left:${x(c)}px;top:${y(5)}px;height:${y(9) - y(5)}px"></i>`);
  }
  lines.push(`<i class="x-line v" style="left:${x(0)}px;top:${y(0)}px;height:${y(9) - y(0)}px"></i>`);
  lines.push(`<i class="x-line v" style="left:${x(8)}px;top:${y(0)}px;height:${y(9) - y(0)}px"></i>`);

  const top = ['車', '馬', '象', '士', '將', '士', '象', '馬', '車'];
  const bottom = ['車', '馬', '相', '仕', '帥', '仕', '相', '馬', '車'];
  const pieces = [];
  top.forEach((ch, c) => pieces.push([0, c, ch, 'b']));
  bottom.forEach((ch, c) => pieces.push([9, c, ch, 'r']));
  [1, 7].forEach((c) => pieces.push([2, c, '砲', 'b']));
  [1, 7].forEach((c) => pieces.push([7, c, '炮', 'r']));
  [0, 2, 4, 6, 8].forEach((c) => pieces.push([3, c, '卒', 'b']));
  [0, 2, 4, 6, 8].forEach((c) => pieces.push([6, c, '兵', 'r']));

  const marks = pieces.map(([r, c, ch, side]) => `
    <span class="xpiece ${side}" style="left:${x(c)}px;top:${y(r)}px">${ch}</span>`).join('');

  return `
    <div class="xiangqi" style="width:${W}px;height:${H}px">
      ${lines.join('')}
      <span class="x-river">楚河</span><span class="x-river right">漢界</span>
      ${marks}
    </div>`;
}
