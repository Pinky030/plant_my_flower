import SwiftUI
import UIKit

struct CreateCountdownView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var reminders: [ReminderDraft] = [ReminderDraft()]
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    @State private var keyboardVisible = false

    private var minimumEndDate: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: Date()))
            ?? Date().addingTimeInterval(86_400)
    }

    private var canSave: Bool {
        store.canAddPlant
            && !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && Calendar.current.startOfDay(for: endDate) >= minimumEndDate
    }

    var body: some View {
        NavigationStack {
            Form {
                if !store.canAddPlant {
                    Section {
                        Text(store.t("create.full"))
                            .foregroundStyle(.secondary)
                            .createCardRow(store.settings)
                    }
                }

                Section {
                    TextField(store.t("create.name.placeholder"), text: $name)
                        .textInputAutocapitalization(.sentences)
                        .createCardRow(store.settings)
                } header: {
                    Text(store.t("create.name"))
                }

                Section {
                    ForEach($reminders) { $draft in
                        HStack(alignment: .top, spacing: 10) {
                            TextField(store.t("create.reminder.placeholder"), text: $draft.text, axis: .vertical)
                                .lineLimit(1...6)
                            Button {
                                reminders.removeAll { $0.id == draft.id }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.red)
                                    .font(.title3)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(store.t("create.reminder.delete"))
                            .accessibilityIdentifier("create.reminder.delete")
                        }
                        .createCardRow(store.settings)
                    }
                    Button {
                        reminders.append(ReminderDraft())
                    } label: {
                        Label(store.t("create.reminder.add"), systemImage: "plus.circle.fill")
                    }
                    .accessibilityIdentifier("create.reminder.add")
                    .createCardRow(store.settings)
                } header: {
                    Text(store.t("create.reminder"))
                }

                Section {
                    DatePicker(
                        store.t("create.end_date"),
                        selection: $endDate,
                        in: minimumEndDate...,
                        displayedComponents: .date
                    )
                    .createCardRow(store.settings)
                    Text(store.t("create.min_day_hint"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .createCardRow(store.settings)
                }
            }
            .scrollContentBackground(.hidden)
            .contentMargins(.bottom, 12, for: .scrollContent)
            .background(store.settings.backgroundColor.opacity(0.55))
            .navigationTitle(store.t("create.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(store.t("create.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.t("create.plant")) {
                        let ok = store.addPlant(
                            name: name,
                            reminderMessages: reminders.map(\.text),
                            endDate: endDate
                        )
                        if ok { dismiss() }
                    }
                    .disabled(!canSave)
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            if endDate < minimumEndDate {
                endDate = minimumEndDate
            }
        }
        .presentationDetents(sheetDetents)
        .presentationDragIndicator(.visible)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            keyboardVisible = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardVisible = false
        }
    }

    /// Fit the sheet to the form so the end-date card does not sit above a tall empty band.
    private var sheetDetents: Set<PresentationDetent> {
        if keyboardVisible {
            return [.large]
        }
        let fitted = fittedSheetHeight
        if fitted >= 850 {
            return [.large]
        }
        return [.height(fitted)]
    }

    private var fittedSheetHeight: CGFloat {
        let reminderCount = reminders.count
        let extraReminders = CGFloat(max(reminderCount - 1, 0)) * 52
        let missingReminder: CGFloat = reminderCount == 0 ? -46 : 0
        let fullNotice: CGFloat = store.canAddPlant ? 0 : 56
        // Shorter single-line reminder rows; keep the sheet fitted to the form.
        let cardBottom: CGFloat = 508 + extraReminders + missingReminder + fullNotice
        let largeSheetTop: CGFloat = 48
        return cardBottom - largeSheetTop + 28
    }
}

private extension View {
    /// Create-form cards keep their current opaque fill until a card color is chosen.
    @ViewBuilder
    func createCardRow(_ settings: AppSettings) -> some View {
        if settings.cardColorCustomized {
            listRowBackground(settings.cardColor)
        } else {
            self
        }
    }
}

private struct ReminderDraft: Identifiable {
    let id: UUID
    var text: String

    init(id: UUID = UUID(), text: String = "") {
        self.id = id
        self.text = text
    }
}
