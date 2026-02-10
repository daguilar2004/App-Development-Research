import Foundation

enum Priority: String, CaseIterable, Identifiable, Codable {
    case low, medium, high
    var id: String { rawValue }
}

struct Todo: Identifiable, Codable, Equatable {
    let id: String
    var title: String
    var notes: String?
    var dueDate: Date?
    var priority: Priority
    var completed: Bool
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case title, notes, dueDate, priority, completed, createdAt
    }
}

enum SortOption: String, CaseIterable, Identifiable {
    case dateCreated = "Date Created"
    case deadline = "Deadline"
    case priority = "Priority"
    var id: String { rawValue }

    var apiSortBy: String {
        switch self {
        case .dateCreated: return "createdAt"
        case .deadline: return "dueDate"
        case .priority: return "priority"
        }
    }
}
