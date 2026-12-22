import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var pickerTarget: ColorPickerTarget?

    var body: some View {
        NavigationStack {
            List {
                Section(store.t("settings.appearance")) {
                    colorRow(
                        title: store.t("settings.background"),
                        selection: store.settings.backgroundHex,
                        pickerID: "settings.background.picker"
                    ) { hex in
                        store.settings.backgroundHex = hex
                    }

                    colorRow(
                        title: store.t("settings.text"),
                        selection: store.settings.textHex,
                        pickerID: "settings.text.picker"
                    ) { hex in
                        store.settings.textHex = hex
                    }

                    patternRow

                    Button(store.t("settings.reset")) {
                        store.settings.backgroundHex = AppSettings.default.backgroundHex
                        store.settings.textHex = AppSettings.default.textHex
                        store.settings.backgroundPattern = AppSettings.default.backgroundPattern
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
            .background(ScreenBackgroundView(settings: store.settings))
            .navigationTitle(store.t("tab.settings"))
            .toolbarBackground(store.settings.backgroundColor.opacity(0.95), for: .navigationBar)
            .sheet(item: $pickerTarget) { target in
                colorPickerSheet(target)
            }
        }
    }

    private var patternRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(store.t("settings.pattern"))
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(store.settings.textColor)

            HStack(spacing: 8) {
                ForEach(BackgroundPattern.allCases) { pattern in
                    let selected = store.settings.backgroundPattern == pattern
                    Button {
                        store.settings.backgroundPattern = pattern
                    } label: {
                        Text(store.t(pattern.titleKey))
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(selected ? store.settings.backgroundColor : store.settings.textColor)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(selected ? store.settings.textColor : store.settings.textColor.opacity(0.08))
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("settings.pattern.\(pattern.rawValue)")
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
        .padding(.vertical, 4)
        .listRowBackground(store.settings.textColor.opacity(0.04))
    }

    private func colorRow(
        title: String,
        selection: String,
        pickerID: String,
        onSelect: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(store.settings.textColor)
                Spacer()
                Button {
                    pickerTarget = pickerID.contains("background") ? .background : .text
                } label: {
                    Circle()
                        .fill(Color(hex: selection) ?? .gray)
                        .frame(width: 28, height: 28)
                        .overlay(Circle().stroke(store.settings.textColor.opacity(0.25), lineWidth: 1))
                        .overlay(
                            Image(systemName: "eyedropper")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(store.settings.textColor.opacity(0.7))
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(store.t("settings.color.custom"))
                .accessibilityIdentifier(pickerID)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 34), spacing: 10)], alignment: .leading, spacing: 10) {
                ForEach(AppSettings.presetHexes, id: \.self) { hex in
                    let selected = AppSettings.hexesMatch(selection, hex)
                    Button {
                        onSelect(hex)
                    } label: {
                        Circle()
                            .fill(Color(hex: hex) ?? .gray)
                            .frame(width: 34, height: 34)
                            .overlay(
                                Circle()
                                    .stroke(store.settings.textColor.opacity(selected ? 0.9 : 0.22), lineWidth: selected ? 2.5 : 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(hex)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
        .padding(.vertical, 4)
        .listRowBackground(store.settings.textColor.opacity(0.04))
    }

    private func colorPickerSheet(_ target: ColorPickerTarget) -> some View {
        let title = target == .background ? store.t("settings.background") : store.t("settings.text")
        return NavigationStack {
            VStack(spacing: 24) {
                ColorPicker(
                    store.t("settings.color.custom"),
                    selection: Binding(
                        get: {
                            let hex = target == .background ? store.settings.backgroundHex : store.settings.textHex
                            return Color(hex: hex) ?? store.settings.textColor
                        },
                        set: { color in
                            if target == .background {
                                store.settings.backgroundHex = color.toHex()
                            } else {
                                store.settings.textHex = color.toHex()
                            }
                        }
                    ),
                    supportsOpacity: false
                )
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundStyle(store.settings.textColor)
                .accessibilityIdentifier(target == .background ? "settings.background.picker.control" : "settings.text.picker.control")

                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(hex: target == .background ? store.settings.backgroundHex : store.settings.textHex) ?? .gray)
                    .frame(height: 72)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(store.settings.textColor.opacity(0.15), lineWidth: 1)
                    )

                colorSlider(store.t("settings.color.hue"), value: hsbBinding(target, component: .hue), identifier: "settings.color.hue")
                colorSlider(store.t("settings.color.saturation"), value: hsbBinding(target, component: .saturation), identifier: "settings.color.saturation")
                colorSlider(store.t("settings.color.brightness"), value: hsbBinding(target, component: .brightness), identifier: "settings.color.brightness")

                Spacer()
            }
            .padding(24)
            .background(store.settings.backgroundColor.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.t("settings.color.done")) { pickerTarget = nil }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private enum HSBComponent {
        case hue, saturation, brightness
    }

    private func hsbBinding(_ target: ColorPickerTarget, component: HSBComponent) -> Binding<Double> {
        Binding(
            get: {
                let hex = target == .background ? store.settings.backgroundHex : store.settings.textHex
                let hsb = (Color(hex: hex) ?? .gray).hsbComponents
                switch component {
                case .hue: return hsb.hue
                case .saturation: return hsb.saturation
                case .brightness: return hsb.brightness
                }
            },
            set: { newValue in
                let hex = target == .background ? store.settings.backgroundHex : store.settings.textHex
                var hsb = (Color(hex: hex) ?? .gray).hsbComponents
                switch component {
                case .hue: hsb.hue = newValue
                case .saturation: hsb.saturation = newValue
                case .brightness: hsb.brightness = newValue
                }
                let color = Color(hue: hsb.hue, saturation: hsb.saturation, brightness: hsb.brightness)
                if target == .background {
                    store.settings.backgroundHex = color.toHex()
                } else {
                    store.settings.textHex = color.toHex()
                }
            }
        )
    }

    private func colorSlider(_ title: String, value: Binding<Double>, identifier: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(store.settings.textColor)
            Slider(value: value, in: 0...1)
                .tint(store.settings.textColor)
                .accessibilityIdentifier(identifier)
        }
    }
}

private enum ColorPickerTarget: String, Identifiable {
    case background
    case text

    var id: String { rawValue }
}
