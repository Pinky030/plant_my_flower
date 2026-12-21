import SwiftUI

/// Side posts and wall wash for the three-tier plant stand.
/// When `showsEmptyBoards` is true, the three shelf boards are drawn for the empty home state.
struct ShelfBackgroundView: View {
    var showsEmptyBoards: Bool = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.28),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .center
                )

                HStack {
                    standPost
                    Spacer()
                    standPost
                }
                .padding(.horizontal, 28)
                .padding(.top, 18)
                .padding(.bottom, 6)

                if showsEmptyBoards {
                    VStack(spacing: 0) {
                        ForEach(0..<3, id: \.self) { _ in
                            Spacer()
                            ShelfBoardView()
                                .padding(.horizontal, 18)
                                .padding(.bottom, 36)
                        }
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .allowsHitTesting(false)
        }
    }

    private var standPost: some View {
        RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.96),
                        Color(hex: "#E7E1D8")!.opacity(0.96)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: 7)
            .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
    }
}

/// White shelf board that pots sit on.
struct ShelfBoardView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white,
                        Color(hex: "#F4F0EA")!
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
            )
            .overlay(alignment: .top) {
                Capsule()
                    .fill(Color.white.opacity(0.75))
                    .frame(height: 2)
                    .padding(.horizontal, 8)
                    .padding(.top, 2)
            }
            .frame(height: 12)
            .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
    }
}
