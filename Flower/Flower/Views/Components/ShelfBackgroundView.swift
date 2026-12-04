import SwiftUI

struct ShelfBackgroundView: View {
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                // Soft wall wash
                LinearGradient(
                    colors: [
                        Color(hex: "#E8D9C5")!.opacity(0.35),
                        Color.clear
                    ],
                    startPoint: .top,
                    endPoint: .center
                )

                // Wooden shelf plank
                VStack(spacing: 0) {
                    Spacer()
                    ZStack(alignment: .top) {
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "#C4A484")!,
                                        Color(hex: "#A67C52")!,
                                        Color(hex: "#8B5E3C")!
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: max(28, geo.size.height * 0.045))
                            .overlay(alignment: .top) {
                                Rectangle()
                                    .fill(Color.white.opacity(0.18))
                                    .frame(height: 2)
                            }
                            .shadow(color: .black.opacity(0.2), radius: 8, y: 4)

                        // Subtle grain lines
                        VStack(spacing: 6) {
                            ForEach(0..<3, id: \.self) { _ in
                                Rectangle()
                                    .fill(Color.black.opacity(0.04))
                                    .frame(height: 1)
                            }
                        }
                        .padding(.top, 10)
                        .padding(.horizontal, 24)
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, geo.safeAreaInsets.bottom + 88)
                }
            }
            .allowsHitTesting(false)
        }
    }
}
