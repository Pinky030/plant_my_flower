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
                        emptyStand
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

    private var emptyStand: some View {
        GeometryReader { geo in
            let layout = StandLayout.fitting(in: CGSize(width: geo.size.width, height: geo.size.height - 118))

            VStack(spacing: 10) {
                emptyState
                ShelfBackgroundView(layout: layout, showsEmptyBoards: true)
                Spacer(minLength: 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Text(store.t("home.empty.title"))
                .font(.custom("Georgia", size: 22))
                .foregroundStyle(store.settings.textColor)
            Text(store.t("home.empty.subtitle"))
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(store.settings.textColor.opacity(0.65))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            Button(store.t("home.new")) {
                showCreate = true
            }
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundStyle(store.settings.backgroundColor)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(Capsule().fill(store.settings.textColor))
        }
        .padding(.top, 4)
    }

    /// Centered three-tier stand. Every pot and full name label stays on screen.
    private var plantStand: some View {
        GeometryReader { geo in
            let layout = StandLayout.fitting(in: geo.size)
            let tiers = tieredPlants
            let nearestID = store.plantsByNearestEnd.first?.id

            ZStack(alignment: .top) {
                ShelfBackgroundView(layout: layout)

                VStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { tier in
                        tierRow(
                            plants: tiers[tier],
                            nearestID: nearestID,
                            layout: layout,
                            tier: tier
                        )
                    }
                }
                .frame(width: layout.width, height: layout.height)
            }
            .frame(width: layout.width, height: layout.height)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxHeight: .infinity)
    }

    private func tierRow(
        plants: [CountdownPlant],
        nearestID: UUID?,
        layout: StandLayout,
        tier: Int
    ) -> some View {
        let count = max(plants.count, 1)
        let spacing: CGFloat = 6
        let shelfWidth = layout.shelfWidth(tier: tier)
        let available = shelfWidth - 16 - spacing * CGFloat(max(count - 1, 0))
        let potWidth = min(available / CGFloat(count), 148)
        let artSize = min(68, max(52, (layout.tierHeight - layout.labelBand - 28) / 1.3))

        return VStack(spacing: 0) {
            Spacer(minLength: 2)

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
            .frame(width: shelfWidth, alignment: .bottom)

            ShelfBoardView(width: shelfWidth)
                .padding(.top, -3)

            HStack(alignment: .top, spacing: spacing) {
                ForEach(plants) { plant in
                    NavigationLink(value: plant.id) {
                        VStack(spacing: 1) {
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
                        .padding(.vertical, 1)
                        .background {
                            if plant.id == nearestID {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(store.settings.textColor.opacity(0.06))
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(width: shelfWidth, height: layout.labelBand, alignment: .top)
            .padding(.top, 4)
        }
        .frame(width: layout.width, height: layout.tierHeight, alignment: .bottom)
    }

    /// Nearest-end pots occupy the middle shelf. With 5 pots, the top shelf holds exactly one.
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
            top = Array(sorted.dropFirst(2).prefix(1))
            bottom = Array(sorted.dropFirst(3).prefix(2))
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
