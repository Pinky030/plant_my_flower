import SwiftUI

struct ShelfHomeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showCreate = false

    var body: some View {
        NavigationStack {
            ZStack {
                store.settings.backgroundColor.ignoresSafeArea()

                VStack(spacing: 0) {
                    header
                    if store.plants.isEmpty {
                        ZStack {
                            ShelfBackgroundView(showsEmptyBoards: true)
                            emptyState
                        }
                    } else {
                        plantStand
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showCreate) {
                CreateCountdownView()
                    .environmentObject(store)
            }
            .navigationDestination(for: UUID.self) { id in
                PlantDetailView(plantID: id)
                    .environmentObject(store)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text(store.t("app.name"))
                    .font(.custom("Georgia", size: 34))
                    .foregroundStyle(store.settings.textColor)
                Text(store.t("home.capacity", store.plants.count))
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(store.settings.textColor.opacity(0.55))
            }
            Spacer()
            Button {
                showCreate = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(store.settings.textColor)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(store.settings.textColor.opacity(0.08)))
            }
            .disabled(!store.canAddPlant)
            .opacity(store.canAddPlant ? 1 : 0.35)
            .accessibilityLabel(store.t("home.new"))
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Spacer()
            PlantArtView(stage: .seedling, size: 140)
                .opacity(0.85)
            Text(store.t("home.empty.title"))
                .font(.custom("Georgia", size: 24))
                .foregroundStyle(store.settings.textColor)
            Text(store.t("home.empty.subtitle"))
                .font(.system(size: 15, design: .rounded))
                .foregroundStyle(store.settings.textColor.opacity(0.65))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            Button(store.t("home.new")) {
                showCreate = true
            }
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundStyle(store.settings.backgroundColor)
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .background(Capsule().fill(store.settings.textColor))
            .padding(.top, 8)
            Spacer()
            Spacer()
        }
    }

    /// All active pots, placed on a three-tier stand so every pot and label stays on screen.
    private var plantStand: some View {
        GeometryReader { geo in
            let tiers = tieredPlants
            let nearestID = store.plantsByNearestEnd.first?.id
            let tierHeight = geo.size.height / 3

            ZStack(alignment: .top) {
                ShelfBackgroundView()

                VStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { tier in
                        tierRow(
                            plants: tiers[tier],
                            nearestID: nearestID,
                            width: geo.size.width,
                            height: tierHeight
                        )
                    }
                }
            }
        }
        .padding(.bottom, 8)
        .frame(maxHeight: .infinity)
    }

    private func tierRow(
        plants: [CountdownPlant],
        nearestID: UUID?,
        width: CGFloat,
        height: CGFloat
    ) -> some View {
        let count = max(plants.count, 1)
        let horizontalInset: CGFloat = 28
        let spacing: CGFloat = 8
        let available = width - horizontalInset * 2 - spacing * CGFloat(max(count - 1, 0))
        let potWidth = min(available / CGFloat(count), 168)
        // Keep the pot, board, and two-line label inside this shelf tier.
        let artSize = min(104, max(70, (height - 86) / 1.35))

        return VStack(spacing: 0) {
            Spacer(minLength: 4)

            HStack(alignment: .bottom, spacing: spacing) {
                ForEach(plants) { plant in
                    NavigationLink(value: plant.id) {
                        PotView(
                            plant: plant,
                            daysLabel: daysLabel(for: plant),
                            textColor: store.settings.textColor,
                            isFocused: plant.id == nearestID,
                            potWidth: potWidth,
                            artSize: artSize
                        )
                        .plantArt
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .bottom)
            .padding(.horizontal, horizontalInset)

            ShelfBoardView()
                .padding(.horizontal, 18)
                .padding(.top, -4)

            HStack(alignment: .top, spacing: spacing) {
                ForEach(plants) { plant in
                    NavigationLink(value: plant.id) {
                        VStack(spacing: 2) {
                            PotView(
                                plant: plant,
                                daysLabel: daysLabel(for: plant),
                                textColor: store.settings.textColor,
                                isFocused: plant.id == nearestID,
                                potWidth: potWidth,
                                artSize: artSize
                            )
                            .nameLabel
                            PotView(
                                plant: plant,
                                daysLabel: daysLabel(for: plant),
                                textColor: store.settings.textColor,
                                isFocused: plant.id == nearestID,
                                potWidth: potWidth,
                                artSize: artSize
                            )
                            .daysText
                        }
                        .frame(width: potWidth)
                        .padding(.vertical, 2)
                        .background {
                            if plant.id == nearestID {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(store.settings.textColor.opacity(0.06))
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .top)
            .padding(.horizontal, horizontalInset)
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .frame(height: height)
    }

    /// Nearest-end pots occupy the middle shelf; later pots fill the top, then the bottom.
    private var tieredPlants: [[CountdownPlant]] {
        let sorted = store.plantsByNearestEnd
        var top: [CountdownPlant] = []
        var middle: [CountdownPlant] = []
        var bottom: [CountdownPlant] = []

        switch sorted.count {
        case 0:
            break
        case 1:
            middle = sorted
        case 2:
            middle = sorted
        case 3:
            middle = Array(sorted.prefix(2))
            top = Array(sorted.suffix(1))
        case 4:
            middle = Array(sorted.prefix(2))
            top = Array(sorted.suffix(2))
        default:
            middle = Array(sorted.prefix(2))
            top = Array(sorted.dropFirst(2).prefix(2))
            bottom = Array(sorted.dropFirst(4).prefix(1))
        }

        return [top, middle, bottom]
    }

    private func daysLabel(for plant: CountdownPlant) -> String {
        if plant.isEnded {
            return store.t("home.today")
        }
        let days = plant.daysRemaining
        if days == 1 {
            return store.t("home.days_left_one")
        }
        return store.t("home.days_left", days)
    }
}
