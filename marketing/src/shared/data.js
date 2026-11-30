/* PlayMoment marketing — shared catalog, icons and per-language copy.
   Game order mirrors ToyboxManifest.GameCatalog (same card hues). */

const PM = (() => {
  const order = [
    'gomoku', 'xiangqi', 'chess', 'jungle',
    'sudoku', 'klotski', 'sokoban', 'link',
    'dotmine', 'snake', 'hanzi', 'emotion',
    'guess', 'spot', 'plant', 'hulu',
  ];

  const icons = {
    gomoku: [1.8,
      '<circle cx="5" cy="5" r="2"/><circle cx="12" cy="5" r="2"/><circle cx="19" cy="5" r="2"/>' +
      '<circle cx="5" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="19" cy="12" r="2"/>' +
      '<circle cx="5" cy="19" r="2"/><circle cx="12" cy="19" r="2"/><circle cx="19" cy="19" r="2"/>'],
    xiangqi: [1.6,
      '<rect x="3" y="5.5" width="18" height="13" rx="1.5"/>' +
      '<rect x="3" y="5.5" width="4.5" height="3.25" fill="currentColor" stroke="none"/>' +
      '<rect x="12" y="5.5" width="4.5" height="3.25" fill="currentColor" stroke="none"/>' +
      '<rect x="7.5" y="8.75" width="4.5" height="3.25" fill="currentColor" stroke="none"/>' +
      '<rect x="16.5" y="8.75" width="4.5" height="3.25" fill="currentColor" stroke="none"/>' +
      '<rect x="3" y="12" width="4.5" height="3.25" fill="currentColor" stroke="none"/>' +
      '<rect x="12" y="12" width="4.5" height="3.25" fill="currentColor" stroke="none"/>' +
      '<rect x="7.5" y="15.25" width="4.5" height="3.25" fill="currentColor" stroke="none"/>' +
      '<rect x="16.5" y="15.25" width="4.5" height="3.25" fill="currentColor" stroke="none"/>'],
    chess: [1.7,
      '<path d="M4.5 18.5h15"/><path d="M5.5 15.5l-1-8.5 4.6 3.2L12 4.5l2.9 5.7 4.6-3.2-1 8.5z"/>'],
    jungle: [1.6,
      '<ellipse cx="12" cy="15.2" rx="4" ry="3.4"/>' +
      '<ellipse cx="6.8" cy="9.6" rx="1.7" ry="2"/><ellipse cx="10.4" cy="6.9" rx="1.7" ry="2"/>' +
      '<ellipse cx="13.6" cy="6.9" rx="1.7" ry="2"/><ellipse cx="17.2" cy="9.6" rx="1.7" ry="2"/>'],
    sudoku: [1.7,
      '<rect x="3" y="3" width="18" height="18" rx="2"/><path d="M9 3v18M15 3v18M3 9h18M3 15h18"/>'],
    klotski: [1.7,
      '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M12 4v16M3 12.5h18"/>'],
    sokoban: [1.7,
      '<path d="M12 3l8 4.4v9.2L12 21l-8-4.4V7.4z"/><path d="M12 3v9"/><path d="M4 7.4l8 4.6 8-4.6"/>'],
    link: [1.9,
      '<path d="M10.2 13.8a4 4 0 005.6 0l3.4-3.4a4 4 0 10-5.6-5.6l-1.7 1.7"/>' +
      '<path d="M13.8 10.2a4 4 0 00-5.6 0l-3.4 3.4a4 4 0 105.6 5.6l1.7-1.7"/>'],
    dotmine: [1.5,
      '<path d="M11 3l1.9 5.1L18 10l-5.1 1.9L11 17l-1.9-5.1L4 10l5.1-1.9z"/>' +
      '<path d="M18.5 4.5l.7 1.8 1.8.7-1.8.7-.7 1.8-.7-1.8-1.8-.7 1.8-.7z"/>'],
    snake: [1.6,
      '<rect x="2" y="8" width="20" height="10.5" rx="5"/>' +
      '<path d="M8 13.2h-2.4M6.8 11.8v2.8"/>' +
      '<circle cx="15.6" cy="12" r="1.1"/><circle cx="18.2" cy="14.4" r="1.1"/>'],
    hanzi: [0,
      '<text x="12" y="18" text-anchor="middle" font-size="16" font-weight="600" ' +
      'fill="currentColor" stroke="none" font-family="-apple-system, \'PingFang SC\', sans-serif">字</text>'],
    emotion: [1.6,
      '<circle cx="12" cy="12" r="9"/><path d="M8.4 14.4a4.4 4.4 0 007.2 0"/>' +
      '<circle cx="9" cy="9.8" r="0.9" fill="currentColor" stroke="none"/>' +
      '<circle cx="15" cy="9.8" r="0.9" fill="currentColor" stroke="none"/>'],
    guess: [1.6,
      '<path d="M12 3a9 9 0 100 18h1.3a2.6 2.6 0 002-4.2 2.6 2.6 0 012.1-4.1h1.2A2.6 2.6 0 0021 10 9 9 0 0012 3z"/>' +
      '<circle cx="8" cy="9" r="0.9" fill="currentColor" stroke="none"/>' +
      '<circle cx="12" cy="7" r="0.9" fill="currentColor" stroke="none"/>' +
      '<circle cx="16" cy="9" r="0.9" fill="currentColor" stroke="none"/>'],
    spot: [1.8,
      '<circle cx="10.5" cy="10.5" r="6.5"/><path d="M15.4 15.4L21 21"/>'],
    plant: [1.7,
      '<path d="M5 19C5 12 10 5.5 20 4.5c0 10-6 14.5-13 14.5z"/><path d="M5 19c3-4 6.5-6.5 10.5-8.5"/>'],
    hulu: [1.6,
      '<rect x="3" y="9" width="7" height="12" rx="1.2"/><rect x="12" y="4" width="9" height="17" rx="1.2"/>' +
      '<path d="M5.5 12h2M5.5 15h2M5.5 18h2M14.8 8h3.4M14.8 11.5h3.4M14.8 15h3.4M14.8 18.5h3.4"/>'],
  };

  function icon(name, size) {
    const [w, body] = icons[name];
    const stroke = w
      ? `fill="none" stroke="currentColor" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"`
      : '';
    return `<svg width="${size}" height="${size}" viewBox="0 0 24 24" ${stroke}>${body}</svg>`;
  }

  const chevron = (size) =>
    `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" ` +
    `stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M9 5l7 7-7 7"/></svg>`;

  const gear = (size) =>
    `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" ` +
    `stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">` +
    `<circle cx="12" cy="12" r="3.2"/>` +
    `<path d="M19.4 15a1.7 1.7 0 00.3 1.9l.1.1a2 2 0 11-2.9 2.9l-.1-.1a1.7 1.7 0 00-1.9-.3 1.7 1.7 0 00-1 1.5V21a2 2 0 11-4 0v-.1a1.7 1.7 0 00-1.1-1.5 1.7 1.7 0 00-1.9.3l-.1.1a2 2 0 11-2.9-2.9l.1-.1a1.7 1.7 0 00.3-1.9 1.7 1.7 0 00-1.5-1H3a2 2 0 110-4h.1a1.7 1.7 0 001.5-1.1 1.7 1.7 0 00-.3-1.9l-.1-.1a2 2 0 112.9-2.9l.1.1a1.7 1.7 0 001.9.3H9a1.7 1.7 0 001-1.5V3a2 2 0 114 0v.1a1.7 1.7 0 001 1.5 1.7 1.7 0 001.9-.3l.1-.1a2 2 0 112.9 2.9l-.1.1a1.7 1.7 0 00-.3 1.9V9a1.7 1.7 0 001.5 1H21a2 2 0 110 4h-.1a1.7 1.7 0 00-1.5 1z"/>` +
    `</svg>`;

  const grid2 = (size) =>
    `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" ` +
    `stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">` +
    `<rect x="3.5" y="3.5" width="7" height="7" rx="1.6"/><rect x="13.5" y="3.5" width="7" height="7" rx="1.6"/>` +
    `<rect x="3.5" y="13.5" width="7" height="7" rx="1.6"/><rect x="13.5" y="13.5" width="7" height="7" rx="1.6"/></svg>`;

  /* SwiftUI Color(hue:saturation:brightness:) → CSS rgb. */
  function hsb(h, s, v) {
    h = ((h % 1) + 1) % 1;
    const i = Math.floor(h * 6);
    const f = h * 6 - i;
    const p = v * (1 - s);
    const q = v * (1 - f * s);
    const t = v * (1 - (1 - f) * s);
    const table = [[v, t, p], [q, v, p], [p, v, t], [p, q, v], [t, p, v], [v, p, q]];
    const [r, g, b] = table[i % 6];
    return `rgb(${Math.round(r * 255)},${Math.round(g * 255)},${Math.round(b * 255)})`;
  }

  function hueFor(index) {
    return (0.58 + index * 0.6180339887) % 1;
  }

  function cardColors(index) {
    const h = hueFor(index);
    return {
      from: hsb(h, 0.62, 0.78),
      to: hsb(h + 0.055, 0.82, 0.52),
      glow: hsb(h, 0.7, 0.4),
    };
  }

  const langs = {
    en: {
      appName: 'PlayMoment',
      tag: '16 Games',
      library: 'Game Library',
      count: '16 games, one tap to play',
      play: 'Play',
      lastPlayed: 'Last played',
      games: ['Gomoku', 'Chinese Chess', 'Chess', 'Jungle Chess', 'Sudoku', 'Klotski',
        'Sokoban', 'Link Up', 'Bubble Mine', 'Snake', 'Hanzi', 'Emotion Match',
        'Shapes & Colors', 'Spot the Difference', 'Plant Defense', 'Hulu Planet'],
      xiangqi: { title: 'Chinese Chess', turn: 'Red to move', undo: 'Undo', restart: 'Restart' },
      snake: { title: 'Snake', score: 'Score', best: 'Best' },
      hanzi: { title: 'Hanzi', pinyin: 'shān', meaning: 'Mountain' },
      sudoku: { title: 'Sudoku' },
      settings: {
        title: 'Settings', games: 'Games', appearance: 'Appearance',
        theme: 'Theme', themeName: 'Midnight', about: 'About', version: 'Version 2.0.0',
      },
    },
    hans: {
      appName: '玩一刻',
      tag: '16 款游戏',
      library: '游戏库',
      count: '16 款游戏，点开即玩',
      play: '开始',
      lastPlayed: '最近玩过',
      games: ['五子棋', '彩豆中国象棋', '国际象棋', '斗兽棋', '数独', '华容道',
        '推箱子', '经典连连看', '泡泡矿场', '贪吃蛇', '汉字识字', '情绪配对',
        '猜图形颜色', '找不同', '植物保卫战', '葫芦星球'],
      xiangqi: { title: '彩豆中国象棋', turn: '红方走棋', undo: '悔棋', restart: '重新开始' },
      snake: { title: '贪吃蛇', score: '得分', best: '最高' },
      hanzi: { title: '汉字识字', pinyin: 'shān', meaning: '山' },
      sudoku: { title: '数独' },
      settings: {
        title: '设置', games: '游戏', appearance: '外观',
        theme: '主题', themeName: '午夜', about: '关于', version: '版本 2.0.0',
      },
    },
    hant: {
      appName: 'PlayMoment',
      tag: '16 款遊戲',
      library: '遊戲庫',
      count: '16 款遊戲，一鍵暢玩',
      play: '玩',
      lastPlayed: '最後玩過',
      games: ['五子棋', '彩豆中國象棋', '國際象棋', '鬥獸棋', '數獨', '華容道',
        '推箱子', '經典連連看', '泡泡礦場', '貪吃蛇', '漢字識字', '情緒配對',
        '猜圖形顏色', '找不同', '植物保衛戰', '葫蘆星球'],
      xiangqi: { title: '彩豆中國象棋', turn: '紅方走棋', undo: '悔棋', restart: '重新開始' },
      snake: { title: '貪吃蛇', score: '得分', best: '最高' },
      hanzi: { title: '漢字識字', pinyin: 'shān', meaning: '山' },
      sudoku: { title: '數獨' },
      settings: {
        title: '設定', games: '遊戲', appearance: '外觀',
        theme: '主題', themeName: '午夜', about: '關於', version: '版本 2.0.0',
      },
    },
    ja: {
      appName: 'PlayMoment',
      tag: '16 ゲーム',
      library: 'ゲームライブラリ',
      count: '16 本のゲーム、ワンタップでプレイ',
      play: 'プレイ',
      lastPlayed: '最後にプレイ',
      games: ['五目並べ', '中国将棋', 'チェス', '動物将棋', '数独', 'クロツキ',
        '倉庫番', '連連看', 'バブル鉱山', 'スネーク', '漢字学習', '感情合わせ',
        '図形と色当て', '間違い探し', '植物防衛戦', 'ひょうたん星'],
      xiangqi: { title: '中国将棋', turn: '赤の番', undo: '待った', restart: 'やり直す' },
      snake: { title: 'スネーク', score: 'スコア', best: 'ベスト' },
      hanzi: { title: '漢字学習', pinyin: 'shān', meaning: 'やま' },
      sudoku: { title: '数独' },
      settings: {
        title: '設定', games: 'ゲーム', appearance: '外観',
        theme: 'テーマ', themeName: 'ミッドナイト', about: 'このアプリについて', version: 'バージョン 2.0.0',
      },
    },
    ko: {
      appName: 'PlayMoment',
      tag: '게임 16종',
      library: '게임 라이브러리',
      count: '게임 16종, 한 번에 플레이',
      play: '플레이',
      lastPlayed: '마지막 플레이',
      games: ['오목', '중국 장기', '체스', '동물 장기', '스도쿠', '화용도',
        '소코반', '연련간', '버블 광산', '스네이크', '한자 학습', '감정 짝 맞추기',
        '도형·색깔 맞히기', '틀린 그림 찾기', '식물 방어전', '호리병 행성'],
      xiangqi: { title: '중국 장기', turn: '레드 차례', undo: '무르기', restart: '다시 시작' },
      snake: { title: '스네이크', score: '점수', best: '최고' },
      hanzi: { title: '한자 학습', pinyin: 'shān', meaning: '산' },
      sudoku: { title: '스도쿠' },
      settings: {
        title: '설정', games: '게임', appearance: '화면',
        theme: '테마', themeName: '미드나잇', about: '정보', version: '버전 2.0.0',
      },
    },
    es: {
      appName: 'PlayMoment',
      tag: '16 juegos',
      library: 'Biblioteca de juegos',
      count: '16 juegos, un toque para jugar',
      play: 'Jugar',
      lastPlayed: 'Última partida',
      games: ['Gomoku', 'Ajedrez chino', 'Ajedrez', 'Ajedrez de la selva', 'Sudoku', 'Klotski',
        'Sokoban', 'Conecta parejas', 'Mina de burbujas', 'Snake', 'Caracteres', 'Emociones',
        'Formas y colores', 'Diferencias', 'Defensa vegetal', 'Planeta Hulu'],
      xiangqi: { title: 'Ajedrez chino', turn: 'Mueven las rojas', undo: 'Deshacer', restart: 'Reiniciar' },
      snake: { title: 'Snake', score: 'Puntos', best: 'Récord' },
      hanzi: { title: 'Caracteres', pinyin: 'shān', meaning: 'Montaña' },
      sudoku: { title: 'Sudoku' },
      settings: {
        title: 'Ajustes', games: 'Juegos', appearance: 'Apariencia',
        theme: 'Tema', themeName: 'Medianoche', about: 'Acerca de', version: 'Versión 2.0.0',
      },
    },
    fr: {
      appName: 'PlayMoment',
      tag: '16 jeux',
      library: 'Bibliothèque de jeux',
      count: '16 jeux, un geste pour jouer',
      play: 'Jouer',
      lastPlayed: 'Dernière partie',
      games: ['Gomoku', 'Échecs chinois', 'Échecs', 'Échecs de la jungle', 'Sudoku', 'Klotski',
        'Sokoban', 'Lianliankan', 'Mine à bulles', 'Snake', 'Caractères', 'Émotions',
        'Formes et couleurs', 'Cherche l\'intrus', 'Défense des plantes', 'Planète Hulu'],
      xiangqi: { title: 'Échecs chinois', turn: 'Aux rouges', undo: 'Annuler', restart: 'Recommencer' },
      snake: { title: 'Snake', score: 'Score', best: 'Record' },
      hanzi: { title: 'Caractères', pinyin: 'shān', meaning: 'Montagne' },
      sudoku: { title: 'Sudoku' },
      settings: {
        title: 'Réglages', games: 'Jeux', appearance: 'Apparence',
        theme: 'Thème', themeName: 'Minuit', about: 'À propos', version: 'Version 2.0.0',
      },
    },
    de: {
      appName: 'PlayMoment',
      tag: '16 Spiele',
      library: 'Spielebibliothek',
      count: '16 Spiele, ein Tipp zum Spielen',
      play: 'Spielen',
      lastPlayed: 'Zuletzt gespielt',
      games: ['Gomoku', 'Chinesisches Schach', 'Schach', 'Dschungelschach', 'Sudoku', 'Klotski',
        'Sokoban', 'Verbinden', 'Seifenblasen-Mine', 'Snake', 'Schriftzeichen', 'Emotionen',
        'Formen & Farben', 'Fehlersuche', 'Pflanzenverteidigung', 'Hulu-Planet'],
      xiangqi: { title: 'Chinesisches Schach', turn: 'Rot ist am Zug', undo: 'Zurücknehmen', restart: 'Neu starten' },
      snake: { title: 'Snake', score: 'Punkte', best: 'Bestwert' },
      hanzi: { title: 'Schriftzeichen', pinyin: 'shān', meaning: 'Berg' },
      sudoku: { title: 'Sudoku' },
      settings: {
        title: 'Einstellungen', games: 'Spiele', appearance: 'Darstellung',
        theme: 'Thema', themeName: 'Mitternacht', about: 'Über', version: 'Version 2.0.0',
      },
    },
  };

  return { order, icon, chevron, gear, grid2, hsb, hueFor, cardColors, langs };
})();
