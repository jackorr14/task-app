import Foundation

struct HubSpotService {
    private let baseURL = URL(string: "https://api.hubapi.com")!
    private var token: String? { ProcessInfo.processInfo.environment["HUBSPOT_TOKEN"] }

    func save(task: TaskItem) async {
        guard let token else { return }
        let endpoint = baseURL.appendingPathComponent("crm/v3/objects/tasks")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload: [String: Any] = [
            "properties": [
                "hs_task_subject": task.title,
                "hs_task_body": task.details,
                "hs_timestamp": ISO8601DateFormatter().string(from: task.dueDate),
                "hs_task_status": task.isCompleted ? "COMPLETED" : "NOT_STARTED"
            ]
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: payload)
        _ = try? await URLSession.shared.data(for: request)
    }

    func removeTask(id: UUID) async {
        guard let token else { return }
        let endpoint = baseURL
            .appendingPathComponent("crm/v3/objects/tasks")
            .appendingPathComponent(id.uuidString)
        var request = URLRequest(url: endpoint)
        request.httpMethod = "DELETE"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        _ = try? await URLSession.shared.data(for: request)
    }

    func fetchContacts() async throws -> [CRMContact] {
        guard let token else { return [] }
        let endpoint = baseURL.appendingPathComponent("crm/v3/objects/contacts")
        var request = URLRequest(url: endpoint)
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(ContactResponse.self, from: data)
        return response.results.map { contact in
            CRMContact(id: contact.id, name: contact.properties.firstname + " " + contact.properties.lastname, email: contact.properties.email)
        }
    }
}

private struct ContactResponse: Decodable {
    let results: [Contact]
}

private struct Contact: Decodable {
    let id: String
    let properties: ContactProperties
}

private struct ContactProperties: Decodable {
    let firstname: String
    let lastname: String
    let email: String
}
