# PlayMoment · 玩一刻

![PlayMoment — sixteen little games inside one calm app](docs/readme-preview-en.webp)

> A cross-platform game collection: 16 mini-games in one app, each a self-contained
> Lumi plugin. macOS uses the Lumi ActivityBar workbench (one entry per game);
> iOS uses an arcade-style game library (card grid → push into a game).
>
> 跨平台游戏合集：16 个小游戏装进一个 App，每个游戏都是独立的 Lumi 插件。
> macOS 采用 Lumi 同款 ActivityBar 工作台（一个游戏一个入口）；iOS 采用街机式
> 游戏库（卡片网格 → 推入游戏）。同一批入口驱动两端。

## Games · 游戏

| # | Game | 名称 | Plugin |
|---|------|------|--------|
| 1 | Gomoku | 五子棋 | `PluginGomoku` |
| 2 | Xiangqi | 彩豆中国象棋 | `PluginXiangqiPod` |
| 3 | Chess | 国际象棋 | `PluginChessPod` |
| 4 | Jungle Chess | 斗兽棋 | `PluginJungleChessPod` |
| 5 | Sudoku | 数独 | `PluginSudokuPod` |
| 6 | Klotski | 华容道 | `PluginKlotskiPod` |
| 7 | Sokoban | 推箱子 | `PluginSokobanPod` |
| 8 | Link | 经典连连看 | `PluginLinkPod` |
| 9 | Dot Mine | 泡泡矿场 | `PluginDotMine` |
| 10 | Snake | 贪吃蛇 | `PluginSnakeKidsPod` |
| 11 | HanZi | 汉字识字 | `PluginHanZiPod` |
| 12 | Emotion Match | 情绪配对 | `PluginEmotionMatch` |
| 13 | Guess Shape & Color | 猜图形颜色 | `PluginGuessShapeColorPod` |
| 14 | Spot the Difference | 找不同 | `PluginSpotDifferencePod` |
| 15 | Plant Defense | 植物保卫战 | `PluginPlantDefensePod` |
| 16 | Hulu Planet | 葫芦星球 | `PluginHuluPlanetPod` |

Every game is assembled with `.enabledByDefault` and an `activityEntry`, so users can
enable/disable it in Plugin Management; the ActivityBar entry hides/restores with the
plugin lifecycle. 每个游戏都可被用户启停，入口随插件生命周期自动隐藏 / 恢复。

## Platforms

| Platform | Minimum Version |
|----------|-----------------|
| macOS | 15.5+ |
| iOS / iPadOS | 17.0+ |

## Architecture

Toybox is built on the [LumiFactory](https://github.com/lumi-softworks/LumiFactory)
assembly framework (Kernel / Provider / Plugin):

- **`ToyboxApp/ToyboxManifest.swift`** — the composition root: a `HostManifest`
  declaring brand identity, the game catalog (`GameCatalog`), plugin assembly,
  storage/theme compatibility, and platform shell factories.
- **`ToyboxApp/ToyboxApp.swift`** (`@main`) — platform dispatch only.
- **`ToyboxApp/ToyboxAssembly`** — host-level singleton holding the one
  `KernelBootstrapper` shared by the main and settings windows.
- **`ToyboxApp/Shell/ToyboxMobileShell.swift`** — the iOS game-library shell.

### Local packages (`Packages/`)

| Package | Role |
|---------|------|
| `GameActivityKit` | Shared activity-entry assembly: injects a game view into the workbench content area on entry activation (`nil → set` + `.id` forced replacement). |
| `GameLogKit` | Lightweight logging/threading protocols shared by the game plugins. |
| `Plugin*Pod` / `Plugin*` (×16) | One self-contained SuperPlugin per game. |

### Remote dependencies

All Lumi infrastructure is consumed as remote Swift packages:

| Package | Version | Purpose |
|---------|---------|---------|
| LumiFactory | 1.7.2 | Assembly engine (HostManifest / KernelBootstrapper) |
| LumiKernel | 1.1.1 | KernelCore container |
| LumiUI | 1.18.1 | Shared UI + theming |
| LumiProviders | 1.26.0 | ActivityBar / RootView / Theme / Toast / Toolbar / Uninstall providers |
| LumiSettings | 1.1.2 | SettingView provider |
| LumiPluginActivityBar | 1.0.5 | ActivityBar implementation |
| LumiPluginRootView | 1.3.2 | WorkbenchRootView |
| LumiPluginSettingView | 1.0.4 | Settings shell |
| LumiPluginSettingGeneral | 1.3.0 | General settings entry |
| LumiPluginThemePack | 1.2.2 | Theme pack |
| LumiPluginPluginManager | 1.7.1 | Plugin management |
| LumiPluginAbout | 3.0.4 | About panel |
| LumiPluginToast | 1.2.4 | Toast overlay |

## Build

```bash
xcodebuild -project PlayMoment.xcodeproj -scheme Toybox \
  -configuration Debug -destination "generic/platform=macOS" build
```

Open `PlayMoment.xcodeproj` in Xcode and run the **Toybox** scheme.
Signing works out of the box only if you provide your own team in
`Config/Local.xcconfig` (see `Config/Base.xcconfig`); CI builds use
`CODE_SIGNING_ALLOWED=NO`.

## License

PlayMoment is licensed under the GNU General Public License v3.0.
See [LICENSE](LICENSE) for the full text.