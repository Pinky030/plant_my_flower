import Foundation
import SwiftUI
import Combine

@MainActor
final class AppStore: ObservableObject {
    static let maxActivePlants = 5
    /// Watering note slip chance when a reminder message exists.
    static let noteSlipChanceRange: ClosedRange<Double> = 0.50...0.65

    @Published private(set) var plants: [CountdownPlant] = []
    @Published private(set) var journal: [JournalEntry] = []
    @Published var settings: AppSettings = .default {
        didSet { PersistenceStore.saveSettings(settings) }
    }

    @Published var presentedNote: String?
    @Published var lastBloomReveal: JournalEntry?

    init() {
        plants = PersistenceStore.loadPlants()
        journal = PersistenceStore.loadJournal()
        settings = PersistenceStore.loadSettings()
        processEndedPlants()
    }

    var language: AppLanguage { settings.language }

    func t(_ key: String, _ args: CVarArg...) -> String {
        L10n.t(key, language: language, args: args)
    }

    var canAddPlant: Bool {
        plants.count < Self.maxActivePlants
    }

    /// Active pots sorted by nearest end date; used to center the nearest pot.
    var plantsByNearestEnd: [CountdownPlant] {
        plants.sorted { $0.endDate < $1.endDate }
    }

    func addPlant(name: String, reminderMessages: [String], endDate: Date) -> Bool {
        guard canAddPlant else { return false }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.startOfDay(for: endDate)
        guard let minEnd = calendar.date(byAdding: .day, value: 1, to: start), end >= minEnd else {
            return false
        }

        let used = Set(plants.map(\.hiddenSpeciesID))
        let speciesID = FlowerSpecies.randomSpeciesID(excluding: used)
        let reminders = reminderMessages.compactMap {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
        }
        let plant = CountdownPlant(
            name: trimmed,
            reminderMessages: reminders,
            startDate: start,
            endDate: end,
            hiddenSpeciesID: speciesID
        )
        plants.append(plant)
        persistPlants()
        return true
    }

    func water(plantID: UUID) {
        guard let index = plants.firstIndex(where: { $0.id == plantID }) else { return }
        guard !plants[index].hasWateredToday else { return }

        plants[index].lastWateredOn = Date()
        persistPlants()

        let reminders = plants[index].reminderMessages.compactMap {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
        }
        if let message = reminders.randomElement() {
            let chance = Double.random(in: Self.noteSlipChanceRange)
            if Double.random(in: 0...1) <= chance {
                presentedNote = message
            }
        }
    }

    func dismissNote() {
        presentedNote = nil
    }

    /// Reveal species on end day, add journal entry, clear pot.
    @discardableResult
    func revealAndClear(plantID: UUID) -> JournalEntry? {
        guard let index = plants.firstIndex(where: { $0.id == plantID }) else { return nil }
        let plant = plants[index]
        guard plant.isEnded else { return nil }

        let entry = JournalEntry(
            plantID: plant.id,
            flowerSpeciesID: plant.hiddenSpeciesID,
            countdownName: plant.name,
            reminderMessages: plant.reminderMessages,
            bloomedOn: Date(),
            startDate: plant.startDate,
            endDate: plant.endDate
        )
        journal.insert(entry, at: 0)
        PersistenceStore.saveJournal(journal)
        plants.remove(at: index)
        persistPlants()
        lastBloomReveal = entry
        return entry
    }

    func removePlant(id: UUID) {
        plants.removeAll { $0.id == id }
        persistPlants()
    }

    func processEndedPlants() {
        // Keep ended plants on the shelf until the user reveals them in detail.
        // No-op for auto-clear; identity must not leak before reveal.
    }

    func plant(id: UUID) -> CountdownPlant? {
        plants.first { $0.id == id }
    }

    private func persistPlants() {
        PersistenceStore.savePlants(plants)
    }
}

private extension String {
    var nilIfEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
