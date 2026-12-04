# 营销素材

## README 插图

README 顶部的横幅同样用 HTML/CSS 复刻界面，再由无头 Chrome 截图：

- `src/readme/en.html`、`src/readme/zh.html` — 两种语言的页面（左侧文案，右侧 macOS 工作台窗口 + 悬浮的 iOS 游戏库）
- `src/shared/readme.css` — 横幅版式；窗口界面复用 `src/shared/mac.js`，手机界面复用 `src/shared/ios.js`
- `ReadmeImages/render.sh` — 渲染脚本，输出到仓库的 `docs/`：

| 文件 | 用于 |
| --- | --- |
| `docs/readme-preview-en.webp` | [README.md](../README.md) 顶部横幅 |
| `docs/readme-preview-zh.webp` | 中文版，可按需用于 README 或其他渠道 |

页面按 1400 × 700 的 CSS 画布排版，渲染时以 2 倍缩放截图为 2800 × 1400 的 PNG，再转码为 WebP（`cwebp -q 90`，缺失时回退 `sips`）。

```sh
cd marketing/ReadmeImages
./render.sh
```

依赖 Google Chrome。

## App Store 截图

海报源文件位于 `src/`（静态 HTML/CSS 复刻真实界面），`AppStoreScreenshots/render.sh` 用无头 Chrome 将其截图为 App Store 宣传图。双端各 6 张，支持英文、简体中文、繁体中文、日文、韩文、西班牙文、德文、法文八种语言。

**iPhone / iPad**（街机式游戏库）：

1. `01-library` 游戏库（卡片网格）
2. `02-xiangqi` 彩豆中国象棋
3. `03-snake` 贪吃蛇
4. `04-hanzi` 汉字识字
5. `05-sudoku` 数独
6. `06-settings` 设置（游戏启停）

**Mac**（Lumi ActivityBar 工作台）：

1. `01-gomoku` 五子棋（16 个游戏入口的侧栏）
2. `02-xiangqi` 彩豆中国象棋
3. `03-sudoku` 数独
4. `04-hanzi` 汉字识字
5. `05-snake` 贪吃蛇
6. `06-settings` 设置（游戏启停）

### 输出目录与尺寸

| 目录 | 平台 | 尺寸 | App Store Connect 槽位 |
| --- | --- | --- | --- |
| `ios-<lang>/` | iPhone 6.9" | 1320 × 2868 | iPhone（6.9"/6.5" 可复用） |
| `mac-<lang>/` | Mac | 2880 × 1800 | Mac（16:10） |

`<lang>` 为 `en`、`hans`、`hant`、`ja`、`ko`、`es`、`fr`、`de` 之一。页面分别按 440 × 956（3 倍）与 1440 × 900（2 倍）的 CSS 画布排版。输出目录已加入 `.gitignore`，需要时本地渲染。

### 渲染

```sh
cd marketing/AppStoreScreenshots
./render.sh
```

依赖 Google Chrome。

### 源文件（`src/`）

- `src/<lang>/ios/` — iOS 海报页面
- `src/<lang>/mac/` — macOS 海报页面
- `src/shared/data.js` — 16 个游戏的目录（顺序与 `ToyboxManifest.GameCatalog` 一致）、SF Symbols 风格的图标与八种语言的界面文案（`PM.langs`）
- `src/shared/ios.js` — iOS 界面模拟器：游戏库、象棋、贪吃蛇、汉字识字、数独、设置 sheet
- `src/shared/mac.js` — macOS 界面模拟器：ActivityBar 工作台与五子棋、象棋、数独、汉字识字、贪吃蛇、设置
- `src/shared/poster.css` — 竖版海报（Mac）版式
- `src/shared/ios.css` — iOS 手机壳与游戏库版式
- `src/shared/boards.css` — 棋盘、卡片、开关等两端共用的界面零件
- `src/assets/playmoment-icon.png` — 应用图标（品牌行）

卡片配色由 `data.js` 按黄金角散布色相计算，与 `ToyboxMobileShell.hue(forIndex:)` 保持一致。新增一张海报：在各语言的 `src/<lang>/<platform>/` 下添加同名 HTML，并把文件名加进 `render.sh` 对应的 `posters` 数组。

## App Store 元数据

`AppStoreMetadata/` 存放各语言的商店文案（名称、副标题、关键词、宣传文本、描述），八种语言各一份：[zh-Hans.md](AppStoreMetadata/zh-Hans.md)、[zh-Hant.md](AppStoreMetadata/zh-Hant.md)、[ja.md](AppStoreMetadata/ja.md)、[en.md](AppStoreMetadata/en.md)、[es.md](AppStoreMetadata/es.md)、[de.md](AppStoreMetadata/de.md)、[fr.md](AppStoreMetadata/fr.md)、[ko.md](AppStoreMetadata/ko.md)。

其中英文与中文的关键词同时维护在 `docs/metadata/keywords-en.txt` 与 `docs/metadata/keywords-zh.txt`，由 CI 的 `scripts/check-metadata.py` 校验长度与分隔符（关键词字段上限 100 字符，逗号后不能带空格）。
