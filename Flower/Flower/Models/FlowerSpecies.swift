import Foundation
import SwiftUI

/// Demo catalog of flower species. Expandable later; identity is revealed only on end day.
struct FlowerSpecies: Identifiable, Codable, Hashable {
    let id: String
    let nameKey: String
    let accentHex: String
    let symbolName: String

    var accentColor: Color {
        Color(hex: accentHex) ?? .pink
    }

    static let catalog: [FlowerSpecies] = [
        FlowerSpecies(id: "cherry_blossom", nameKey: "species.cherry_blossom", accentHex: "#F7A8C8", symbolName: "leaf.fill"),
        FlowerSpecies(id: "sunflower", nameKey: "species.sunflower", accentHex: "#F2C14E", symbolName: "sun.max.fill"),
        FlowerSpecies(id: "lavender", nameKey: "species.lavender", accentHex: "#9B8EC4", symbolName: "sparkles"),
        FlowerSpecies(id: "tulip", nameKey: "species.tulip", accentHex: "#E07A5F", symbolName: "flame.fill"),
        FlowerSpecies(id: "daisy", nameKey: "species.daisy", accentHex: "#F8F1D0", symbolName: "camera.macro"),
        FlowerSpecies(id: "rose", nameKey: "species.rose", accentHex: "#C23B4B", symbolName: "heart.fill"),
        FlowerSpecies(id: "lily", nameKey: "species.lily", accentHex: "#E8D5FF", symbolName: "leaf.circle.fill"),
        FlowerSpecies(id: "orchid", nameKey: "species.orchid", accentHex: "#C77DFF", symbolName: "seal.fill"),
        FlowerSpecies(id: "cosmos", nameKey: "species.cosmos", accentHex: "#FF8FAB", symbolName: "star.fill"),
        FlowerSpecies(id: "hydrangea", nameKey: "species.hydrangea", accentHex: "#7EB8DA", symbolName: "cloud.fill")
    ]

    static func species(id: String) -> FlowerSpecies? {
        catalog.first { $0.id == id }
    }

    static func randomSpeciesID(excluding usedIDs: Set<String> = []) -> String {
        let available = catalog.filter { !usedIDs.contains($0.id) }
        let pool = available.isEmpty ? catalog : available
        return pool.randomElement()?.id ?? catalog[0].id
    }
}
