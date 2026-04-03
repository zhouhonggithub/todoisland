import AppKit
import SwiftUI
import Combine

class AppDelegate: NSObject, NSApplicationDelegate {

    private var islandWindow: IslandWindow?
    private var settingsWindow: NSWindow?
    private var store = TodoStore()
    private var settingsCancellables = Set<AnyCancellable>()

    // 启动时缓存 notch，避免启动阶段屏幕未就绪导致计算错误
    private var cachedNotch: NotchGeometry.NotchFrame?
    private var notch: NotchGeometry.NotchFrame {
        cachedNotch ?? NotchGeometry.notchFrame()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        // 先缓存 notch，再创建窗口
        cachedNotch = NotchGeometry.notchFrame()
        setupIslandWindow()
        observeSizeChanges()
        observeDisplayChanges()
        observeSettingsChanges()
        observeOpenSettings()
    }

    // MARK: - Island Window

    private func setupIslandWindow() {
        let settings = AppSettings.shared
        let frame = collapsedFrame(notch: notch, settings: settings)

        let window = IslandWindow(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        let hosting = IslandHostingView(
            rootView: IslandRootView()
                .environmentObject(store)
                .ignoresSafeArea()
        )
        hosting.autoresizingMask = [.width, .height]
        window.contentView = hosting
        window.setFrame(frame, display: true)
        window.orderFrontRegardless()
        islandWindow = window
    }

    // 弧线两侧各延伸 lineExtra/2，窗口宽度必须包含 lineExtra 才能和 SwiftUI 视图对齐
    private let lineExtra: CGFloat = 20

    private func windowFrame(notch: NotchGeometry.NotchFrame, contentWidth: CGFloat, contentHeight: CGFloat) -> CGRect {
        let w = contentWidth + lineExtra   // 与 IslandRootView 的 ZStack 实际宽度一致
        let h = contentHeight
        let x = notch.rect.midX - w / 2
        let y = notch.rect.maxY - h
        return CGRect(x: x, y: y, width: w, height: h)
    }

    private func collapsedFrame(notch: NotchGeometry.NotchFrame, settings: AppSettings) -> CGRect {
        windowFrame(notch: notch, contentWidth: settings.collapsedWidth, contentHeight: settings.collapsedHeight)
    }

    // MARK: - Resize (triggered by IslandRootView via Notification)

    private func observeSizeChanges() {
        NotificationCenter.default.addObserver(
            forName: .islandSizeChanged,
            object: nil,
            queue: .main
        ) { [weak self] note in
            guard let self,
                  let size = note.userInfo?["size"] as? CGSize
            else { return }
            self.resizeIslandWindow(to: size)
        }
    }

    private func resizeIslandWindow(to size: CGSize) {
        guard let window = islandWindow else { return }
        let newFrame = windowFrame(notch: self.notch, contentWidth: size.width, contentHeight: size.height)
        window.setFrame(newFrame, display: true)
    }

    // MARK: - Settings changes → reposition collapsed window

    private func observeSettingsChanges() {
        let settings = AppSettings.shared
        settings.$collapsedWidth
            .debounce(for: .milliseconds(50), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                guard let self, let window = self.islandWindow else { return }
                // Only reposition if window is currently at collapsed size
                let notch = self.notch
                let s = AppSettings.shared
                // Check if window height matches collapsed (not expanded)
                if window.frame.height <= s.collapsedHeight + 10 {
                    let frame = self.collapsedFrame(notch: notch, settings: s)
                    window.setFrame(frame, display: true)
                }
            }
            .store(in: &settingsCancellables)
    }

    // MARK: - Display changes

    private func observeDisplayChanges() {
        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self, let window = self.islandWindow else { return }
            // 屏幕变化时刷新缓存
            self.cachedNotch = NotchGeometry.notchFrame()
            // 窗口宽度 = contentWidth + lineExtra，还原 contentWidth 再重算
            let contentWidth = window.frame.width - self.lineExtra
            let contentHeight = window.frame.height
            let frame = self.windowFrame(notch: self.notch, contentWidth: contentWidth, contentHeight: contentHeight)
            window.setFrame(frame, display: true)
        }
    }

    // MARK: - Settings Window

    private func observeOpenSettings() {
        NotificationCenter.default.addObserver(
            forName: .openSettings,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.openSettingsWindow()
        }
    }

    func openSettingsWindow() {
        if let win = settingsWindow, win.isVisible {
            win.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 380, height: 260),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        win.title = "ToDoIsland 设置"
        win.titlebarAppearsTransparent = true
        win.isMovableByWindowBackground = true
        win.backgroundColor = NSColor(red: 0.08, green: 0.08, blue: 0.08, alpha: 1)
        win.contentView = NSHostingView(rootView: SettingsView())
        win.center()
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow = win
    }
}

extension Notification.Name {
    static let openSettings = Notification.Name("openSettings")
}
