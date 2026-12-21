import Foundation

/// Simple UserDefaults-backed persistence. Easy to swap for SwiftData later.
enum PersistenceStore {
    private static let plantsKey = "flower.activePlants"
    private static let journalKey = "flower.journalEntries"
    private static let settingsKey = "flower.appSettings"

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    static func loadPlants() -> [CountdownPlant] {
        load([CountdownPlant].self, key: plantsKey) ?? []
    }

    static func savePlants(_ plants: [CountdownPlant]) {
        save(plants, key: plantsKey)
    }

    static func loadJournal() -> [JournalEntry] {
        load([JournalEntry].self, key: journalKey) ?? []
    }

    static func saveJournal(_ entries: [JournalEntry]) {
        save(entries, key: journalKey)
    }

    static func loadSettings() -> AppSettings {
        load(AppSettings.self, key: settingsKey) ?? .default
    }

    static func saveSettings(_ settings: AppSettings) {
        save(settings, key: settingsKey)
    }

    private static func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? decoder.decode(T.self, from: data)
    }

    private static func save<T: Encodable>(_ value: T, key: String) {
        guard let data = try? encoder.encode(value) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
