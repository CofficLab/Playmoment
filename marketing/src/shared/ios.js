/* PlayMoment iOS arcade-library mock (440 × 956 CSS px, rendered at 3×).
   Mirrors ToyboxMobileShell: header, 2-column card grid with golden-angle
   hue cards, push-into-game screens and the settings sheet. */

function renderPlayMomentIOS({ lang = 'en', view = 'library', target = '#app' } = {}) {
  const P = PM.langs[lang];
  const root = document.querySelector(target);
  if (!root) return;

  const statusBar = `
    <div class="p-status">
      <span class="p-time">9:41</span>
      <span class="p-sys">
        <svg width="18" height="12" viewBox="0 0 18 12"><g fill="currentColor">
          <rect x="0" y="8" width="3" height="4" rx="1"/><rect x="5" y="5.5" width="3" height="6.5" rx="1"/>
          <rect x="10" y="3" width="3" height="9" rx="1"/><rect x="15" y="0.5" width="3" height="11.5" rx="1"/>
        </g></svg>
        <svg width="16" height="12" viewBox="0 0 16 12"><path fill="currentColor"
          d="M8 2.2c2.4 0 4.6.9 6.2 2.4l1.2-1.2A10.4 10.4 0 008 0.8 10.4 10.4 0 00.6 3.4l1.2 1.2A8.9 8.9 0 018 2.2zm0 3.6c1.5 0 2.9.6 4 1.5l1.2-1.2A7.2 7.2 0 008 4.3a7.2 7.2 0 00-5.2 1.8L4 7.3c1.1-.9 2.5-1.5 4-1.5zm0 3.6c.7 0 1.3.3 1.8.7L8 12 6.2 10.1c.5-.4 1.1-.7 1.8-.7z"/></svg>
        <svg width="26" height="12" viewBox="0 0 26 12">
          <rect x="0.5" y="0.5" width="22" height="11" rx="3" fill="none" stroke="currentColor" opacity="0.5"/>
          <rect x="2" y="2" width="17" height="8" rx="1.8" fill="currentColor"/>
          <path d="M23.8 4v4a2.2 2.2 0 000-4z" fill="currentColor" opacity="0.5"/>
        </svg>
      </span>
    </div>`;

  const navBar = (trailing) => `
    <div class="p-nav">
      <div class="p-nav-lead"></div>
      <div class="p-nav-trail">${trailing}</div>
    </div>`;

  const home = '<div class="p-home"></div>';

  const card = (i, lastPlayed) => {
    const c = PM.cardColors(i);
    return `
      <div class="gcard" style="--from:${c.from};--to:${c.to};--glow:${c.glow}">
        <div class="gcard-row">
          <span class="gicon">${PM.icon(PM.order[i], 27)}</span>
          ${lastPlayed ? `<span class="glast">${P.lastPlayed}</span>` : ''}
        </div>
        <div class="gspacer"></div>
        <div class="gtitle">${P.games[i]}</div>
        <div class="gplay">${P.play}${PM.chevron(11)}</div>
      </div>`;
  };

  const library = `
    <div class="lib-head">
      <div class="lib-caption">${P.appName.toUpperCase()}</div>
      <div class="lib-title">${P.library}</div>
      <div class="lib-sub">${P.count}</div>
    </div>
    <div class="lib-grid">
      ${PM.order.map((_, i) => card(i, i === 0)).join('')}
    </div>`;

  const gameHead = (title, extra = '') => `
    <div class="game-head">
      <div class="game-title">${title}</div>
      ${extra}
    </div>`;

  const pill = (text, kind = '') => `<span class="turn-pill ${kind}">${text}</span>`;

  const xiangqi = `
    ${gameHead(P.xiangqi.title, pill(P.xiangqi.turn))}
    <div class="xiangqi-wrap">${xiangqiBoard()}</div>
    <div class="game-actions">
      <span class="gbtn">${P.xiangqi.undo}</span>
      <span class="gbtn primary">${P.xiangqi.restart}</span>
    </div>`;

  const snake = `
    ${gameHead(P.snake.title)}
    <div class="score-row">
      <span class="score-chip"><b>${P.snake.score}</b><i>12</i></span>
      <span class="score-chip"><b>${P.snake.best}</b><i>48</i></span>
    </div>
    <div class="snake-wrap"><div class="board-col">
      ${snakeBoard()}
      <div class="dpad">
        <span class="dbtn up">${triangle(0)}</span>
        <span class="dbtn left">${triangle(-90)}</span>
        <span class="dbtn down">${triangle(180)}</span>
        <span class="dbtn right">${triangle(90)}</span>
      </div>
    </div></div>`;

  const hanzi = `
    ${gameHead(P.hanzi.title)}
    <div class="hanzi-card">
      <div class="hanzi-pinyin">${P.hanzi.pinyin}</div>
      <div class="hanzi-grid"><span>${'山'}</span></div>
      <div class="hanzi-meaning">${P.hanzi.meaning}</div>
    </div>
    <div class="game-actions">
      <span class="gbtn">${speaker(18)}</span>
      <span class="gbtn primary">${pencil(18)}</span>
    </div>`;

  const sudoku = `
    ${gameHead(P.sudoku.title, pill('12:34', 'neutral'))}
    <div class="sudoku-wrap"><div class="board-col">
      ${sudokuBoard()}
      <div class="keypad">${[1, 2, 3, 4, 5, 6, 7, 8, 9].map((n) => `<span>${n}</span>`).join('')}</div>
    </div></div>
    <div class="game-actions">
      <span class="gbtn">${pencil(17)}</span>
      <span class="gbtn">${eraser(17)}</span>
      <span class="gbtn primary">${undoIcon(17)}</span>
    </div>`;

  const body = view === 'library'
    ? library
    : view === 'xiangqi' ? xiangqi
    : view === 'snake' ? snake
    : view === 'hanzi' ? hanzi
    : view === 'sudoku' ? sudoku
    : library;

  const trailing = view === 'library' ? PM.gear(22) : PM.grid2(21);

  const settingsOverlay = view === 'settings' ? settingsSheet(P) : '';

  root.innerHTML = `
    <div class="iphone">
      ${statusBar}
      ${navBar(trailing)}
      <div class="p-content">${view === 'settings' ? library : body}</div>
      ${home}
      ${settingsOverlay}
    </div>`;
}

