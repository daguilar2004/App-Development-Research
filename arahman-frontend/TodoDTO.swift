import Foundation

/// Data-transfer object that mirrors the JSON shape returned by the backend.
struct TodoDTO: Codable {
    let id: String
    let title: String
    let notes: String?
    let completed: Bool
    let dueDate: Date?
    let priority: String
    let createdAt: Date
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case title
        case notes
        case completed
        case dueDate
        case priority
        case createdAt
        case updatedAt
    }

    /// Convert to the app-level model.
    func toTaskItem() -> TaskItem {
        TaskItem(
            id: id,
            title: title,
            notes: notes ?? "",
            dueDate: dueDate,
            priority: TaskPriority(rawValue: priority) ?? .medium,
            isCompleted: completed,
            createdAt: createdAt
        )
    }

    // MARK: - Shared Decoder

    /// A `JSONDecoder` configured for the backend's ISO-8601 date strings
    /// (with or without fractional seconds).
    static var decoder: JSONDecoder {
        let decoder = JSONDecoder()

        let isoFractional = ISO8601DateFormatter()
        isoFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        let isoPlain = ISO8601DateFormatter()
        isoPlain.formatOptions = [.withInternetDateTime]

        decoder.dateDecodingStrategy = .custom { dec in
            let container = try dec.singleValueContainer()
            let raw = try container.decode(String.self)
            if let date = isoFractional.date(from: raw) { return date }
            if let date = isoPlain.date(from: raw)       { return date }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Cannot decode date string: \(raw)"
            )
        }
        return decoder
    }
}
