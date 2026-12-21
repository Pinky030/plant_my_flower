import SwiftUI

/// Shared measurements for the centered front-facing A-frame stand.
struct StandLayout {
    var width: CGFloat
    var height: CGFloat
    var labelBand: CGFloat = 46
    var boardHeight: CGFloat = 14

    var tierHeight: CGFloat { height / 3 }

    static func fitting(in size: CGSize) -> StandLayout {
        let sideMargin: CGFloat = 34
        let verticalMargin: CGFloat = 10
        let width = min(max(size.width - sideMargin * 2, 260), 332)
        // Keep the stand shorter than the shelf area so it stays centered with room above the tab bar.
        let height = min(max(size.height - verticalMargin * 2, 400), 500)
        return StandLayout(width: width, height: height)
    }

    func boardCenterY(tier: Int) -> CGFloat {
        CGFloat(tier) * tierHeight + tierHeight - labelBand - boardHeight / 2
    }

    var legTopY: CGFloat { 10 }

    var legBottomY: CGFloat {
        min(height - 8, boardCenterY(tier: 2) + 18)
    }

    var rearLegBottomY: CGFloat {
        min(height - 4, legBottomY + 2)
    }

    /// Distance from the stand centerline to a front leg, widening toward the floor.
    func halfSpan(at y: CGFloat) -> CGFloat {
        let travel = max(legBottomY - legTopY, 1)
        let t = min(max((y - legTopY) / travel, 0), 1)
        let topHalf = width * 0.36
        let bottomHalf = width * 0.50
        return topHalf + (bottomHalf - topHalf) * t
    }

    /// Rear legs sit inside the front legs and stay visible from the front.
    func rearHalfSpan(at y: CGFloat) -> CGFloat {
        let travel = max(rearLegBottomY - legTopY, 1)
        let t = min(max((y - legTopY) / travel, 0), 1)
        let inset = 16 + 10 * t
        return max(halfSpan(at: y) - inset, 36)
    }

    func shelfWidth(tier: Int) -> CGFloat {
        max(halfSpan(at: boardCenterY(tier: tier)) * 2 - 10, 180)
    }
}

/// Centered white A-frame: front legs, rear legs visible behind them, solid shelves.
struct ShelfBackgroundView: View {
    var layout: StandLayout
    var showsEmptyBoards: Bool = false

    var body: some View {
        ZStack {
            AFrameLegs(layout: layout, rear: true)
                .stroke(
                    Color(hex: "#D2C6B8")!,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round)
                )

            AFrameLegs(layout: layout, rear: false)
                .stroke(
                    LinearGradient(
                        colors: [Color.white, Color(hex: "#F3EEE6")!],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round)
                )
                .shadow(color: .black.opacity(0.08), radius: 2, y: 1)

            // Top rail joining the front legs.
            Capsule()
                .fill(Color.white)
                .frame(width: layout.halfSpan(at: layout.legTopY) * 2 + 8, height: 8)
                .shadow(color: .black.opacity(0.06), radius: 1, y: 1)
                .position(x: layout.width / 2, y: layout.legTopY)

            // Rear top rail, visible just inside the front rail.
            Capsule()
                .fill(Color(hex: "#D2C6B8")!)
                .frame(width: layout.rearHalfSpan(at: layout.legTopY) * 2, height: 5)
                .position(x: layout.width / 2, y: layout.legTopY + 7)

            feet(rear: true)
            feet(rear: false)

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

    private func feet(rear: Bool) -> some View {
        let y = rear ? layout.rearLegBottomY : layout.legBottomY
        let half = rear ? layout.rearHalfSpan(at: y) : layout.halfSpan(at: y)
        return ForEach([-1.0, 1.0], id: \.self) { side in
            Capsule()
                .fill(rear ? Color(hex: "#D2C6B8")! : Color.white)
                .frame(width: rear ? 12 : 15, height: 6)
                .position(
                    x: layout.width / 2 + CGFloat(side) * half,
                    y: y + 3
                )
        }
    }
}

private struct AFrameLegs: Shape {
    var layout: StandLayout
    var rear: Bool

    func path(in rect: CGRect) -> Path {
        let mid = rect.midX
        let topY = layout.legTopY
        let bottomY = rear ? layout.rearLegBottomY : layout.legBottomY
        let top = rear ? layout.rearHalfSpan(at: topY) : layout.halfSpan(at: topY)
        let bottom = rear ? layout.rearHalfSpan(at: bottomY) : layout.halfSpan(at: bottomY)
        var path = Path()
        path.move(to: CGPoint(x: mid - top, y: topY))
        path.addLine(to: CGPoint(x: mid - bottom, y: bottomY))
        path.move(to: CGPoint(x: mid + top, y: topY))
        path.addLine(to: CGPoint(x: mid + bottom, y: bottomY))
        return path
    }
}

/// Solid shelf board that pots sit on.
struct ShelfBoardView: View {
    var width: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [Color.white, Color(hex: "#F4F0EA")!],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .stroke(Color.black.opacity(0.06), lineWidth: 0.8)
            )
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color(hex: "#E7E0D6")!)
                    .frame(height: 3)
                    .padding(.horizontal, 1)
            }
            .frame(width: width, height: 14)
            .shadow(color: .black.opacity(0.10), radius: 2, y: 1)
    }
}
