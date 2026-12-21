import Foundation

struct CountdownPlant: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    /// Optional notes shown on a watering slip and saved in the journal.
    var reminderMessages: [String]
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
        reminderMessages: [String] = [],
        startDate: Date = Calendar.current.startOfDay(for: Date()),
        endDate: Date,
        hiddenSpeciesID: String,
        lastWateredOn: Date? = nil,
        isBloomed: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.reminderMessages = reminderMessages
        self.startDate = Calendar.current.startOfDay(for: startDate)
        self.endDate = Calendar.current.startOfDay(for: endDate)
        self.hiddenSpeciesID = hiddenSpeciesID
        self.lastWateredOn = lastWateredOn
        self.isBloomed = isBloomed
        self.createdAt = createdAt
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, reminderMessages, reminderMessage
        case startDate, endDate, hiddenSpeciesID, lastWateredOn, isBloomed, createdAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        if let messages = try container.decodeIfPresent([String].self, forKey: .reminderMessages) {
            reminderMessages = messages
        } else if let legacy = try container.decodeIfPresent(String.self, forKey: .reminderMessage),
                  !legacy.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            reminderMessages = [legacy]
        } else {
            reminderMessages = []
        }
        startDate = try container.decode(Date.self, forKey: .startDate)
        endDate = try container.decode(Date.self, forKey: .endDate)
        hiddenSpeciesID = try container.decode(String.self, forKey: .hiddenSpeciesID)
        lastWateredOn = try container.decodeIfPresent(Date.self, forKey: .lastWateredOn)
        isBloomed = try container.decode(Bool.self, forKey: .isBloomed)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(reminderMessages, forKey: .reminderMessages)
        try container.encode(startDate, forKey: .startDate)
        try container.encode(endDate, forKey: .endDate)
        try container.encode(hiddenSpeciesID, forKey: .hiddenSpeciesID)
        try container.encodeIfPresent(lastWateredOn, forKey: .lastWateredOn)
        try container.encode(isBloomed, forKey: .isBloomed)
        try container.encode(createdAt, forKey: .createdAt)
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
