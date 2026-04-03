import SwiftUI
import AppKit
import Combine

enum SettingsTab: String, CaseIterable {
    case general  = "通用"
    case advanced = "高级"
    case about    = "关于"
}

enum AnimationEffect: String, CaseIterable {
    case `default`  = "默认"
    case waterDrop  = "水滴涟漪"
}

class AppSettings: ObservableObject {
    static let shared = AppSettings()

    // 收起高度 = 实际刘海高度，启动时从屏幕读取，不可调节
    let collapsedHeight: CGFloat = {
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let h = screen.safeAreaInsets.top
        return h > 0 ? h : 32
    }()

    @Published var collapsedWidth: CGFloat  = 250
    @Published var expandedWidth: CGFloat   = 450
    @Published var expandedHeight: CGFloat  = 280
    @Published var animationEffect: AnimationEffect = .default
}

struct SettingsView: View {
    @ObservedObject private var settings = AppSettings.shared
    @State private var selectedTab: SettingsTab = .general
    // Preview expand state
    @State private var previewExpanded: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            // Live preview area
            previewArea
                .frame(height: 120)
                .frame(maxWidth: .infinity)
                .background(Color(white: 0.06))

            Divider().background(Color.white.opacity(0.08))

            // Tab bar
            HStack(spacing: 0) {
                ForEach(SettingsTab.allCases, id: \.self) { tab in
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) { selectedTab = tab }
                    } label: {
                        Text(tab.rawValue)
                            .font(.system(size: 11, weight: selectedTab == tab ? .semibold : .regular))
                            .foregroundStyle(selectedTab == tab ? .white : .white.opacity(0.4))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                    }
                    .buttonStyle(.plain)
                    .background(selectedTab == tab ? Color.white.opacity(0.10) : Color.clear)
                }
            }
            .background(Color.white.opacity(0.04))

            Divider().background(Color.white.opacity(0.08))

            // Content
            Group {
                switch selectedTab {
                case .general:  generalTab
                case .advanced: advancedTab
                case .about:    aboutTab
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(14)
        }
        .background(Color(white: 0.09))
        .preferredColorScheme(.dark)
    }

    // MARK: - Live Preview

    private var previewArea: some View {
        ZStack(alignment: .top) {
            // Notch stub
            RoundedCornerShape(topLeft: 0, topRight: 0, bottomLeft: 8, bottomRight: 8)
                .fill(Color.black)
                .frame(width: 130, height: 12)

            // Preview island (scaled to fit)
            previewIsland
                .offset(y: 0)
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                    previewExpanded.toggle()
                }
            } label: {
                Text(previewExpanded ? "收起预览" : "展开预览")
                    .font(.system(size: 9))
                    .foregroundStyle(.white.opacity(0.4))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(8)
        }
    }

    private var previewIsland: some View {
        let cw = settings.collapsedWidth
        let ch = settings.collapsedHeight
        let ew = settings.expandedWidth
        let eh = settings.expandedHeight
        let targetW = previewExpanded ? ew : cw
        let targetH = previewExpanded ? eh : ch

        // Scale so preview fits in the 120pt height area, max width 340
        let maxH: CGFloat = 108
        let maxW: CGFloat = 340
        let scaleH = maxH / (previewExpanded ? eh : max(eh, 60))
        let scaleW = maxW / (previewExpanded ? ew : cw)
        let scale = min(scaleH, scaleW, 1.0)

        return ZStack(alignment: .top) {
            RoundedCornerShape(
                topLeft: 0, topRight: 0,
                bottomLeft: previewExpanded ? 20 : 12,
                bottomRight: previewExpanded ? 20 : 12
            )
            .fill(Color.black)
            .frame(width: targetW, height: targetH)

            if previewExpanded {
                // Simplified expanded preview
                VStack(spacing: 0) {
                    HStack {
                        Circle().fill(Color.white.opacity(0.4)).frame(width: 14, height: 14)
                        Spacer()
                        Text("2/5").font(.system(size: 8, design: .monospaced)).foregroundStyle(.white.opacity(0.6))
                        Image(systemName: "gearshape").font(.system(size: 7)).foregroundStyle(.white.opacity(0.3))
                            .padding(.trailing, 6)
                    }
                    .padding(.horizontal, 8)
                    .frame(height: 24)

                    Divider().background(Color.white.opacity(0.1)).padding(.horizontal, 6)

                    VStack(spacing: 0) {
                        ForEach(["买咖啡", "写代码", "发邮件"], id: \.self) { t in
                            HStack(spacing: 4) {
                                Circle().stroke(Color.white.opacity(0.3), lineWidth: 0.5).frame(width: 7, height: 7)
                                Text(t).font(.system(size: 7)).foregroundStyle(.white.opacity(0.7))
                                Spacer()
                            }
                            .padding(.horizontal, 8)
                            .frame(height: 16)
                        }
                    }

                    Spacer()
                }
                .frame(width: ew, height: eh)
                .clipped()
            } else {
                HStack {
                    Circle().fill(Color.white.opacity(0.4)).frame(width: 12, height: 12).padding(.leading, 8)
                    Spacer()
                    Text("2/5").font(.system(size: 8, design: .monospaced)).foregroundStyle(.white.opacity(0.7))
                        .padding(.trailing, 8)
                }
                .frame(width: cw, height: ch)
            }
        }
        .scaleEffect(scale, anchor: .top)
        .frame(
            width:  targetW * scale,
            height: targetH * scale,
            alignment: .top
        )
        .animation(.spring(response: 0.38, dampingFraction: 0.72), value: previewExpanded)
        .animation(.spring(response: 0.38, dampingFraction: 0.72), value: targetW)
        .animation(.spring(response: 0.38, dampingFraction: 0.72), value: targetH)
    }

    // MARK: - General

    private var generalTab: some View {
        VStack(spacing: 12) {
            SettingsRow(label: "收起宽度") {
                SliderWithValue(value: $settings.collapsedWidth, range: 180...400, step: 1)
            }
            Divider().background(Color.white.opacity(0.08))
            SettingsRow(label: "展开宽度") {
                SliderWithValue(value: $settings.expandedWidth, range: 300...700, step: 1)
            }
            SettingsRow(label: "展开高度") {
                SliderWithValue(value: $settings.expandedHeight, range: 200...500, step: 1)
            }
        }
    }

    // MARK: - Advanced

    private var advancedTab: some View {
        VStack(spacing: 10) {
            HStack {
                Text("展开动画")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.6))
                Spacer()
                Picker("", selection: $settings.animationEffect) {
                    ForEach(AnimationEffect.allCases, id: \.self) { effect in
                        Text(effect.rawValue).tag(effect)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 160)
            }
        }
    }

    // MARK: - About

    private var aboutTab: some View {
        VStack(spacing: 8) {
            Image(systemName: "square.stack.3d.up")
                .font(.system(size: 28))
                .foregroundStyle(.white.opacity(0.5))
            Text("ToDoIsLand")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
            Text("v1.0")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.35))
            Spacer().frame(height: 4)
            Text("灵动岛风格的 macOS 待办小助手")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.4))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Helpers

struct SettingsRow<Content: View>: View {
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.6))
                .frame(width: 60, alignment: .leading)
            content()
        }
    }
}

struct SliderWithValue: View {
    @Binding var value: CGFloat
    let range: ClosedRange<CGFloat>
    let step: CGFloat

    var body: some View {
        HStack(spacing: 6) {
            Slider(value: $value, in: range, step: step)
                .tint(.white.opacity(0.6))
            Text("\(Int(value))")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(.white.opacity(0.5))
                .frame(width: 28, alignment: .trailing)
        }
    }
}

#Preview {
    SettingsView()
        .frame(width: 380, height: 360)
}
