import Foundation
final class TaskViewModel: ObservableObject {
    @Published private(set) var tasks: [TaskItem] = []
    private let hubSpotService = HubSpotService()
    private let microsoftService = Microsoft365Service()

    init() {
        loadSampleData()
    }

    func add(task: TaskItem) {
        tasks.append(task)
        syncTask(task)
    }

    func update(task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index] = task
        syncTask(task)
    }

    func toggleCompletion(for task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isCompleted.toggle()
        syncTask(tasks[index])
    }

    func deleteTasks(at offsets: IndexSet) {
        let removed = offsets.map { tasks[$0] }
        tasks.remove(atOffsets: offsets)
        removed.forEach { task in
            Task { await hubSpotService.removeTask(id: task.id) }
            Task { await microsoftService.removeTask(id: task.id) }
        }
    }

    func refreshContacts() async -> [CRMContact] {
        async let hubSpot = hubSpotService.fetchContacts()
        async let microsoft = microsoftService.fetchContacts()
        let results = (try? await hubSpot) ?? [] + (try? await microsoft) ?? []
        return results.sorted { $0.name < $1.name }
    }

    private func syncTask(_ task: TaskItem) {
        Task { await hubSpotService.save(task: task) }
        Task { await microsoftService.save(task: task) }
    }

    private func loadSampleData() {
        let example = TaskItem(
            title: "Email follow-up to inbound lead",
            details: "Respond with tailored pricing and schedule a demo.",
            dueDate: Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now,
            category: .followUp,
            linkedContact: CRMContact(id: "sample", name: "Alex Carter", email: "alex@example.com"),
            isCompleted: false
        )
        tasks = [example]
    }
}
