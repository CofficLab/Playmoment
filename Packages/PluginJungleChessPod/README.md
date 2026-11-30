# PluginJungleChessPod

## 重要规则

- 插件仅实现功能和外部集成；共享能力放在 Provider，装配放在 Factory；禁止依赖 App target、跨 Factory 依赖或创建第二套 Kernel。
- 所有 Provider、工具、命令、视图和设置贡献都必须通过 Kernel 生命周期注册，并保留可撤销句柄；禁用、注销、关闭时完整清理，生命周期操作应可重复执行。
- 异步任务必须可取消并绑定当前 kernel/project/context；发布结果前校验 generation 和当前上下文，防止旧任务覆盖新状态。
- 涉及 UI 时优先使用 LumiUI 组件和 `DesignTokens`（按钮、列表行、卡片、设置行、空/错误/加载状态等）；不要复制通用控件或设计令牌。LumiUI 缺少能力时优先补充共享组件，并说明原因。
- 自定义 UI 仅用于领域交互或品牌视觉；保持深浅色、平台适配、本地化和无障碍。插件自己管理内部滚动，宿主只负责契约要求的外层组合。
- 外观主题由宿主 ThemePack（设置-外观）统一提供，插件内不自建主题系统。
- 包级改动使用 `swift test --package-path Packages/PluginJungleChessPod`（无测试则 `swift build`），并单独报告静态检查、构建/测试和真实运行时/视觉验证；提交前执行 `git diff --check`。

斗兽棋（Jungle Chess）玩法插件：纯本地双人对战，以 JungleChessPodPlugin 注册进内核。

## 包信息

| 项 | 值 |
| --- | --- |
| Swift 工具链 | 6.0 |
| 支持平台 | macOS 15+、iOS 17+ |
| 产品 | `PluginJungleChessPod` |

## 目标

| 目标 | 依赖包 |
| --- | --- |
| `PluginJungleChessPod` | KernelCore, GameActivityKit, LumiUI, ProviderContentView, ProviderToolbar |
| `PluginJungleChessPodTests` | PluginJungleChessPod |

## 规则实现

- 9 行 × 7 列棋盘；双方各 8 子（象狮虎豹狼狗猫鼠）。
- 大吃小、同级不能互吃；鼠可吃象，象不能吃鼠。
- 只有鼠能下水；水陆之间不能互吃。
- 狮、虎可横竖跳河，落点须为陆地；水路中有鼠时被拦截。
- 敌子进入我方陷阱可被任意棋子吃掉；不能进入自己的兽穴，进入对方兽穴即获胜。
- 对方无子或轮走无棋可走时判负。

## 目录结构

```
Sources/PluginJungleChessPod/
├── JungleChessPodPlugin.swift
├── Models/
│   └── JungleChessModels.swift
├── Services/
│   └── JungleChessEngine.swift
├── ViewModels/
│   └── JungleChessViewModel.swift
├── Views/
│   ├── JungleChessMainView.swift
│   ├── JungleChessView.swift
│   ├── JungleChessSettingsPanel.swift
│   └── JungleChessToolbarSettingsButton.swift
```

主界面只保留棋盘与新局/悔棋；子力、棋谱和规则收进设置面板，
macOS 从窗口工具栏右侧的设置入口打开，iOS 从页面头部齿轮按钮打开。