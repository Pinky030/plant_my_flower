import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var pickerTarget: ColorPickerTarget?

    var body: some View {
        NavigationStack {
            List {
                Text(store.t("tab.settings"))
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(store.settings.textColor)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 0, trailing: 16))

                Section {
                    colorRow(
                        title: store.t("settings.background"),
                        selection: store.settings.backgroundHex,
                        pickerID: "settings.background.picker",
                        target: .background
                    ) { hex in
                        store.settings.backgroundHex = hex
                    }

                    colorRow(
                        title: store.t("settings.text"),
                        selection: store.settings.textHex,
                        pickerID: "settings.text.picker",
                        target: .text
                    ) { hex in
                        store.settings.textHex = hex
                    }

                    colorRow(
                        title: store.t("settings.card"),
                        selection: store.settings.displayedCardHex,
                        pickerID: "settings.card.picker",
                        target: .card
                    ) { hex in
                        store.settings.setCardHex(hex)
                    }

                    patternRow

                    Button(store.t("settings.reset")) {
                        store.settings.restoreDefaultAppearance()
                    }
                    .foregroundStyle(store.settings.textColor)
                    .listRowBackground(rowSurface)
                } header: {
                    Text(store.t("settings.appearance"))
                        .foregroundStyle(store.settings.textColor.opacity(0.7))
                }

                Section {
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
                        .listRowBackground(rowSurface)
                    }
                } header: {
                    Text(store.t("settings.language"))
                        .foregroundStyle(store.settings.textColor.opacity(0.7))
                }
            }
            .scrollContentBackground(.hidden)
            .listSectionSpacing(2)
            .contentMargins(.bottom, 108, for: .scrollContent)
            .safeAreaPadding(.bottom, 28)
            .background(ScreenBackgroundView(settings: store.settings))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $pickerTarget) { target in
                colorPickerSheet(target)
            }
        }
    }

    private var patternRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(store.t("settings.pattern"))
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(store.settings.textColor)

            VStack(spacing: 6) {
                patternButtonRow(Array(BackgroundPattern.allCases.prefix(3)))
                patternButtonRow(Array(BackgroundPattern.allCases.suffix(3)))
            }
        }
        .padding(.vertical, 0)
        .listRowBackground(rowSurface)
    }

    private func patternButtonRow(_ patterns: [BackgroundPattern]) -> some View {
        HStack(spacing: 6) {
            ForEach(patterns) { pattern in
                let selected = store.settings.backgroundPattern == pattern
                Button {
                    store.settings.backgroundPattern = pattern
                } label: {
                    Text(store.t(pattern.titleKey))
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(selected ? store.settings.backgroundColor : store.settings.textColor)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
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

    private func colorRow(
        title: String,
        selection: String,
        pickerID: String,
        target: ColorPickerTarget,
        onSelect: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(store.settings.textColor)
                Spacer()
                Button {
                    pickerTarget = target
                } label: {
                    Circle()
                        .fill(Color(hex: selection) ?? .gray)
                        .frame(width: 24, height: 24)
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

            HStack(spacing: 4) {
                ForEach(AppSettings.presetHexes, id: \.self) { hex in
                    let selected = AppSettings.hexesMatch(selection, hex)
                    Button {
                        onSelect(hex)
                    } label: {
                        Circle()
                            .fill(Color(hex: hex) ?? .gray)
                            .frame(width: 26, height: 26)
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
        .padding(.vertical, 0)
        .listRowBackground(rowSurface)
    }

    private var rowSurface: Color {
        store.settings.settingsCardFill
    }

    private func colorPickerSheet(_ target: ColorPickerTarget) -> some View {
        let title: String = {
            switch target {
            case .background: return store.t("settings.background")
            case .text: return store.t("settings.text")
            case .card: return store.t("settings.card")
            }
        }()
        return NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(currentColor(target))
                    .frame(height: 64)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.black.opacity(0.18), lineWidth: 1)
                    )

                spectrumSlider(
                    title: store.t("settings.color.hue"),
                    value: hsbBinding(target, component: .hue),
                    colors: hueSpectrum,
                    identifier: "settings.color.hue"
                )
                spectrumSlider(
                    title: store.t("settings.color.saturation"),
                    value: hsbBinding(target, component: .saturation),
                    colors: saturationSpectrum(target),
                    identifier: "settings.color.saturation"
                )
                spectrumSlider(
                    title: store.t("settings.color.brightness"),
                    value: hsbBinding(target, component: .brightness),
                    colors: brightnessSpectrum(target),
                    identifier: "settings.color.brightness"
                )

                Spacer(minLength: 0)
            }
            .padding(24)
            .background(Color.white.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.white, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.t("settings.color.done")) { pickerTarget = nil }
                        .foregroundStyle(Color(hex: "#323232") ?? .black)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Color.white)
        .toolbarColorScheme(.light, for: .navigationBar)
    }

    private var hueSpectrum: [Color] {
        stride(from: 0.0, through: 1.0, by: 1.0 / 12.0).map {
            Color(hue: $0, saturation: 1, brightness: 1)
        }
    }

    private func currentHSB(_ target: ColorPickerTarget) -> (hue: Double, saturation: Double, brightness: Double) {
        currentColor(target).hsbComponents
    }

    private func currentHex(_ target: ColorPickerTarget) -> String {
        switch target {
        case .background: return store.settings.backgroundHex
        case .text: return store.settings.textHex
        case .card: return store.settings.displayedCardHex
        }
    }

    private func currentColor(_ target: ColorPickerTarget) -> Color {
        Color(hex: currentHex(target)) ?? .gray
    }

    private func setHex(_ hex: String, for target: ColorPickerTarget) {
        switch target {
        case .background:
            store.settings.backgroundHex = hex
        case .text:
            store.settings.textHex = hex
        case .card:
            store.settings.setCardHex(hex)
        }
    }

    private func saturationSpectrum(_ target: ColorPickerTarget) -> [Color] {
        let hsb = currentHSB(target)
        return [
            Color(hue: hsb.hue, saturation: 0, brightness: max(hsb.brightness, 0.15)),
            Color(hue: hsb.hue, saturation: 1, brightness: max(hsb.brightness, 0.15))
        ]
    }

    private func brightnessSpectrum(_ target: ColorPickerTarget) -> [Color] {
        let hsb = currentHSB(target)
        return [
            Color(hue: hsb.hue, saturation: hsb.saturation, brightness: 0),
            Color(hue: hsb.hue, saturation: max(hsb.saturation, 0.15), brightness: 1)
        ]
    }

    private func spectrumSlider(title: String, value: Binding<Double>, colors: [Color], identifier: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Color(hex: "#323232") ?? .black)
            SpectrumSlider(value: value, colors: colors)
                .frame(height: 28)
                .accessibilityIdentifier(identifier)
                .accessibilityLabel(title)
        }
    }

    private enum HSBComponent {
        case hue, saturation, brightness
    }

    private func hsbBinding(_ target: ColorPickerTarget, component: HSBComponent) -> Binding<Double> {
        Binding(
            get: {
                let hex = currentHex(target)
                let hsb = (Color(hex: hex) ?? .gray).hsbComponents
                switch component {
                case .hue: return hsb.hue
                case .saturation: return hsb.saturation
                case .brightness: return hsb.brightness
                }
            },
            set: { newValue in
                let hex = currentHex(target)
                var hsb = (Color(hex: hex) ?? .gray).hsbComponents
                switch component {
                case .hue: hsb.hue = newValue
                case .saturation: hsb.saturation = newValue
                case .brightness: hsb.brightness = newValue
                }
                let color = Color(hue: hsb.hue, saturation: hsb.saturation, brightness: hsb.brightness)
                setHex(color.toHex(), for: target)
            }
        )
    }

}

/// A slider whose track is the actual color spectrum, so hue, saturation, and brightness stay readable on any app background.
private struct SpectrumSlider: View {
    @Binding var value: Double
    let colors: [Color]

    var body: some View {
        GeometryReader { geo in
            let width = max(geo.size.width, 1)
            let thumb: CGFloat = 26
            let x = CGFloat(min(max(value, 0), 1)) * (width - thumb)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
                    .overlay(Capsule().stroke(Color.black.opacity(0.22), lineWidth: 1))
                    .frame(height: 16)
                    .padding(.horizontal, thumb / 2)

                Circle()
                    .fill(Color.white)
                    .frame(width: thumb, height: thumb)
                    .overlay(Circle().stroke(Color(hex: "#323232") ?? .black, lineWidth: 2))
                    .shadow(color: .black.opacity(0.18), radius: 1, y: 1)
                    .offset(x: x)
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let usable = max(width - thumb, 1)
                        value = min(max(Double((drag.location.x - thumb / 2) / usable), 0), 1)
                    }
            )
        }
    }
}

private enum ColorPickerTarget: String, Identifiable {
    case background
    case text
    case card

    var id: String { rawValue }
}
