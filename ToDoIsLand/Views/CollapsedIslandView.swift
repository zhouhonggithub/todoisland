import SwiftUI

struct CollapsedIslandView: View {
    @EnvironmentObject var store: TodoStore

    private var characterState: PixelCharacterState {
        if store.totalCount == 0 { return .idle }
        if store.completedCount == store.totalCount { return .celebrating }
        if store.completedCount >= store.totalCount / 2 { return .working }
        return .ready
    }

    var body: some View {
        HStack(spacing: 0) {
            PixelCharacterView(state: characterState, size: 22)
                .padding(.leading, 10)
            Spacer()
            if store.totalCount > 0 {
                Text("\(store.completedCount)/\(store.totalCount)")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.trailing, 10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
