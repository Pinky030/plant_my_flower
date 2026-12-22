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
    /// Section-card color. The default appearance still draws the current white or black card until this is customized.
    var cardHex: String
    var cardColorCustomized: Bool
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

    /// Default settings cards are white. Light text currently uses a black card instead.
    static let defaultCardHex = "#FFFFFF"
    static let defaultLightTextCardHex = "#000000"
    /// Opacity of the default settings card on dark text.
    static let settingsCardOpacity = 0.82
    /// Opacity of the default settings card on light text.
    static let settingsCardOpacityOnLightText = 0.38
    /// Opacity of journal and plant-detail section cards.
    static let sectionCardOpacity = 0.05

    static let `default` = AppSettings(
        backgroundHex: "#FFFFFF",
        textHex: "#323232",
        cardHex: defaultCardHex,
        cardColorCustomized: false,
        language: .traditionalChinese,
        backgroundPattern: .none
    )

    init(
        backgroundHex: String,
        textHex: String,
        cardHex: String,
        cardColorCustomized: Bool,
        language: AppLanguage,
        backgroundPattern: BackgroundPattern
    ) {
        self.backgroundHex = backgroundHex
        self.textHex = textHex
        self.cardHex = cardHex
        self.cardColorCustomized = cardColorCustomized
        self.language = language
        self.backgroundPattern = backgroundPattern
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        backgroundHex = try container.decodeIfPresent(String.self, forKey: .backgroundHex) ?? Self.default.backgroundHex
        textHex = try container.decodeIfPresent(String.self, forKey: .textHex) ?? Self.default.textHex
        cardHex = try container.decodeIfPresent(String.self, forKey: .cardHex) ?? Self.default.cardHex
        cardColorCustomized = try container.decodeIfPresent(Bool.self, forKey: .cardColorCustomized) ?? false
        language = try container.decodeIfPresent(AppLanguage.self, forKey: .language) ?? Self.default.language
        backgroundPattern = try container.decodeIfPresent(BackgroundPattern.self, forKey: .backgroundPattern) ?? Self.default.backgroundPattern
    }

    var backgroundColor: Color {
        Color(hex: backgroundHex) ?? Color(hex: Self.default.backgroundHex)!
    }

    var textColor: Color {
        Color(hex: textHex) ?? Color(hex: Self.default.textHex)!
    }

    var cardColor: Color {
        Color(hex: cardHex) ?? Color(hex: Self.default.cardHex)!
    }

    /// Light text keeps the current black default card until the card color is customized.
    var usesLightText: Bool {
        textColor.relativeLuminance > 0.55
    }

    var displayedCardHex: String {
        if cardColorCustomized {
            return cardHex
        }
        return usesLightText ? Self.defaultLightTextCardHex : Self.defaultCardHex
    }

    /// Settings rows keep the current card opacity for the active text color.
    var settingsCardOpacity: Double {
        usesLightText ? Self.settingsCardOpacityOnLightText : Self.settingsCardOpacity
    }

    var settingsCardFill: Color {
        if cardColorCustomized {
            return cardColor.opacity(settingsCardOpacity)
        }
        return usesLightText
            ? Color.black.opacity(Self.settingsCardOpacityOnLightText)
            : Color.white.opacity(Self.settingsCardOpacity)
    }

    /// Journal and detail cards stay at their current 0.05 opacity.
    var sectionCardFill: Color {
        if cardColorCustomized {
            return cardColor.opacity(Self.sectionCardOpacity)
        }
        return textColor.opacity(Self.sectionCardOpacity)
    }

    mutating func setCardHex(_ hex: String) {
        cardHex = hex
        cardColorCustomized = true
    }

    mutating func restoreDefaultAppearance() {
        backgroundHex = Self.default.backgroundHex
        textHex = Self.default.textHex
        cardHex = Self.default.cardHex
        cardColorCustomized = false
        backgroundPattern = Self.default.backgroundPattern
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
