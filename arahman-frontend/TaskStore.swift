import Combine
import Foundation
import SwiftUI

@MainActor
final class TaskStore: ObservableObject {

    // MARK: - Published State

    @Published var tasks: [TaskItem] = []
    @Published var sortBy: TaskSort = .dateCreated
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showError: Bool = false

    // MARK: - Computed

    var totalCount: Int { tasks.count }
    var completedCount: Int { tasks.filter(\.isCompleted).count }

    // MARK: - Private

    private let api = APIClient.shared

    // MARK: - Load

    func loadTodos() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let dtos = try await api.fetchTodos(sortBy: sortBy, order: "desc")
            tasks = dtos.map { $0.toTaskItem() }
        } catch {
            presentError(error)
        }
    }

    // MARK: - Create

    func addTask(title: String, notes: String, dueDate: Date?, priority: TaskPriority) async {
        do {
            let dto = try await api.createTodo(
                title: title,
                notes: notes.isEmpty ? nil : notes,
                dueDate: dueDate,
                priority: priority
            )
            tasks.insert(dto.toTaskItem(), at: 0)
        } catch {
            presentError(error)
        }
    }

    // MARK: - Update

    func update(_ task: TaskItem, title: String, notes: String, dueDate: Date?, priority: TaskPriority) async {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }

        let original = tasks[index]
        tasks[index].title = title
        tasks[index].notes = notes
        tasks[index].dueDate = dueDate
        tasks[index].priority = priority

        do {
            let dto = try await api.updateTodo(
                id: task.id,
                title: title,
                notes: notes,
                dueDate: dueDate,
                priority: priority
            )
            if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
                tasks[idx] = dto.toTaskItem()
            }
        } catch {
            if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
                tasks[idx] = original
            }
            presentError(error)
        }
    }

    // MARK: - Toggle Complete

    func toggleComplete(_ task: TaskItem) async {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }

        let original = tasks[index]
        tasks[index].isCompleted.toggle()

        do {
            let dto = try await api.toggleTodo(id: task.id)
            if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
                tasks[idx] = dto.toTaskItem()
            }
        } catch {
            if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
                tasks[idx] = original
            }
            presentError(error)
        }
    }

    // MARK: - Delete

    func delete(_ task: TaskItem) async {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }

        let removed = tasks.remove(at: index)

        do {
            try await api.deleteTodo(id: task.id)
        } catch {
            tasks.insert(removed, at: min(index, tasks.count))
            presentError(error)
        }
    }

    // MARK: - Sort

    func changeSortOrder(to sort: TaskSort) async {
        sortBy = sort
        await loadTodos()
    }

    // MARK: - Error Handling

    private func presentError(_ error: Error) {
        errorMessage = error.localizedDescription
        showError = true
    }
}
