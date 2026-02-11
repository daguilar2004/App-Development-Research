import Foundation

// MARK: - Priority

enum TaskPriority: String, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var displayName: String { rawValue.capitalized }

    var sortRank: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }
}

// MARK: - Sort Option

enum TaskSort: String, CaseIterable, Identifiable {
    case dateCreated = "Date Created"
    case deadline = "Deadline"
    case priority = "Priority"

    var id: String { rawValue }

    /// Maps to the backend `sortBy` query parameter value.
    var queryParam: String {
        switch self {
        case .dateCreated: return "createdAt"
        case .deadline:    return "dueDate"
        case .priority:    return "priority"
        }
    }
}

// MARK: - Task Model

struct TaskItem: Identifiable, Equatable {
    let id: String
    var title: String
    var notes: String
    var dueDate: Date?
    var priority: TaskPriority
    var isCompleted: Bool
    let createdAt: Date

    init(
        id: String = UUID().uuidString,
        title: String,
        notes: String = "",
        dueDate: Date? = nil,
        priority: TaskPriority = .medium,
        isCompleted: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.priority = priority
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
}
