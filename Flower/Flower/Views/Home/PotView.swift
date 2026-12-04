import SwiftUI

struct PotView: View {
    let plant: CountdownPlant
    let daysLabel: String
    let textColor: Color
    var isFocused: Bool = false

    var body: some View {
        VStack(spacing: 10) {
            PlantArtView(stage: plant.growthStage, size: isFocused ? 130 : 100)
                .scaleEffect(isFocused ? 1.05 : 1)
                .animation(.easeInOut(duration: 0.35), value: isFocused)

            Text(plant.name)
                .font(.system(size: isFocused ? 15 : 13, weight: .semibold, design: .rounded))
                .foregroundStyle(textColor)
                .lineLimit(1)

            Text(daysLabel)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(textColor.opacity(0.65))
        }
        .frame(width: isFocused ? 150 : 120)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(plant.name), \(daysLabel)")
    }
}
