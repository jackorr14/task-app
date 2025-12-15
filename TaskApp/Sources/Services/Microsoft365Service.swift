import Foundation

struct Microsoft365Service {
    private let graphURL = URL(string: "https://graph.microsoft.com/v1.0")!
    private var token: String? { ProcessInfo.processInfo.environment["MICROSOFT_TOKEN"] }

    func save(task: TaskItem) async {
        guard let token else { return }
        let endpoint = graphURL.appendingPathComponent("me/todo/lists/tasks/tasks")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload: [String: Any] = [
            "title": task.title,
            "body": ["contentType": "text", "content": task.details],
            "dueDateTime": ["dateTime": ISO8601DateFormatter().string(from: task.dueDate), "timeZone": "UTC"],
            "status": task.isCompleted ? "completed" : "notStarted"
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: payload)
        _ = try? await URLSession.shared.data(for: request)
    }

    func removeTask(id: UUID) async {
        guard let token else { return }
        let endpoint = graphURL
            .appendingPathComponent("me/todo/lists/tasks/tasks")
            .appendingPathComponent(id.uuidString)
        var request = URLRequest(url: endpoint)
        request.httpMethod = "DELETE"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        _ = try? await URLSession.shared.data(for: request)
    }

    func fetchContacts() async throws -> [CRMContact] {
        guard let token else { return [] }
        let endpoint = graphURL.appendingPathComponent("me/contacts")
        var request = URLRequest(url: endpoint)
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(GraphContactResponse.self, from: data)
        return response.value.map { contact in
            CRMContact(id: contact.id, name: contact.displayName, email: contact.emailAddresses.first?.address ?? "")
        }
    }
}

private struct GraphContactResponse: Decodable {
    let value: [GraphContact]
}

private struct GraphContact: Decodable {
    let id: String
    let displayName: String
    let emailAddresses: [GraphEmail]
}

private struct GraphEmail: Decodable {
    let address: String
}
