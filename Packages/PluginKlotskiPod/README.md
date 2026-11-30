# PluginKlotskiPod

华容道（Klotski）滑块解谜插件，供 Toybox（PlayMoment）使用。

## 功能

- 4×5 棋盘，经典三关：横刀立马 / 指挥若定 / 将拥曹营。
- 点选棋子后用方向键移动，也可按住棋子拖动；棋子不能旋转或重叠。
- 步数统计、悔棋与重开；曹操到达底部出口即获胜。
- 外观统一使用宿主 `LumiTheme`，适配紧凑/常规/桌面布局。

## 结构

- `Models/KlotskiModels.swift`：棋子、关卡、方向与棋盘移动规则。
- `ViewModels/KlotskiViewModel.swift`：对局状态机。
- `Views/`：主视图、棋盘、方向键与侧栏。
- 测试内置 BFS 求解器，验证每一关都能在有限步内解出。

## 运行

```bash
swift test --package-path Packages/PluginKlotskiPod
swift build --package-path Packages/PluginKlotskiPod
```