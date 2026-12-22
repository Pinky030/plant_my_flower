import Foundation
import SwiftUI

enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case traditionalChinese = "zh-Hant"
    case english = "en"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .traditionalChinese: return "繁體中文"
        case .english: return "English"
        }
    }
}

enum BackgroundPattern: String, Codable, CaseIterable, Identifiable {
    case none
    case dots
    case stripes
    case horizontalStripes
    case grid
    case stars

    var id: String { rawValue }

    var titleKey: String { "settings.pattern.\(rawValue)" }
}

struct AppSettings: Codable, Equatable {
    var backgroundHex: String
    var textHex: String
    var language: AppLanguage
    var backgroundPattern: BackgroundPattern

    static let presetHexes = [
        "#F3E9DC",
        "#F9EAE1",
        "#F5EECD",
        "#FCECDD",
        "#C08552",
        "#CC8B86",
        "#8D9059",
        "#FFC5C5",
        "#153448",
        "#323232",
        "#FFFFFF"
    ]

    static let `default` = AppSettings(
        backgroundHex: "#FFFFFF",
        textHex: "#323232",
        language: .traditionalChinese,
        backgroundPattern: .none
    )

    init(
        backgroundHex: String,
        textHex: String,
        language: AppLanguage,
        backgroundPattern: BackgroundPattern
    ) {
        self.backgroundHex = backgroundHex
        self.textHex = textHex
        self.language = language
        self.backgroundPattern = backgroundPattern
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        backgroundHex = try container.decodeIfPresent(String.self, forKey: .backgroundHex) ?? Self.default.backgroundHex
        textHex = try container.decodeIfPresent(String.self, forKey: .textHex) ?? Self.default.textHex
        language = try container.decodeIfPresent(AppLanguage.self, forKey: .language) ?? Self.default.language
        backgroundPattern = try container.decodeIfPresent(BackgroundPattern.self, forKey: .backgroundPattern) ?? Self.default.backgroundPattern
    }

    var backgroundColor: Color {
        Color(hex: backgroundHex) ?? Color(hex: Self.default.backgroundHex)!
    }

    var textColor: Color {
        Color(hex: textHex) ?? Color(hex: Self.default.textHex)!
    }

    static func normalizedHex(_ hex: String) -> String {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if !cleaned.hasPrefix("#") {
            cleaned = "#\(cleaned)"
        }
        return cleaned
    }

    static func hexesMatch(_ lhs: String, _ rhs: String) -> Bool {
        normalizedHex(lhs) == normalizedHex(rhs)
    }
}
