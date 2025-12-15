import SwiftUI

struct TaskDetailView: View {
    @EnvironmentObject private var reminderService: ReminderService
    @Environment(\.dismiss) private var dismiss

    @State private var task: TaskItem
    var onUpdate: (TaskItem) -> Void

    init(task: TaskItem, onUpdate: @escaping (TaskItem) -> Void) {
        _task = State(initialValue: task)
        self.onUpdate = onUpdate
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Task") {
                    Text(task.title)
                        .font(.headline)
                    Text(task.details)
                        .font(.body)
                }

                Section("Meta") {
                    Label(task.category.label, systemImage: task.category.icon)
                    Text(task.dueDate, format: .dateTime.month().day().hour().minute())
                    if let contact = task.linkedContact {
                        Label(contact.name, systemImage: "person.crop.circle")
                        Text(contact.email)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }

                Section("Completion") {
                    Toggle("Completed", isOn: Binding(
                        get: { task.isCompleted },
                        set: { newValue in
                            task.isCompleted = newValue
                            onUpdate(task)
                        }
                    ))
                }
                Section("Reminders") {
                    if let identifier = task.reminderIdentifier {
                        Text("Reminder scheduled: \(identifier)")
                        Button("Cancel Reminder") {
                            reminderService.cancelReminder(id: identifier)
                            task.reminderIdentifier = nil
                            onUpdate(task)
                        }
                    } else {
                        Button("Schedule Reminder") {
                            Task {
                                task.reminderIdentifier = try? await reminderService.scheduleReminder(for: task)
                                onUpdate(task)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Task Details")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

struct TaskDetailView_Previews: PreviewProvider {
    static var previews: some View {
        TaskDetailView(task: TaskItem(
            title: "Call back lead",
            details: "Share case study and book follow-up",
            dueDate: .now,
            category: .outreach,
            linkedContact: CRMContact(id: "1", name: "Dana Stone", email: "dana@example.com"),
            isCompleted: false
        )) { _ in }
        .environmentObject(ReminderService())
    }
}