/* ---------- settings sheet ---------- */

function settingsSheet(P) {
  const rows = [0, 1, 4, 9, 10, 15]
    .map((i, idx) => `
      <div class="srow">
        <span class="srow-icon" style="color:${PM.cardColors(i).from}">${PM.icon(PM.order[i], 16)}</span>
        <span class="srow-label">${P.games[i]}</span>
        <span class="toggle ${idx === 5 ? 'off' : 'on'}"><i></i></span>
      </div>`)
    .join('');

  return `
    <div class="sheet-backdrop"></div>
    <div class="sheet">
      <div class="sheet-grabber"></div>
      <div class="sheet-title">${P.settings.title}</div>
      <div class="sheet-section">${P.settings.games}</div>
      <div class="sheet-card">${rows}</div>
      <div class="sheet-section">${P.settings.appearance}</div>
      <div class="sheet-card">
        <div class="srow">
          <span class="srow-label">${P.settings.theme}</span>
          <span class="srow-value">${P.settings.themeName}</span>
          <span class="srow-chev">${PM.chevron(15)}</span>
        </div>
      </div>
      <div class="sheet-card">
        <div class="srow">
          <span class="srow-label">${P.settings.about}</span>
          <span class="srow-value">${P.settings.version}</span>
          <span class="srow-chev">${PM.chevron(15)}</span>
        </div>
      </div>
    </div>`;
}

/* ---------- xiangqi board ---------- */

function xiangqiBoard() {
  const W = 400, pad = 24;
  const step = (W - pad * 2) / 8;
  const river = 26;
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

/* ---------- snake ---------- */

function snakeBoard() {
  const N = 12, cell = 33, W = N * cell;
  const path = [[4, 7], [5, 7], [6, 7], [6, 8], [6, 9], [7, 9], [8, 9], [8, 10], [9, 10], [10, 10]];
  const segs = path.map(([r, c], i) => {
    const head = i === path.length - 1;
    return `<i class="snake-seg ${head ? 'head' : ''}" style="left:${c * cell + 2}px;top:${r * cell + 2}px"></i>`;
  }).join('');
  const food = `<i class="snake-food" style="left:${3 * cell + 2}px;top:${4 * cell + 2}px"></i>`;
  return `<div class="snake" style="width:${W}px;height:${W}px">${segs}${food}</div>`;
}

/* ---------- sudoku ---------- */

function sudokuBoard() {
  const given = [
    [5, 3, 0, 0, 7, 0, 0, 0, 0],
    [6, 0, 0, 1, 9, 5, 0, 0, 0],
    [0, 9, 8, 0, 0, 0, 0, 6, 0],
    [8, 0, 0, 0, 6, 0, 0, 0, 3],
    [4, 0, 0, 8, 0, 3, 0, 0, 1],
    [7, 0, 0, 0, 2, 0, 0, 0, 6],
    [0, 6, 0, 0, 0, 0, 2, 8, 0],
    [0, 0, 0, 4, 1, 9, 0, 0, 5],
    [0, 0, 0, 0, 8, 0, 0, 7, 9],
  ];
  const user = { '4,4': 5, '0,3': 4, '2,6': 1 };
  const sel = [4, 4];
  const cells = [];
  for (let r = 0; r < 9; r += 1) {
    for (let c = 0; c < 9; c += 1) {
      const v = given[r][c] || user[`${r},${c}`] || '';
      const cls = [
        'scell',
        given[r][c] ? 'given' : '',
        user[`${r},${c}`] ? 'user' : '',
        r === sel[0] && c === sel[1] ? 'sel' : '',
        c % 3 === 2 && c !== 8 ? 'br' : '',
        r % 3 === 2 && r !== 8 ? 'bb' : '',
      ].filter(Boolean).join(' ');
      cells.push(`<span class="${cls}">${v}</span>`);
    }
  }
  return `<div class="sudoku">${cells.join('')}</div>`;
}

/* ---------- glyphs ---------- */

function triangle(deg) {
  return `<svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" ` +
    `style="transform:rotate(${deg}deg)"><path d="M12 5l8 14H4z"/></svg>`;
}

function speaker(size) {
  return `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" ` +
    `stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">` +
    `<path d="M4 9.5v5h3.5L13 19V5L7.5 9.5z"/><path d="M16.5 8.5a5 5 0 010 7"/>` +
    `<path d="M19 6a8.5 8.5 0 010 12"/></svg>`;
}

function pencil(size) {
  return `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" ` +
    `stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">` +
    `<path d="M4 20l1-4L16.5 4.5a2.1 2.1 0 013 3L8 19z"/><path d="M14.5 6.5l3 3"/></svg>`;
}

function eraser(size) {
  return `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" ` +
    `stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">` +
    `<path d="M7 20h13"/><path d="M9.5 18L4 12.5a2 2 0 010-2.8l7-7a2 2 0 012.8 0l4.5 4.5a2 2 0 010 2.8L10.8 18z"/></svg>`;
}

function undoIcon(size) {
  return `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" ` +
    `stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">` +
    `<path d="M8 5L3 10l5 5"/><path d="M3 10h10a6 6 0 010 12h-2"/></svg>`;
}
