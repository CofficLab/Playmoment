import LumiUI
import SwiftUI

/// Xiangqi 棋盘面板样式（本地实现，替代已移除的嵌入版 `lumiPanel`）。
/// 面板配色来自共享主题，棋盘画风由 `XiangqiConfiguredTheme` 固定。
struct XiangqiPanelModifier: ViewModifier {
    let cornerRadius: CGFloat
    @LumiTheme private var appTheme

    public func body(content: Content) -> some View {
        let theme = XiangqiConfiguredTheme(appTheme: appTheme)
        content
            .background(theme.panelBackground, in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(theme.panelBorder)
            }
            .shadow(color: theme.panelShadow, radius: 20, y: 10)
    }
}

extension View {
    func xiangqiPanel(cornerRadius: CGFloat = 8) -> some View {
        modifier(XiangqiPanelModifier(cornerRadius: cornerRadius))
    }
}
