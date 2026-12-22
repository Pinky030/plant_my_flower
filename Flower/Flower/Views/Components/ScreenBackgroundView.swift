import SwiftUI

/// Fills a screen with the saved background color and draws the chosen pattern over it.
struct ScreenBackgroundView: View {
    let settings: AppSettings

    var body: some View {
        ZStack {
            settings.backgroundColor
            BackgroundPatternOverlay(
                pattern: settings.backgroundPattern,
                ink: patternInk,
                background: settings.backgroundColor
            )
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
    let background: Color

    var body: some View {
        Canvas { context, size in
            let paint = ink.opacity(0.2)
            switch pattern {
            case .none:
                break
            case .dots:
                drawDots(in: &context, size: size, paint: paint)
            case .stripes:
                drawStripes(in: &context, size: size, paint: paint)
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
    private func drawStripes(in context: inout GraphicsContext, size: CGSize, paint: Color) {
        let period: CGFloat = 28
        let band: CGFloat = 14
        var x: CGFloat = 0
        while x < size.width {
            context.fill(Path(CGRect(x: x, y: 0, width: band, height: size.height)), with: .color(paint))
            x += period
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

    /// Plus marks from the CSS star reference: 5.6pt crosses on a 70pt grid, masked by the paired radial fades.
    private func drawStars(in context: inout GraphicsContext, size: CGSize, paint: Color) {
        let period: CGFloat = 70
        let thickness: CGFloat = 5.6
        let half = thickness / 2

        var y = -half
        while y < size.height + half {
            context.fill(Path(CGRect(x: 0, y: y, width: size.width, height: thickness)), with: .color(paint))
            y += period
        }
        var x = -half
        while x < size.width + half {
            context.fill(Path(CGRect(x: x, y: 0, width: thickness, height: size.height)), with: .color(paint))
            x += period
        }

        drawStarMask(in: &context, size: size, origin: .zero)
        drawStarMask(in: &context, size: size, origin: CGPoint(x: period, y: period))
    }

    private func drawStarMask(in context: inout GraphicsContext, size: CGSize, origin: CGPoint) {
        let tile: CGFloat = 140
        let radius = (tile / 2) * CGFloat(2).squareRoot()
        let gradient = Gradient(stops: [
            .init(color: .clear, location: 0),
            .init(color: .clear, location: 0.2),
            .init(color: background, location: 0.2),
            .init(color: background, location: 0.8),
            .init(color: .clear, location: 0.8),
            .init(color: .clear, location: 1)
        ])

        var y = origin.y - tile
        while y < size.height {
            var x = origin.x - tile
            while x < size.width {
                let tileRect = CGRect(x: x, y: y, width: tile, height: tile)
                var tileContext = context
                tileContext.clip(to: Path(tileRect))
                tileContext.fill(
                    Path(tileRect),
                    with: .radialGradient(
                        gradient,
                        center: CGPoint(x: x + tile / 2, y: y + tile / 2),
                        startRadius: 0,
                        endRadius: radius
                    )
                )
                x += tile
            }
            y += tile
        }
    }
}
