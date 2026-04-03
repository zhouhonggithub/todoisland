import AppKit
import SwiftUI

class IslandWindow: NSPanel {

    override init(
        contentRect: NSRect,
        styleMask style: NSWindow.StyleMask,
        backing backingStoreType: NSWindow.BackingStoreType,
        defer flag: Bool
    ) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        setup()
    }

    private func setup() {
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.statusWindow)) + 1)
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isMovable = false
        ignoresMouseEvents = false
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    // 阻止 NSHostingView 的 intrinsic size 反向驱动窗口大小
    override func setContentSize(_ aSize: NSSize) {
        // 只允许初始化时设置，之后由 AppDelegate setFrame 控制
        guard !isVisible else { return }
        super.setContentSize(aSize)
    }
}

// NSHostingView 子类，禁用自动尺寸调整，让窗口 frame 完全由 AppDelegate 控制
class IslandHostingView<Content: View>: NSHostingView<Content> {
    override var intrinsicContentSize: NSSize { .zero }
    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
    }
    override func layout() {
        super.layout()
    }
}
