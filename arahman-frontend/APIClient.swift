import Foundation

// MARK: - API Errors

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(statusCode: Int, body: String?)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL."
        case .invalidResponse:
            return "Unexpected server response."
        case .serverError(let code, let body):
            return "Server error \(code)\(body.map { ": \($0)" } ?? "")"
        case .decodingError(let err):
            return "Decoding failed: \(err.localizedDescription)"
        case .networkError(let err):
            return err.localizedDescription
        }
    }
}

// MARK: - API Client

final class APIClient {
    static let shared = APIClient()

    /// Change this when running on a physical device to your Mac's LAN IP,
    /// e.g. "http://192.168.1.42:4000"
    private let baseURL: String

    private let session: URLSession
    private let decoder: JSONDecoder
    private let isoFormatter = ISO8601DateFormatter()

    init(baseURL: String = "http://localhost:4000") {
        self.baseURL = baseURL
        self.session = URLSession.shared
        self.decoder = TodoDTO.decoder
        isoFormatter.formatOptions = [.withInternetDateTime]
    }

    // MARK: - Health

    func healthCheck() async throws -> Bool {
        let url = try buildURL(path: "/health")
        let (_, response) = try await perform(URLRequest(url: url))
        guard let http = response as? HTTPURLResponse else { return false }
        return http.statusCode == 200
    }

    // MARK: - Fetch

    func fetchTodos(
        sortBy: TaskSort = .dateCreated,
        order: String = "desc",
        completed: Bool? = nil,
        priority: TaskPriority? = nil
    ) async throws -> [TodoDTO] {
        guard var components = URLComponents(string: "\(baseURL)/api/todos") else {
            throw APIError.invalidURL
        }

        var items: [URLQueryItem] = [
            URLQueryItem(name: "sortBy", value: sortBy.queryParam),
            URLQueryItem(name: "order",  value: order)
        ]
        if let completed {
            items.append(URLQueryItem(name: "completed", value: completed ? "true" : "false"))
        }
        if let priority {
            items.append(URLQueryItem(name: "priority", value: priority.rawValue))
        }
        components.queryItems = items

        guard let url = components.url else { throw APIError.invalidURL }

        let (data, _) = try await perform(URLRequest(url: url))
        do {
            return try decoder.decode([TodoDTO].self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Create

    func createTodo(
        title: String,
        notes: String?,
        dueDate: Date?,
        priority: TaskPriority
    ) async throws -> TodoDTO {
        let url = try buildURL(path: "/api/todos")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var body: [String: Any] = [
            "title": title,
            "priority": priority.rawValue
        ]
        if let notes, !notes.isEmpty {
            body["notes"] = notes
        }
        if let dueDate {
            body["dueDate"] = isoFormatter.string(from: dueDate)
        }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await perform(request)
        do {
            return try decoder.decode(TodoDTO.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Update

    func updateTodo(
        id: String,
        title: String,
        notes: String,
        dueDate: Date?,
        priority: TaskPriority
    ) async throws -> TodoDTO {
        let url = try buildURL(path: "/api/todos/\(id)")
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var body: [String: Any] = [
            "title": title,
            "notes": notes,
            "priority": priority.rawValue
        ]
        if let dueDate {
            body["dueDate"] = isoFormatter.string(from: dueDate)
        } else {
            body["dueDate"] = NSNull()
        }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await perform(request)
        do {
            return try decoder.decode(TodoDTO.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Toggle

    func toggleTodo(id: String) async throws -> TodoDTO {
        let url = try buildURL(path: "/api/todos/\(id)/toggle")
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"

        let (data, _) = try await perform(request)
        do {
            return try decoder.decode(TodoDTO.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Delete

    func deleteTodo(id: String) async throws {
        let url = try buildURL(path: "/api/todos/\(id)")
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        let _ = try await perform(request)
    }

    // MARK: - Helpers

    private func buildURL(path: String) throws -> URL {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw APIError.invalidURL
        }
        return url
    }

    private func perform(_ request: URLRequest) async throws -> (Data, URLResponse) {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {
            let body = String(data: data, encoding: .utf8)
            throw APIError.serverError(statusCode: http.statusCode, body: body)
        }
        return (data, response)
    }
}
