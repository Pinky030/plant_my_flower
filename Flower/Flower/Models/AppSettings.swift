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

struct AppSettings: Codable, Equatable {
    var backgroundHex: String
    var textHex: String
    var language: AppLanguage

    static let `default` = AppSettings(
        backgroundHex: "#F3E9DC",
        textHex: "#3D3229",
        language: .traditionalChinese
    )

    var backgroundColor: Color {
        Color(hex: backgroundHex) ?? Color(hex: Self.default.backgroundHex)!
    }

    var textColor: Color {
        Color(hex: textHex) ?? Color(hex: Self.default.textHex)!
    }
}
