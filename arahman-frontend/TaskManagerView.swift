import SwiftUI

struct TaskManagerView: View {
    @StateObject private var store = TaskStore()

    @State private var showCreateSheet = false
    @State private var taskToEdit: TaskItem?

    var body: some View {
        NavigationStack {
            ZStack {
                if store.tasks.isEmpty && !store.isLoading {
                    emptyState
                } else {
                    taskList
                }

                if store.isLoading && store.tasks.isEmpty {
                    ProgressView("Loading tasks…")
                }
            }
            .navigationTitle("Task Manager")
            .toolbar { toolbarContent }
            .sheet(isPresented: $showCreateSheet) {
                CreateTaskSheet { title, notes, dueDate, priority in
                    Task { await store.addTask(title: title, notes: notes, dueDate: dueDate, priority: priority) }
                }
            }
            .sheet(item: $taskToEdit) { task in
                CreateTaskSheet(editing: task) { title, notes, dueDate, priority in
                    Task { await store.update(task, title: title, notes: notes, dueDate: dueDate, priority: priority) }
                }
            }
            .alert("Error", isPresented: $store.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(store.errorMessage ?? "Something went wrong.")
            }
            .task {
                await store.loadTodos()
            }
        }
    }

    // MARK: - Task List

    private var taskList: some View {
        List {
            statsSection
            tasksSection
        }
        .listStyle(.insetGrouped)
        .refreshable {
            await store.loadTodos()
        }
    }

    private var statsSection: some View {
        Section {
            HStack {
                Label("\(store.totalCount) Tasks", systemImage: "list.bullet")
                    .font(.subheadline.weight(.medium))
                Spacer()
                Label("\(store.completedCount) Done", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.green)
            }
            .padding(.vertical, 4)
        }
    }

    private var tasksSection: some View {
        Section {
            ForEach(store.tasks) { task in
                TaskRowView(
                    task: task,
                    onToggle: {
                        Task { await store.toggleComplete(task) }
                    },
                    onEdit: {
                        taskToEdit = task
                    },
                    onDelete: {
                        Task { await store.delete(task) }
                    }
                )
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "checklist")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("No Tasks Yet")
                .font(.title2.weight(.semibold))
            Text("Tap + to create your first task.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Menu {
                Picker("Sort By", selection: Binding(
                    get: { store.sortBy },
                    set: { newSort in Task { await store.changeSortOrder(to: newSort) } }
                )) {
                    ForEach(TaskSort.allCases) { sort in
                        Text(sort.rawValue).tag(sort)
                    }
                }
            } label: {
                Label("Sort", systemImage: "arrow.up.arrow.down")
            }
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button {
                showCreateSheet = true
            } label: {
                Image(systemName: "plus")
            }
        }
    }
}
