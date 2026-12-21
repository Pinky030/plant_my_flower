import Foundation

struct JournalEntry: Identifiable, Codable, Hashable {
    let id: UUID
    let plantID: UUID
    let flowerSpeciesID: String
    let countdownName: String
    let reminderMessages: [String]
    let bloomedOn: Date
    let startDate: Date
    let endDate: Date

    init(
        id: UUID = UUID(),
        plantID: UUID,
        flowerSpeciesID: String,
        countdownName: String,
        reminderMessages: [String],
        bloomedOn: Date = Date(),
        startDate: Date,
        endDate: Date
    ) {
        self.id = id
        self.plantID = plantID
        self.flowerSpeciesID = flowerSpeciesID
        self.countdownName = countdownName
        self.reminderMessages = reminderMessages
        self.bloomedOn = bloomedOn
        self.startDate = startDate
        self.endDate = endDate
    }

    private enum CodingKeys: String, CodingKey {
        case id, plantID, flowerSpeciesID, countdownName
        case reminderMessages, reminderMessage
        case bloomedOn, startDate, endDate
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        plantID = try container.decode(UUID.self, forKey: .plantID)
        flowerSpeciesID = try container.decode(String.self, forKey: .flowerSpeciesID)
        countdownName = try container.decode(String.self, forKey: .countdownName)
        if let messages = try container.decodeIfPresent([String].self, forKey: .reminderMessages) {
            reminderMessages = messages
        } else if let legacy = try container.decodeIfPresent(String.self, forKey: .reminderMessage),
                  !legacy.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            reminderMessages = [legacy]
        } else {
            reminderMessages = []
        }
        bloomedOn = try container.decode(Date.self, forKey: .bloomedOn)
        startDate = try container.decode(Date.self, forKey: .startDate)
        endDate = try container.decode(Date.self, forKey: .endDate)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(plantID, forKey: .plantID)
        try container.encode(flowerSpeciesID, forKey: .flowerSpeciesID)
        try container.encode(countdownName, forKey: .countdownName)
        try container.encode(reminderMessages, forKey: .reminderMessages)
        try container.encode(bloomedOn, forKey: .bloomedOn)
        try container.encode(startDate, forKey: .startDate)
        try container.encode(endDate, forKey: .endDate)
    }
}
