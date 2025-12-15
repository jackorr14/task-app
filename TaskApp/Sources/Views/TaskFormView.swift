import SwiftUI

struct TaskFormView: View {
    @EnvironmentObject private var reminderService: ReminderService
    @EnvironmentObject private var viewModel: TaskViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var details: String
    @State private var dueDate: Date
    @State private var category: TaskCategory
    @State private var contact: CRMContact?
    @State private var contacts: [CRMContact] = []
    @State private var isLoadingContacts = false

    var onSave: (TaskItem) -> Void

    init(task: TaskItem?, onSave: @escaping (TaskItem) -> Void) {
        _title = State(initialValue: task?.title ?? "")
        _details = State(initialValue: task?.details ?? "")
        _dueDate = State(initialValue: task?.dueDate ?? Date())
        _category = State(initialValue: task?.category ?? .outreach)
        _contact = State(initialValue: task?.linkedContact)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("What") {
                    TextField("Title", text: $title)
                    TextField("Details", text: $details, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                    Picker("Category", selection: $category) {
                        ForEach(TaskCategory.allCases) { category in
                            Text(category.label).tag(category)
                        }
                    }
                }

                Section("When & Who") {
                    DatePicker("Due", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                    Picker("Linked contact", selection: Binding(
                        get: { contact?.id ?? "" },
                        set: { id in contact = contacts.first(where: { $0.id == id }) }
                    )) {
                        Text("None").tag("")
                        ForEach(contacts) { contact in
                            Text(contact.name).tag(contact.id)
                        }
                    }
                    if isLoadingContacts {
                        ProgressView("Syncing contacts…")
                    }
                }
            }
            .navigationTitle("New Task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(title.isEmpty || details.isEmpty)
                }
            }
            .task { await loadContacts() }
        }
    }

    private func save() {
        var task = TaskItem(
            title: title,
            details: details,
            dueDate: dueDate,
            category: category,
            linkedContact: contact,
            isCompleted: false
        )
        Task {
            task.reminderIdentifier = try? await reminderService.scheduleReminder(for: task)
            onSave(task)
        }
    }

    private func loadContacts() async {
        guard !isLoadingContacts else { return }
        isLoadingContacts = true
        let fetched = await viewModel.refreshContacts()
        contacts = fetched
        isLoadingContacts = false
    }
}

struct TaskFormView_Previews: PreviewProvider {
    static var previews: some View {
        TaskFormView(task: nil) { _ in }
            .environmentObject(ReminderService())
            .environmentObject(TaskViewModel())
    }
}
