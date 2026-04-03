import SwiftUI

struct ExpandedIslandView: View {
    @EnvironmentObject var store: TodoStore
    @State private var newTodoText: String = ""
    @FocusState private var inputFocused: Bool

    private var characterState: PixelCharacterState {
        if store.totalCount == 0 { return .idle }
        if store.completedCount == store.totalCount { return .celebrating }
        if store.completedCount >= store.totalCount / 2 { return .working }
        return .ready
    }

    var body: some View {
        VStack(spacing: 0) {
            // 顶部：小人 + 进度 + 设置
            HStack(alignment: .center, spacing: 0) {
                PixelCharacterView(state: characterState, size: 32)
                    .padding(.leading, 12)
                Spacer()
                if store.totalCount > 0 {
                    Text("\(store.completedCount)/\(store.totalCount)")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.7))
                }
                Button {
                    NotificationCenter.default.post(name: .openSettings, object: nil)
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.35))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 4)
            }
            .frame(height: 36)

            Divider().background(.white.opacity(0.12)).padding(.horizontal, 10)

            // 待办列表
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    if store.items.isEmpty {
                        Text("今天还没有待办～")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.35))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    } else {
                        ForEach(store.items) { item in
                            TodoRowView(item: item) {
                                withAnimation(.easeInOut(duration: 0.2)) { store.toggle(item) }
                            } onDelete: {
                                withAnimation(.easeInOut(duration: 0.2)) { store.delete(item) }
                            }
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .frame(maxHeight: .infinity)

            Divider().background(.white.opacity(0.12)).padding(.horizontal, 10)

            // 输入框
            HStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.4))
                ZStack(alignment: .leading) {
                    if newTodoText.isEmpty {
                        Text("添加待办…")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.3))
                    }
                    TextField("", text: $newTodoText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                        .foregroundStyle(.white)
                        .focused($inputFocused)
                        .onSubmit { submitTodo() }
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 44)
        }
    }

    private func submitTodo() {
        store.add(title: newTodoText)
        newTodoText = ""
        inputFocused = true
    }
}

struct TodoRowView: View {
    let item: TodoItem
    let onToggle: () -> Void
    let onDelete: () -> Void
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 13))
                    .foregroundStyle(item.isCompleted ? Color.green : .white.opacity(0.4))
            }
            .buttonStyle(.plain)

            Text(item.title)
                .font(.system(size: 14))
                .foregroundStyle(item.isCompleted ? .white.opacity(0.3) : .white.opacity(0.85))
                .strikethrough(item.isCompleted, color: .white.opacity(0.3))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            if isHovering {
                Button(action: onDelete) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.35))
                }
                .buttonStyle(.plain)
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(isHovering ? Color.white.opacity(0.06) : Color.clear)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) { isHovering = hovering }
        }
    }
}

#Preview {
    let store = TodoStore()
    store.add(title: "设计灵动岛原型")
    store.add(title: "写需求文档")
    store.add(title: "开发评审")
    store.toggle(store.items[0])
    return ExpandedIslandView()
        .environmentObject(store)
        .frame(width: 450, height: 280)
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
}
