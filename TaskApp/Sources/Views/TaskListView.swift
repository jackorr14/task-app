import SwiftUI

struct TaskListView: View {
    @EnvironmentObject private var viewModel: TaskViewModel
    @EnvironmentObject private var reminderService: ReminderService
    @State private var showingForm = false
    @State private var selectedTask: TaskItem?

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.tasks) { task in
                    TaskRow(task: task)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedTask = task }
                        .contextMenu {
                            Button(task.isCompleted ? "Mark Incomplete" : "Mark Complete") {
                                viewModel.toggleCompletion(for: task)
                            }
                            Button("Cancel Reminder") {
                                if let reminderId = task.reminderIdentifier {
                                    reminderService.cancelReminder(id: reminderId)
                                }
                            }
                        }
                }
                .onDelete(perform: viewModel.deleteTasks)
            }
            .navigationTitle("Sales Tasks")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingForm = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingForm) {
                TaskFormView(task: nil) { newTask in
                    viewModel.add(task: newTask)
                    showingForm = false
                }
            }
            .sheet(item: $selectedTask) { task in
                TaskDetailView(task: task) { updated in
                    viewModel.update(task: updated)
                }
            }
        }
    }
}

private struct TaskRow: View {
    let task: TaskItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: task.category.icon)
                .foregroundStyle(.accent)
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.headline)
                    .strikethrough(task.isCompleted)
                Text(task.details)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                HStack {
                    if let contact = task.linkedContact {
                        Label(contact.name, systemImage: "person.crop.circle")
                            .font(.caption)
                    }
                    Text(task.dueDate, format: .dateTime.month().day().hour().minute())
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
            Button {
                withAnimation { viewModel.toggleCompletion(for: task) }
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}

struct TaskListView_Previews: PreviewProvider {
    static var previews: some View {
        TaskListView()
            .environmentObject(TaskViewModel())
            .environmentObject(ReminderService())
    }
}
