import SwiftUI

struct JournalView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackgroundView(settings: store.settings)

                VStack(spacing: 0) {
                    PageHeading(
                        title: store.t("tab.journal"),
                        color: store.settings.textColor
                    )
                    .padding(.horizontal, PageHeadingLayout.horizontalPadding)
                    .padding(.top, PageHeadingLayout.topPadding)
                    .padding(.bottom, PageHeadingLayout.bottomPadding)

                    if store.journal.isEmpty {
                        emptyState
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(store.journal) { entry in
                                    journalRow(entry)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "book.closed")
                .font(.system(size: 40))
                .foregroundStyle(store.settings.textColor.opacity(0.35))
            Text(store.t("journal.empty.title"))
                .font(.custom("Georgia", size: 24))
                .foregroundStyle(store.settings.textColor)
            Text(store.t("journal.empty.subtitle"))
                .font(.system(size: 15, design: .rounded))
                .foregroundStyle(store.settings.textColor.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }

    private func journalRow(_ entry: JournalEntry) -> some View {
        let species = FlowerSpecies.species(id: entry.flowerSpeciesID)
        return HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill((species?.accentColor ?? .gray).opacity(0.25))
                    .frame(width: 64, height: 64)
                if let species {
                    Image(systemName: species.symbolName)
                        .font(.system(size: 26))
                        .foregroundStyle(species.accentColor)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(species.map { store.t($0.nameKey) } ?? entry.flowerSpeciesID)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(store.settings.textColor)

                Text(entry.countdownName)
                    .font(.system(size: 15, design: .rounded))
                    .foregroundStyle(store.settings.textColor.opacity(0.75))

                ForEach(Array(entry.reminderMessages.enumerated()), id: \.offset) { _, reminder in
                    if !reminder.isEmpty {
                        Text("\(store.t("journal.reminder")): \(reminder)")
                            .font(.system(size: 13, design: .rounded))
                            .foregroundStyle(store.settings.textColor.opacity(0.55))
                            .padding(.top, 2)
                    }
                }

                Text(entry.bloomedOn.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(store.settings.textColor.opacity(0.4))
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(store.settings.sectionCardFill)
        )
    }
}
