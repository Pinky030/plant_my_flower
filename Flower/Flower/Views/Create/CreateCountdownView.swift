import SwiftUI

struct CreateCountdownView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var reminders: [ReminderDraft] = [ReminderDraft()]
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()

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
                    }
                }

                Section {
                    TextField(store.t("create.name.placeholder"), text: $name)
                        .textInputAutocapitalization(.sentences)
                } header: {
                    Text(store.t("create.name"))
                }

                Section {
                    ForEach($reminders) { $draft in
                        HStack(alignment: .top, spacing: 10) {
                            TextField(store.t("create.reminder.placeholder"), text: $draft.text, axis: .vertical)
                                .lineLimit(3...6)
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
                    }
                    Button {
                        reminders.append(ReminderDraft())
                    } label: {
                        Label(store.t("create.reminder.add"), systemImage: "plus.circle.fill")
                    }
                    .accessibilityIdentifier("create.reminder.add")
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
                    Text(store.t("create.min_day_hint"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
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
