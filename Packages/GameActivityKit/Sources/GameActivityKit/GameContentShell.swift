import SwiftUI

/// 游戏内容保护壳：iOS 约束为屏宽并纵向滚动，macOS 保留双向溢出滚动。
///
/// `scrollsContent` 为 false 时（棋盘游戏自管滚动与触控）iOS 直接在屏宽容器
/// 内渲染内容，不再包纵向 ScrollView。
struct GameContentShell<Content: View>: View {
    let content: Content
    var scrollsContent: Bool = true

    #if !os(iOS)
    @State private var measuredSize: CGSize = .zero
    #endif

    var body: some View {
        #if os(iOS)
        GeometryReader { proxy in
            if scrollsContent {
                ScrollView(.vertical) {
                    content
                        .frame(width: proxy.size.width)
                        .frame(minHeight: proxy.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
            } else {
                content
                    .frame(width: proxy.size.width)
                    .frame(minHeight: proxy.size.height)
            }
        }
        #else
        GeometryReader { proxy in
            ScrollView([.horizontal, .vertical]) {
                content
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(key: ContentSizeKey.self, value: geo.size)
                        }
                    )
                    .frame(width: max(proxy.size.width, measuredSize.width))
                    .frame(minHeight: proxy.size.height)
                    .frame(height: measuredSize.height > proxy.size.height ? measuredSize.height : nil)
            }
        }
        .onPreferenceChange(ContentSizeKey.self) { size in
            measuredSize = size
        }
        #endif
    }
}

#if !os(iOS)
private struct ContentSizeKey: PreferenceKey {
    static var defaultValue: CGSize { .zero }
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        let next = nextValue()
        value = CGSize(width: max(value.width, next.width), height: max(value.height, next.height))
    }
}
#endif