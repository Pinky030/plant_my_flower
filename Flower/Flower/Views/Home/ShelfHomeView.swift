import SwiftUI

struct ShelfHomeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showCreate = false

    var body: some View {
        NavigationStack {
            ZStack {
                store.settings.backgroundColor.ignoresSafeArea()
                ShelfBackgroundView()

                VStack(spacing: 0) {
                    header
                    if store.plants.isEmpty {
                        emptyState
                    } else {
                        shelfScroll
                    }
                    Spacer(minLength: 0)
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

    private var shelfScroll: some View {
        GeometryReader { geo in
            let sorted = store.plantsByNearestEnd
            let sidePad = max((geo.size.width - 150) / 2, 24)

            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .bottom, spacing: 28) {
                        ForEach(sorted) { plant in
                            let focused = plant.id == sorted.first?.id
                            NavigationLink(value: plant.id) {
                                PotView(
                                    plant: plant,
                                    daysLabel: daysLabel(for: plant),
                                    textColor: store.settings.textColor,
                                    isFocused: focused
                                )
                            }
                            .buttonStyle(.plain)
                            .id(plant.id)
                        }
                    }
                    .padding(.horizontal, sidePad)
                    .padding(.top, 40)
                    .frame(minHeight: geo.size.height * 0.55, alignment: .bottom)
                }
                .onAppear {
                    if let first = sorted.first {
                        proxy.scrollTo(first.id, anchor: .center)
                    }
                }
                .onChange(of: store.plants.count) { _, _ in
                    if let first = store.plantsByNearestEnd.first {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            proxy.scrollTo(first.id, anchor: .center)
                        }
                    }
                }
            }
        }
        .frame(maxHeight: .infinity)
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
