import SwiftUI

/// Shared measurements for the centered A-frame stand.
struct StandLayout {
    var width: CGFloat
    var height: CGFloat
    var labelBand: CGFloat = 46
    var boardHeight: CGFloat = 18

    var tierHeight: CGFloat { height / 3 }

    static func fitting(in size: CGSize) -> StandLayout {
        let sideMargin: CGFloat = 34
        let verticalMargin: CGFloat = 10
        let width = min(max(size.width - sideMargin * 2, 260), 332)
        let height = min(max(size.height - verticalMargin * 2, 420), 536)
        return StandLayout(width: width, height: height)
    }

    func boardCenterY(tier: Int) -> CGFloat {
        CGFloat(tier) * tierHeight + tierHeight - labelBand - boardHeight / 2
    }

    var legTopY: CGFloat { 8 }

    var legBottomY: CGFloat {
        min(height - 6, boardCenterY(tier: 2) + 16)
    }

    /// Distance from the stand centerline to a leg, widening toward the floor.
    func halfSpan(at y: CGFloat) -> CGFloat {
        let travel = max(legBottomY - legTopY, 1)
        let t = min(max((y - legTopY) / travel, 0), 1)
        let topHalf = width * 0.395
        let bottomHalf = width * 0.50
        return topHalf + (bottomHalf - topHalf) * t
    }

    func shelfWidth(tier: Int) -> CGFloat {
        max(halfSpan(at: boardCenterY(tier: tier)) * 2 - 8, 180)
    }
}

/// Centered white A-frame with three slatted shelves.
struct ShelfBackgroundView: View {
    var layout: StandLayout
    var showsEmptyBoards: Bool = false

    var body: some View {
        ZStack {
            AFrameLegs(layout: layout)
                .stroke(
                    LinearGradient(
                        colors: [Color.white, Color(hex: "#E7E1D8")!],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round)
                )
                .shadow(color: .black.opacity(0.08), radius: 2, y: 1)

            // Small top rail, like the reference stand.
            Capsule()
                .fill(Color.white)
                .frame(width: layout.halfSpan(at: layout.legTopY) * 2 + 8, height: 7)
                .position(x: layout.width / 2, y: layout.legTopY)

            ForEach([-1.0, 1.0], id: \.self) { side in
                Capsule()
                    .fill(Color(hex: "#F4F0EA")!)
                    .frame(width: 16, height: 7)
                    .position(
                        x: layout.width / 2 + CGFloat(side) * layout.halfSpan(at: layout.legBottomY),
                        y: layout.legBottomY + 4
                    )
            }

            if showsEmptyBoards {
                ForEach(0..<3, id: \.self) { tier in
                    ShelfBoardView(width: layout.shelfWidth(tier: tier))
                        .position(x: layout.width / 2, y: layout.boardCenterY(tier: tier))
                }
            }
        }
        .frame(width: layout.width, height: layout.height)
        .allowsHitTesting(false)
    }
}

private struct AFrameLegs: Shape {
    var layout: StandLayout

    func path(in rect: CGRect) -> Path {
        let mid = rect.midX
        let top = layout.halfSpan(at: layout.legTopY)
        let bottom = layout.halfSpan(at: layout.legBottomY)
        var path = Path()
        path.move(to: CGPoint(x: mid - top, y: layout.legTopY))
        path.addLine(to: CGPoint(x: mid - bottom, y: layout.legBottomY))
        path.move(to: CGPoint(x: mid + top, y: layout.legTopY))
        path.addLine(to: CGPoint(x: mid + bottom, y: layout.legBottomY))
        return path
    }
}

/// White slatted shelf board that pots sit on.
struct ShelfBoardView: View {
    var width: CGFloat

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<7, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(Color.white)
                    .frame(height: 7)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .frame(width: width, height: 18)
        .background(
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color(hex: "#DDD4C8")!)
                .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
        )
    }
}
