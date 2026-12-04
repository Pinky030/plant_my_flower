import Foundation

struct JournalEntry: Identifiable, Codable, Hashable {
    let id: UUID
    let plantID: UUID
    let flowerSpeciesID: String
    let countdownName: String
    let reminderMessage: String?
    let bloomedOn: Date
    let startDate: Date
    let endDate: Date

    init(
        id: UUID = UUID(),
        plantID: UUID,
        flowerSpeciesID: String,
        countdownName: String,
        reminderMessage: String?,
        bloomedOn: Date = Date(),
        startDate: Date,
        endDate: Date
    ) {
        self.id = id
        self.plantID = plantID
        self.flowerSpeciesID = flowerSpeciesID
        self.countdownName = countdownName
        self.reminderMessage = reminderMessage
        self.bloomedOn = bloomedOn
        self.startDate = startDate
        self.endDate = endDate
    }
}
