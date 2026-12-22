import SwiftUI

/// Fills a screen with the saved background color and draws the chosen pattern over it.
struct ScreenBackgroundView: View {
    let settings: AppSettings

    var body: some View {
        ZStack {
            settings.backgroundColor
            BackgroundPatternOverlay(pattern: settings.backgroundPattern, ink: patternInk)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    /// Dark marks on light backgrounds, light marks on dark backgrounds, so the pattern stays readable.
    private var patternInk: Color {
        settings.backgroundColor.relativeLuminance > 0.45 ? Color.black : Color.white
    }
}

struct BackgroundPatternOverlay: View {
    let pattern: BackgroundPattern
    let ink: Color

    var body: some View {
        Canvas { context, size in
            let paint = ink.opacity(0.12)
            switch pattern {
            case .none:
                break
            case .dots:
                drawDots(in: &context, size: size, paint: paint)
            case .stripes:
                drawVerticalStripes(in: &context, size: size, paint: paint)
            case .horizontalStripes:
                drawHorizontalStripes(in: &context, size: size, paint: paint)
            case .grid:
                drawGrid(in: &context, size: size, paint: paint)
            case .stars:
                drawStars(in: &context, size: size, paint: paint)
            }
        }
    }

    /// Two offset 3.6pt dots in each 48pt tile, matching the CSS polka-dot reference.
    private func drawDots(in context: inout GraphicsContext, size: CGSize, paint: Color) {
        let tile: CGFloat = 48
        let radius: CGFloat = 3.6
        drawDotGrid(in: &context, size: size, paint: paint, origin: tile / 2, tile: tile, radius: radius)
        drawDotGrid(in: &context, size: size, paint: paint, origin: tile, tile: tile, radius: radius)
    }

    private func drawDotGrid(
        in context: inout GraphicsContext,
        size: CGSize,
        paint: Color,
        origin: CGFloat,
        tile: CGFloat,
        radius: CGFloat
    ) {
        var y = origin - tile
        while y < size.height + radius {
            var x = origin - tile
            while x < size.width + radius {
                let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: rect), with: .color(paint))
                x += tile
            }
            y += tile
        }
    }

    /// Vertical bands: 14pt ink, then 14pt background, repeating every 28pt.
    private func drawVerticalStripes(in context: inout GraphicsContext, size: CGSize, paint: Color) {
        let period: CGFloat = 28
        let band: CGFloat = 14
        var x: CGFloat = 0
        while x < size.width {
            context.fill(Path(CGRect(x: x, y: 0, width: band, height: size.height)), with: .color(paint))
            x += period
        }
    }

    /// Horizontal bands from the 30pt CSS tile: 15pt ink, then 15pt background.
    private func drawHorizontalStripes(in context: inout GraphicsContext, size: CGSize, paint: Color) {
        let period: CGFloat = 30
        let band: CGFloat = 15
        var y: CGFloat = 0
        while y < size.height {
            context.fill(Path(CGRect(x: 0, y: y, width: size.width, height: band)), with: .color(paint))
            y += period
        }
    }

    /// 2.8pt lines on a 56pt grid.
    private func drawGrid(in context: inout GraphicsContext, size: CGSize, paint: Color) {
        let tile: CGFloat = 56
        let line: CGFloat = 2.8
        var y: CGFloat = 0
        while y < size.height {
            context.fill(Path(CGRect(x: 0, y: y, width: size.width, height: line)), with: .color(paint))
            y += tile
        }
        var x: CGFloat = 0
        while x < size.width {
            context.fill(Path(CGRect(x: x, y: 0, width: line, height: size.height)), with: .color(paint))
            x += tile
        }
    }

    /// Five-pointed stars on the same sparse 70pt stagger as the previous star marks.
    private func drawStars(in context: inout GraphicsContext, size: CGSize, paint: Color) {
        let spacing: CGFloat = 70
        let radius: CGFloat = 9
        var row = 0
        var y: CGFloat = spacing / 2
        while y < size.height + radius {
            var x: CGFloat = row.isMultiple(of: 2) ? spacing / 2 : spacing
            while x < size.width + radius {
                context.fill(starPath(center: CGPoint(x: x, y: y), radius: radius), with: .color(paint))
                x += spacing
            }
            row += 1
            y += spacing
        }
    }

    private func starPath(center: CGPoint, radius: CGFloat) -> Path {
        var path = Path()
        let points = 5
        let inner = radius * 0.42
        for index in 0..<(points * 2) {
            let angle = (Double(index) * .pi / Double(points)) - .pi / 2
            let length = index.isMultiple(of: 2) ? radius : inner
            let point = CGPoint(
                x: center.x + CGFloat(cos(angle)) * length,
                y: center.y + CGFloat(sin(angle)) * length
            )
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}
