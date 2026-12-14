import SwiftUI

/// A grid of handy emojis plus a field to type any other emoji.
struct EmojiPickerView: View {
    @Binding var selection: String
    @State private var custom = ""

    static let suggestions: [String] = [
        "✨", "🎨", "🍪", "🍿", "🎵", "🎤", "📚", "🧩", "🎲", "🧘", "🏋️", "🍳",
        "☕", "🍕", "🍰", "🎬", "📸", "✍️", "🌿", "🧺", "💃", "🎮", "🛁", "🕯️",
        "🚶‍♀️", "🚲", "🏖️", "🌅", "🌳", "🏛️", "🛍️", "🍽️", "🎳", "⛳", "🎢", "🧗",
        "🐱", "🐶", "🌟", "🎡", "🚗", "🏕️", "🎭", "🎯", "💐", "🧁", "🎁", "💌",
    ]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 8)

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Self.suggestions, id: \.self) { emoji in
                    Button {
                        selection = emoji
                    } label: {
                        Text(emoji)
                            .font(.system(size: 24))
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(selection == emoji ? AppColors.primary.opacity(0.2) : Color.clear)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(selection == emoji ? AppColors.primary : Color.clear, lineWidth: 2)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Emoji \(emoji)")
                    .accessibilityAddTraits(selection == emoji ? [.isSelected] : [])
                }
            }
            HStack {
                Text("Or type your own:")
                    .font(AppTypography.callout)
                    .foregroundStyle(AppColors.textMuted)
                TextField("😀", text: $custom)
                    .font(.system(size: 24))
                    .frame(width: 60)
                    .multilineTextAlignment(.center)
                    .onChange(of: custom) { _, newValue in
                        // Keep only the last character typed, if it is an emoji.
                        guard let last = newValue.last else { return }
                        let candidate = String(last)
                        if ActivityDraft.isSingleEmoji(candidate) {
                            selection = candidate
                        }
                        if newValue.count > 1 { custom = candidate }
                    }
            }
        }
        .padding(.vertical, AppSpacing.xs)
    }
}
