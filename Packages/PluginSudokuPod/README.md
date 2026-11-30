# PluginSudokuPod

数独（Sudoku）游戏插件，供 Toybox（PlayMoment）使用。

## 功能

- 9×9 数独，三档难度：简单 / 中等 / 困难。
- 每次开局随机生成 **唯一解** 题目。
- 点选空格后用数字键盘填数，支持擦除与悔棋。
- 同行 / 同列 / 同宫数字重复会以红色标记冲突。
- 填满且无冲突自动判定完成。

## 结构

- `Models/SudokuModels.swift`：难度、题目模型与棋盘规则（行 / 列 / 宫、冲突检测）。
- `Services/SudokuGenerator.swift`：位掩码 + MRV 回溯求解器；随机变换基准盘得到终盘，再挖空并保持唯一解。
- `ViewModels/SudokuViewModel.swift`：对局状态机（选择、填数、擦除、悔棋、新局）。
- `Views/`：主视图、棋盘、键盘、侧栏，外观统一使用宿主 `LumiTheme`。

## 运行

```bash
swift test --package-path Packages/PluginSudokuPod
swift build --package-path Packages/PluginSudokuPod
```