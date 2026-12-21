import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore

    private let backgroundPresets = ["#F3E9DC", "#E7F0E8", "#E8EEF4", "#F6E8EF", "#F7F2E8"]
    private let textPresets = ["#3D3229", "#2F3A33", "#2C3642", "#3A2C35", "#1F1A16"]

    var body: some View {
        NavigationStack {
            List {
                Section(store.t("settings.appearance")) {
                    colorRow(
                        title: store.t("settings.background"),
                        selection: store.settings.backgroundHex,
                        presets: backgroundPresets
                    ) { hex in
                        store.settings.backgroundHex = hex
                    }

                    colorRow(
                        title: store.t("settings.text"),
                        selection: store.settings.textHex,
                        presets: textPresets
                    ) { hex in
                        store.settings.textHex = hex
                    }

                    Button(store.t("settings.reset")) {
                        store.settings.backgroundHex = AppSettings.default.backgroundHex
                        store.settings.textHex = AppSettings.default.textHex
                    }
                }

                Section(store.t("settings.language")) {
                    ForEach(AppLanguage.allCases) { language in
                        Button {
                            store.settings.language = language
                        } label: {
                            HStack {
                                Text(language.displayName)
                                    .foregroundStyle(store.settings.textColor)
                                Spacer()
                                if store.settings.language == language {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(store.settings.textColor)
                                }
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(store.settings.backgroundColor.ignoresSafeArea())
            .navigationTitle(store.t("tab.settings"))
            .toolbarBackground(store.settings.backgroundColor.opacity(0.95), for: .navigationBar)
        }
    }

    private func colorRow(
        title: String,
        selection: String,
        presets: [String],
        onSelect: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(store.settings.textColor)

            HStack(spacing: 12) {
                ForEach(presets, id: \.self) { hex in
                    Button {
                        onSelect(hex)
                    } label: {
                        Circle()
                            .fill(Color(hex: hex) ?? .gray)
                            .frame(width: 34, height: 34)
                            .overlay(
                                Circle()
                                    .stroke(store.settings.textColor.opacity(selection == hex ? 0.9 : 0.15), lineWidth: selection == hex ? 2.5 : 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 4)
        .listRowBackground(store.settings.textColor.opacity(0.04))
    }
}
