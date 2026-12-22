import Foundation

enum L10n {
    static func t(_ key: String, language: AppLanguage, args: [CVarArg] = []) -> String {
        let template = table[key]?[language] ?? table[key]?[.english] ?? key
        guard !args.isEmpty else { return template }
        return String(format: template, locale: locale(for: language), arguments: args)
    }

    private static func locale(for language: AppLanguage) -> Locale {
        Locale(identifier: language.rawValue)
    }

    private static let table: [String: [AppLanguage: String]] = [
        "app.name": [
            .traditionalChinese: "花開倒數",
            .english: "Flower"
        ],
        "tab.home": [
            .traditionalChinese: "花架",
            .english: "Shelf"
        ],
        "tab.journal": [
            .traditionalChinese: "花誌",
            .english: "Journal"
        ],
        "tab.settings": [
            .traditionalChinese: "設定",
            .english: "Settings"
        ],
        "home.empty.title": [
            .traditionalChinese: "花架還空著",
            .english: "Your shelf is empty"
        ],
        "home.empty.subtitle": [
            .traditionalChinese: "種下一顆神秘種子，靜靜等花開。",
            .english: "Plant a mystery seed and wait for bloom day."
        ],
        "home.new": [
            .traditionalChinese: "新倒數",
            .english: "New countdown"
        ],
        "home.capacity": [
            .traditionalChinese: "花盆 %d / 5",
            .english: "Pots %d / 5"
        ],
        "home.days_left": [
            .traditionalChinese: "還有 %d 天",
            .english: "%d days left"
        ],
        "home.days_left_one": [
            .traditionalChinese: "還有 1 天",
            .english: "1 day left"
        ],
        "home.today": [
            .traditionalChinese: "今天綻放",
            .english: "Blooms today"
        ],
        "create.title": [
            .traditionalChinese: "種下倒數",
            .english: "Plant a countdown"
        ],
        "create.name": [
            .traditionalChinese: "名稱",
            .english: "Name"
        ],
        "create.name.placeholder": [
            .traditionalChinese: "例如：公開試倒數",
            .english: "e.g. Public launch"
        ],
        "create.reminder": [
            .traditionalChinese: "給自己的提醒（選填）",
            .english: "Reminder to self (optional)"
        ],
        "create.reminder.placeholder": [
            .traditionalChinese: "澆水時，偶爾會收到這張小紙條",
            .english: "Sometimes shown on a note slip when you water"
        ],
        "create.reminder.add": [
            .traditionalChinese: "新增提醒",
            .english: "Add reminder"
        ],
        "create.reminder.delete": [
            .traditionalChinese: "刪除提醒",
            .english: "Delete reminder"
        ],
        "create.end_date": [
            .traditionalChinese: "結束日",
            .english: "End date"
        ],
        "create.min_day_hint": [
            .traditionalChinese: "至少一天之後",
            .english: "At least one day from today"
        ],
        "create.plant": [
            .traditionalChinese: "種下種子",
            .english: "Plant seed"
        ],
        "create.cancel": [
            .traditionalChinese: "取消",
            .english: "Cancel"
        ],
        "create.full": [
            .traditionalChinese: "花架已滿（最多 5 盆）",
            .english: "Shelf is full (max 5 pots)"
        ],
        "detail.mystery": [
            .traditionalChinese: "神秘種子",
            .english: "Mystery seed"
        ],
        "detail.growth": [
            .traditionalChinese: "生長進度",
            .english: "Growth"
        ],
        "detail.water": [
            .traditionalChinese: "澆水",
            .english: "Water"
        ],
        "detail.watered": [
            .traditionalChinese: "今天已澆過",
            .english: "Watered today"
        ],
        "detail.water.hint": [
            .traditionalChinese: "澆水不會加快生長，只是溫柔的陪伴。",
            .english: "Watering doesn’t speed growth — just a quiet ritual."
        ],
        "detail.reveal": [
            .traditionalChinese: "揭開花種",
            .english: "Reveal flower"
        ],
        "detail.bloomed_title": [
            .traditionalChinese: "今天，花開了",
            .english: "Today, it bloomed"
        ],
        "detail.bloomed_body": [
            .traditionalChinese: "這盆倒數已寫進花誌，花盆會清空。",
            .english: "This countdown joins your journal, and the pot clears."
        ],
        "detail.delete": [
            .traditionalChinese: "移除這盆",
            .english: "Remove pot"
        ],
        "detail.end": [
            .traditionalChinese: "結束日：%@",
            .english: "Ends: %@"
        ],
        "note.title": [
            .traditionalChinese: "小紙條",
            .english: "A note"
        ],
        "note.dismiss": [
            .traditionalChinese: "收好",
            .english: "Keep it"
        ],
        "journal.empty.title": [
            .traditionalChinese: "還沒有綻放的花",
            .english: "No blooms yet"
        ],
        "journal.empty.subtitle": [
            .traditionalChinese: "結束日那天，花種會在這裡現身。",
            .english: "On the end day, the species appears here."
        ],
        "journal.reminder": [
            .traditionalChinese: "提醒",
            .english: "Reminder"
        ],
        "settings.appearance": [
            .traditionalChinese: "外觀",
            .english: "Appearance"
        ],
        "settings.background": [
            .traditionalChinese: "背景顏色",
            .english: "Background color"
        ],
        "settings.text": [
            .traditionalChinese: "文字顏色",
            .english: "Text color"
        ],
        "settings.card": [
            .traditionalChinese: "卡片顏色",
            .english: "Card color"
        ],
        "settings.language": [
            .traditionalChinese: "語言",
            .english: "Language"
        ],
        "settings.reset": [
            .traditionalChinese: "還原預設外觀",
            .english: "Reset appearance"
        ],
        "settings.pattern": [
            .traditionalChinese: "背景圖案",
            .english: "Background pattern"
        ],
        "settings.pattern.none": [
            .traditionalChinese: "無",
            .english: "None"
        ],
        "settings.pattern.dots": [
            .traditionalChinese: "波點",
            .english: "Dots"
        ],
        "settings.pattern.stripes": [
            .traditionalChinese: "間條",
            .english: "Stripes"
        ],
        "settings.pattern.horizontalStripes": [
            .traditionalChinese: "橫間",
            .english: "Horizontal stripes"
        ],
        "settings.pattern.grid": [
            .traditionalChinese: "格仔",
            .english: "Grid"
        ],
        "settings.pattern.stars": [
            .traditionalChinese: "星星",
            .english: "Stars"
        ],
        "settings.color.custom": [
            .traditionalChinese: "自訂顏色",
            .english: "Custom color"
        ],
        "settings.color.done": [
            .traditionalChinese: "完成",
            .english: "Done"
        ],
        "settings.color.hue": [
            .traditionalChinese: "色相",
            .english: "Hue"
        ],
        "settings.color.saturation": [
            .traditionalChinese: "飽和度",
            .english: "Saturation"
        ],
        "settings.color.brightness": [
            .traditionalChinese: "亮度",
            .english: "Brightness"
        ],
        "stage.seedling": [
            .traditionalChinese: "剛發芽",
            .english: "Seedling"
        ],
        "stage.sprout": [
            .traditionalChinese: "嫩芽",
            .english: "Sprout"
        ],
        "stage.leafy": [
            .traditionalChinese: "綠葉",
            .english: "Leafy"
        ],
        "stage.bud": [
            .traditionalChinese: "花苞",
            .english: "Bud"
        ],
        "stage.readyToBloom": [
            .traditionalChinese: "待放",
            .english: "Ready"
        ],
        "species.cherry_blossom": [
            .traditionalChinese: "櫻花",
            .english: "Cherry blossom"
        ],
        "species.sunflower": [
            .traditionalChinese: "向日葵",
            .english: "Sunflower"
        ],
        "species.lavender": [
            .traditionalChinese: "薰衣草",
            .english: "Lavender"
        ],
        "species.tulip": [
            .traditionalChinese: "鬱金香",
            .english: "Tulip"
        ],
        "species.daisy": [
            .traditionalChinese: "雛菊",
            .english: "Daisy"
        ],
        "species.rose": [
            .traditionalChinese: "玫瑰",
            .english: "Rose"
        ],
        "species.lily": [
            .traditionalChinese: "百合",
            .english: "Lily"
        ],
        "species.orchid": [
            .traditionalChinese: "蘭花",
            .english: "Orchid"
        ],
        "species.cosmos": [
            .traditionalChinese: "波斯菊",
            .english: "Cosmos"
        ],
        "species.hydrangea": [
            .traditionalChinese: "繡球花",
            .english: "Hydrangea"
        ]
    ]
}
