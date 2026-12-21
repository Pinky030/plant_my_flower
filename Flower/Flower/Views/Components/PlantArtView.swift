import SwiftUI

/// Placeholder plant / flower art driven by growth stage (species hidden until bloom).
struct PlantArtView: View {
    let stage: GrowthStage
    var revealedSpecies: FlowerSpecies? = nil
    var size: CGFloat = 120

    var body: some View {
        ZStack(alignment: .bottom) {
            pot

            if let species = revealedSpecies {
                bloom(species)
            } else {
                growingPlant
            }
        }
        .frame(width: size, height: size * 1.25)
    }

    private var pot: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.08, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#8B5E3C")!, Color(hex: "#6B4226")!],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.55, height: size * 0.32)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.08, style: .continuous)
                        .stroke(Color(hex: "#4A2F1A")!.opacity(0.35), lineWidth: 1)
                )

            Ellipse()
                .fill(Color(hex: "#5C3A21")!)
                .frame(width: size * 0.58, height: size * 0.12)
                .offset(y: -size * 0.14)
        }
        .offset(y: size * 0.28)
    }

    @ViewBuilder
    private var growingPlant: some View {
        switch stage {
        case .seedling:
            Capsule()
                .fill(Color(hex: "#7CB342")!)
                .frame(width: size * 0.06, height: size * 0.18)
                .offset(y: -size * 0.02)
        case .sprout:
            VStack(spacing: -size * 0.02) {
                HStack(spacing: size * 0.08) {
                    leaf(rotation: -35)
                    leaf(rotation: 35)
                }
                Capsule()
                    .fill(Color(hex: "#689F38")!)
                    .frame(width: size * 0.07, height: size * 0.28)
            }
            .offset(y: -size * 0.08)
        case .leafy:
            VStack(spacing: -size * 0.04) {
                HStack(spacing: size * 0.02) {
                    leaf(rotation: -40, scale: 1.1)
                    leaf(rotation: 40, scale: 1.1)
                }
                HStack(spacing: size * 0.12) {
                    leaf(rotation: -20)
                    leaf(rotation: 20)
                }
                Capsule()
                    .fill(Color(hex: "#558B2F")!)
                    .frame(width: size * 0.08, height: size * 0.38)
            }
            .offset(y: -size * 0.14)
        case .bud:
            VStack(spacing: -size * 0.02) {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#C8E6C9")!, Color(hex: "#81C784")!],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.16, height: size * 0.22)
                Capsule()
                    .fill(Color(hex: "#558B2F")!)
                    .frame(width: size * 0.08, height: size * 0.42)
            }
            .offset(y: -size * 0.18)
        case .readyToBloom:
            VStack(spacing: -size * 0.04) {
                ZStack {
                    ForEach(0..<6, id: \.self) { i in
                        Capsule()
                            .fill(Color(hex: "#DCEDC8")!.opacity(0.9))
                            .frame(width: size * 0.12, height: size * 0.22)
                            .offset(y: -size * 0.08)
                            .rotationEffect(.degrees(Double(i) * 60))
                    }
                    Circle()
                        .fill(Color(hex: "#FFF59D")!)
                        .frame(width: size * 0.12, height: size * 0.12)
                }
                Capsule()
                    .fill(Color(hex: "#33691E")!)
                    .frame(width: size * 0.08, height: size * 0.4)
            }
            .offset(y: -size * 0.2)
        }
    }

    private func bloom(_ species: FlowerSpecies) -> some View {
        VStack(spacing: -size * 0.02) {
            ZStack {
                Circle()
                    .fill(species.accentColor.opacity(0.35))
                    .frame(width: size * 0.55, height: size * 0.55)
                Image(systemName: species.symbolName)
                    .font(.system(size: size * 0.28, weight: .medium))
                    .foregroundStyle(species.accentColor)
                    .symbolRenderingMode(.hierarchical)
            }
            Capsule()
                .fill(Color(hex: "#33691E")!)
                .frame(width: size * 0.08, height: size * 0.28)
        }
        .offset(y: -size * 0.18)
    }

    private func leaf(rotation: Double, scale: CGFloat = 1) -> some View {
        Capsule()
            .fill(Color(hex: "#8BC34A")!)
            .frame(width: size * 0.1 * scale, height: size * 0.22 * scale)
            .rotationEffect(.degrees(rotation))
    }
}
