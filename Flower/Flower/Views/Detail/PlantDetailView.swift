import SwiftUI

struct PlantDetailView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let plantID: UUID

    @State private var revealedEntry: JournalEntry?
    @State private var sway = false

    private var plant: CountdownPlant? {
        store.plant(id: plantID)
    }

    var body: some View {
        Group {
            if let plant {
                content(for: plant)
            } else if let revealedEntry {
                bloomSummary(entry: revealedEntry)
            } else {
                Color.clear.onAppear { dismiss() }
            }
        }
        .background(ScreenBackgroundView(settings: store.settings))
        .navigationBarHidden(true)
        .overlay {
            if let note = store.presentedNote {
                NoteSlipView(
                    message: note,
                    title: store.t("note.title"),
                    dismissTitle: store.t("note.dismiss"),
                    textColor: store.settings.textColor
                ) {
                    store.dismissNote()
                }
            }
        }
    }

    @ViewBuilder
    private func content(for plant: CountdownPlant) -> some View {
        VStack(spacing: 0) {
            detailHeading(plant.name)

            ScrollView {
            VStack(spacing: 28) {
                PlantArtView(
                    stage: plant.growthStage,
                    revealedSpecies: nil,
                    size: 180
                )
                .rotationEffect(.degrees(sway ? 1.2 : -1.2))
                .animation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true), value: sway)
                .onAppear { sway = true }

                VStack(spacing: 8) {
                    // Species identity intentionally hidden until end-day reveal.
                    Text(store.t("detail.mystery"))
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(store.settings.textColor.opacity(0.55))

                    Text(endDateLabel(plant.endDate))
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(store.settings.textColor.opacity(0.5))
                }

                growthSection(plant)

                if plant.isEnded {
                    Button {
                        if let entry = store.revealAndClear(plantID: plant.id) {
                            revealedEntry = entry
                        }
                    } label: {
                        Text(store.t("detail.reveal"))
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .foregroundStyle(store.settings.backgroundColor)
                            .background(RoundedRectangle(cornerRadius: 14).fill(store.settings.textColor))
                    }
                    .padding(.horizontal, 24)
                } else {
                    waterSection(plant)
                }

                Button(role: .destructive) {
                    store.removePlant(id: plant.id)
                    dismiss()
                } label: {
                    Text(store.t("detail.delete"))
                        .font(.system(size: 14, design: .rounded))
                }
                .padding(.top, 8)
            }
            .padding(.vertical, 24)
            }
        }
    }

    private func detailHeading(_ title: String) -> some View {
        HStack(alignment: .center, spacing: 8) {
            PageHeading(title: title, color: store.settings.textColor)
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(store.settings.textColor)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(store.settings.textColor.opacity(0.08)))
            }
            .accessibilityLabel("Back")
        }
        .padding(.horizontal, PageHeadingLayout.horizontalPadding)
        .padding(.top, PageHeadingLayout.topPadding)
        .padding(.bottom, PageHeadingLayout.bottomPadding)
    }

    private func growthSection(_ plant: CountdownPlant) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(store.t("detail.growth"))
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                Spacer()
                Text(stageLabel(plant.growthStage))
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(store.settings.textColor.opacity(0.6))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(store.settings.textColor.opacity(0.1))
                    Capsule()
                        .fill(Color(hex: "#7CB342")!.opacity(0.85))
                        .frame(width: max(8, geo.size.width * plant.growthProgress))
                }
            }
            .frame(height: 10)

            Text(daysLabel(for: plant))
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(store.settings.textColor.opacity(0.55))
        }
        .foregroundStyle(store.settings.textColor)
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(store.settings.sectionCardFill)
        )
        .padding(.horizontal, 24)
    }

    private func waterSection(_ plant: CountdownPlant) -> some View {
        VStack(spacing: 10) {
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    store.water(plantID: plant.id)
                }
            } label: {
                Label(
                    plant.hasWateredToday ? store.t("detail.watered") : store.t("detail.water"),
                    systemImage: "drop.fill"
                )
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(plant.hasWateredToday ? store.settings.textColor.opacity(0.45) : store.settings.backgroundColor)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(plant.hasWateredToday ? store.settings.textColor.opacity(0.08) : Color(hex: "#4FC3F7")!)
                )
            }
            .disabled(plant.hasWateredToday)
            .padding(.horizontal, 24)

            Text(store.t("detail.water.hint"))
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(store.settings.textColor.opacity(0.5))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }

    private func bloomSummary(entry: JournalEntry) -> some View {
        let species = FlowerSpecies.species(id: entry.flowerSpeciesID)
        return VStack(spacing: 22) {
            detailHeading(store.t("detail.bloomed_title"))
            Spacer()
            if let species {
                PlantArtView(stage: .readyToBloom, revealedSpecies: species, size: 180)
            }
            if let species {
                Text(store.t(species.nameKey))
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundStyle(species.accentColor)
            }
            Text(entry.countdownName)
                .font(.system(size: 16, design: .rounded))
                .foregroundStyle(store.settings.textColor.opacity(0.7))
            Text(store.t("detail.bloomed_body"))
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(store.settings.textColor.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            Spacer()
            Button(store.t("note.dismiss")) { dismiss() }
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(store.settings.backgroundColor)
                .padding(.horizontal, 28)
                .padding(.vertical, 12)
                .background(Capsule().fill(store.settings.textColor))
                .padding(.bottom, 40)
        }
    }

    private func daysLabel(for plant: CountdownPlant) -> String {
        if plant.isEnded { return store.t("home.today") }
        if plant.daysRemaining == 1 { return store.t("home.days_left_one") }
        return store.t("home.days_left", plant.daysRemaining)
    }

    private func stageLabel(_ stage: GrowthStage) -> String {
        store.t("stage.\(stage.rawValue)")
    }

    private func endDateLabel(_ date: Date) -> String {
        let formatted = date.formatted(date: .abbreviated, time: .omitted)
        return store.t("detail.end", formatted)
    }
}
