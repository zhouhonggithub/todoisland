import SwiftUI

struct IslandRootView: View {
    @EnvironmentObject var store: TodoStore
    @ObservedObject private var settings = AppSettings.shared

    @State private var isExpanded: Bool = false
    @State private var clipHeight: CGFloat = AppSettings.shared.collapsedHeight
    @State private var clipWidth:  CGFloat = AppSettings.shared.collapsedWidth

    private let lineExtra: CGFloat = 20

    private var collapsedWidth:  CGFloat { settings.collapsedWidth }
    private var collapsedHeight: CGFloat { settings.collapsedHeight }
    private var expandedWidth:   CGFloat { settings.expandedWidth }
    private var expandedHeight:  CGFloat { settings.expandedHeight }

    private var currentWidth:  CGFloat { clipWidth }
    private var currentRadius: CGFloat { clipWidth > collapsedWidth + 1 ? 20 : 12 }

    private var showExpanded: Bool { clipHeight > collapsedHeight + 1 }

    var body: some View {
        ZStack(alignment: .init(horizontal: .center, vertical: .top)) {

            // ── 1. 黑色 Island 主体 ───────────────────────────────────────
            RoundedCornerShape(
                topLeft: 0, topRight: 0,
                bottomLeft: currentRadius, bottomRight: currentRadius
            )
            .fill(Color.black)
            .frame(width: currentWidth, height: clipHeight)

            // ── 2. 顶部弧线 ───────────────────────────────────────────────
            VStack(spacing: 0) {
                ForEach(0..<20) { i in
                    let r = lineExtra / 2
                    let y = CGFloat(19 - i) / 19.0 * r
                    let shrink = r - sqrt(max(0, r * r - y * y))
                    let maxShrink = r
                    let mirroredShrink = maxShrink - shrink
                    let lineWidth = currentWidth + lineExtra - mirroredShrink * 2
                    Color.black
                        .frame(width: lineWidth, height: 0.5)
                }
            }
            .allowsHitTesting(false)

            // ── 3. 展开内容 ───────────────────────────────────────────────
            if showExpanded {
                ExpandedIslandView()
                    .frame(width: expandedWidth, height: expandedHeight)
                    .frame(width: clipWidth, height: clipHeight, alignment: .top)
                    .clipped()
            }

            // ── 4. 收起态内容 ─────────────────────────────────────────────
            CollapsedIslandView()
                .frame(width: collapsedWidth, height: collapsedHeight)
                .opacity(showExpanded ? 0 : 1)
                .zIndex(10)
                .allowsHitTesting(!showExpanded)
        }
        .fixedSize()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onHover { hovering in
            if hovering && !isExpanded { expand() }
            else if !hovering && isExpanded {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    if isExpanded { collapse() }
                }
            }
        }
        .onTapGesture { isExpanded ? collapse() : expand() }
        .onChange(of: settings.collapsedWidth) { _ in if !isExpanded { syncWindowCollapsed() } }
        .onChange(of: settings.expandedWidth)  { _ in if  isExpanded { syncWindowExpanded()  } }
        .onChange(of: settings.expandedHeight) { _ in if  isExpanded { syncWindowExpanded()  } }
    }

    // MARK: - Expand / Collapse

    private func expand() {
        isExpanded = true
        clipWidth = expandedWidth
        postSizeChange(CGSize(width: expandedWidth, height: expandedHeight))
        withAnimation(.easeOut(duration: 0.32)) {
            clipHeight = expandedHeight
        }
    }

    private func collapse() {
        isExpanded = false
        withAnimation(.easeOut(duration: 0.32)) {
            clipWidth  = collapsedWidth
            clipHeight = collapsedHeight
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            self.postSizeChange(CGSize(width: self.collapsedWidth, height: self.collapsedHeight))
        }
    }

    private func syncWindowCollapsed() {
        clipWidth  = collapsedWidth
        clipHeight = collapsedHeight
        postSizeChange(CGSize(width: collapsedWidth, height: collapsedHeight))
    }

    private func syncWindowExpanded() {
        clipWidth  = expandedWidth
        clipHeight = expandedHeight
        postSizeChange(CGSize(width: expandedWidth, height: expandedHeight))
    }

    private func postSizeChange(_ size: CGSize) {
        NotificationCenter.default.post(
            name: .islandSizeChanged,
            object: nil,
            userInfo: ["size": size]
        )
    }
}

extension Notification.Name {
    static let islandSizeChanged = Notification.Name("islandSizeChanged")
}

#Preview {
    ZStack(alignment: .top) {
        LinearGradient(
            colors: [Color(red: 0.55, green: 0.45, blue: 0.35),
                     Color(red: 0.80, green: 0.60, blue: 0.40)],
            startPoint: .top, endPoint: .bottom
        )
        let store = TodoStore()
        IslandRootView()
            .environmentObject(store)
    }
    .frame(width: 600, height: 350)
}
