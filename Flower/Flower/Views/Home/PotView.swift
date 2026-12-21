import SwiftUI

struct PotView: View {
    let plant: CountdownPlant
    let daysLabel: String
    let textColor: Color
    var isFocused: Bool = false
    var potWidth: CGFloat = 110
    var artSize: CGFloat = 78

    var body: some View {
        VStack(spacing: 4) {
            plantArt
            nameLabel
            daysText
        }
        .frame(width: potWidth)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(plant.name), \(daysLabel)")
    }

    var plantArt: some View {
        PlantArtView(stage: plant.growthStage, size: isFocused ? artSize * 1.08 : artSize)
            .scaleEffect(isFocused ? 1.04 : 1)
            .animation(.easeInOut(duration: 0.35), value: isFocused)
            .frame(width: potWidth, height: (isFocused ? artSize * 1.08 : artSize) * 1.25, alignment: .bottom)
    }

    var nameLabel: some View {
        Text(plant.name)
            .font(.system(size: isFocused ? 13 : 12, weight: .semibold, design: .rounded))
            .foregroundStyle(textColor)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.75)
            .frame(width: potWidth, alignment: .top)
    }

    var daysText: some View {
        Text(daysLabel)
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .foregroundStyle(textColor.opacity(0.65))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(width: potWidth)
    }
}
