import SwiftUI
import UserNotifications

@main
struct TaskAppApp: App {
    @StateObject private var viewModel = TaskViewModel()
    private let reminderService = ReminderService()

    init() {
        reminderService.requestNotificationPermissions()
    }

    var body: some Scene {
        WindowGroup {
            TaskListView()
                .environmentObject(viewModel)
                .environmentObject(reminderService)
        }
    }
}
