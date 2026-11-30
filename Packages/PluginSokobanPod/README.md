# PluginSokobanPod

推箱子（Sokoban）仓储搬运解谜插件，供 Toybox（PlayMoment）使用。

## 功能

- 五个关卡，从单箱入门到三箱协同。
- 方向键逐格移动玩家，贴着箱子继续走即可推动；点击相邻格也可移动一步。
- 步数、推动次数与归位进度统计；支持悔棋与重开；全部箱子归位即过关。
- 外观统一使用宿主 `LumiTheme`，适配紧凑 / 常规 / 桌面布局。

## 结构

- `Models/SokobanModels.swift`：格子、方向、关卡地图与推箱规则。
- `ViewModels/SokobanViewModel.swift`：对局状态机与悔棋栈。
- `Views/`：主视图、棋盘、方向键与侧栏。
- 测试内置 BFS 求解器，验证每一关都能在有限步内解出。

## 运行

```bash
swift test --package-path Packages/PluginSokobanPod
swift build --package-path Packages/PluginSokobanPod
```