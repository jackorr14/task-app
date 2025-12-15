import Foundation
import SwiftUI

enum TaskCategory: String, CaseIterable, Identifiable, Codable {
    case outreach
    case followUp
    case meeting
    case content
    case other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .outreach: return "Outreach"
        case .followUp: return "Follow Up"
        case .meeting: return "Meeting"
        case .content: return "Content"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .outreach: return "paperplane.fill"
        case .followUp: return "arrow.triangle.2.circlepath"
        case .meeting: return "person.2.fill"
        case .content: return "pencil.and.outline"
        case .other: return "checkmark.circle"
        }
    }
}

struct TaskItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var details: String
    var dueDate: Date
    var category: TaskCategory
    var linkedContact: CRMContact?
    var isCompleted: Bool = false
    var reminderIdentifier: String?
}

struct CRMContact: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let email: String
}
