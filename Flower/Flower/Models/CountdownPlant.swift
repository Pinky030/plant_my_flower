import Foundation

struct CountdownPlant: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var reminderMessage: String?
    let startDate: Date
    let endDate: Date
    /// Assigned at creation but never shown until bloom / end day.
    let hiddenSpeciesID: String
    var lastWateredOn: Date?
    var isBloomed: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        reminderMessage: String? = nil,
        startDate: Date = Calendar.current.startOfDay(for: Date()),
        endDate: Date,
        hiddenSpeciesID: String,
        lastWateredOn: Date? = nil,
        isBloomed: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.reminderMessage = reminderMessage
        self.startDate = Calendar.current.startOfDay(for: startDate)
        self.endDate = Calendar.current.startOfDay(for: endDate)
        self.hiddenSpeciesID = hiddenSpeciesID
        self.lastWateredOn = lastWateredOn
        self.isBloomed = isBloomed
        self.createdAt = createdAt
    }

    var totalDays: Int {
        max(Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 1, 1)
    }

    var daysRemaining: Int {
        let today = Calendar.current.startOfDay(for: Date())
        return Calendar.current.dateComponents([.day], from: today, to: endDate).day ?? 0
    }

    var daysElapsed: Int {
        let today = Calendar.current.startOfDay(for: Date())
        let elapsed = Calendar.current.dateComponents([.day], from: startDate, to: today).day ?? 0
        return min(max(elapsed, 0), totalDays)
    }

    /// Growth 0…1 based only on calendar progress (watering does not affect this).
    var growthProgress: Double {
        if isEnded { return 1 }
        guard totalDays > 0 else { return 0 }
        return min(max(Double(daysElapsed) / Double(totalDays), 0), 1)
    }

    var isEnded: Bool {
        let today = Calendar.current.startOfDay(for: Date())
        return today >= endDate
    }

    var hasWateredToday: Bool {
        guard let lastWateredOn else { return false }
        return Calendar.current.isDateInToday(lastWateredOn)
    }

    var growthStage: GrowthStage {
        let p = growthProgress
        if p >= 1 { return .readyToBloom }
        if p >= 0.75 { return .bud }
        if p >= 0.45 { return .leafy }
        if p >= 0.2 { return .sprout }
        return .seedling
    }
}

enum GrowthStage: String, Codable {
    case seedling
    case sprout
    case leafy
    case bud
    case readyToBloom
}
