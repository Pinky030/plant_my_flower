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
            let paint = ink.opacity(pattern == .stars ? 0.34 : 0.28)
            switch pattern {
            case .none:
                break
            case .dots:
                drawDots(in: &context, size: size, paint: paint)
            case .stripes:
                drawStripes(in: &context, size: size, paint: paint)
            case .stars:
                drawStars(in: &context, size: size, paint: paint)
            }
        }
    }

    private func drawDots(in context: inout GraphicsContext, size: CGSize, paint: Color) {
        let spacing: CGFloat = 16
        let radius: CGFloat = 3.1
        var y: CGFloat = spacing / 2
        while y < size.height + radius {
            var x: CGFloat = spacing / 2
            while x < size.width + radius {
                let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: rect), with: .color(paint))
                x += spacing
            }
            y += spacing
        }
    }

    private func drawStripes(in context: inout GraphicsContext, size: CGSize, paint: Color) {
        let spacing: CGFloat = 20
        var x: CGFloat = -size.height
        while x < size.width + size.height {
            var path = Path()
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x + size.height, y: size.height))
            context.stroke(path, with: .color(paint), lineWidth: 3)
            x += spacing
        }
    }

    private func drawStars(in context: inout GraphicsContext, size: CGSize, paint: Color) {
        let spacing: CGFloat = 28
        var row = 0
        var y: CGFloat = spacing / 2
        while y < size.height + spacing {
            var x: CGFloat = row.isMultiple(of: 2) ? spacing / 2 : spacing
            while x < size.width + spacing {
                context.fill(starPath(center: CGPoint(x: x, y: y), radius: 6.4), with: .color(paint))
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
