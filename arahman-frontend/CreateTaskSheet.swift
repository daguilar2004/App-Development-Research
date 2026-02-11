import SwiftUI

struct CreateTaskSheet: View {

    // MARK: - Init helpers

    /// Callback when the user taps Create / Save.
    let onSave: (_ title: String, _ notes: String, _ dueDate: Date?, _ priority: TaskPriority) -> Void

    /// Non-nil when editing an existing task.
    private let editingTask: TaskItem?

    private var isEditing: Bool { editingTask != nil }

    // MARK: - State

    @State private var title: String
    @State private var notes: String
    @State private var hasDeadline: Bool
    @State private var deadline: Date
    @State private var priority: TaskPriority

    @Environment(\.dismiss) private var dismiss

    // MARK: - Initialisers

    /// Create-mode initialiser.
    init(onSave: @escaping (_ title: String, _ notes: String, _ dueDate: Date?, _ priority: TaskPriority) -> Void) {
        self.onSave = onSave
        self.editingTask = nil
        _title = State(initialValue: "")
        _notes = State(initialValue: "")
        _hasDeadline = State(initialValue: false)
        _deadline = State(initialValue: Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now)
        _priority = State(initialValue: .medium)
    }

    /// Edit-mode initialiser.
    init(editing task: TaskItem,
         onSave: @escaping (_ title: String, _ notes: String, _ dueDate: Date?, _ priority: TaskPriority) -> Void) {
        self.onSave = onSave
        self.editingTask = task
        _title = State(initialValue: task.title)
        _notes = State(initialValue: task.notes)
        _hasDeadline = State(initialValue: task.dueDate != nil)
        _deadline = State(initialValue: task.dueDate ?? Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now)
        _priority = State(initialValue: task.priority)
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Task title", text: $title)
                }

                Section("Notes") {
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Deadline") {
                    Toggle("Set deadline", isOn: $hasDeadline.animation())

                    if hasDeadline {
                        DatePicker(
                            "Deadline",
                            selection: $deadline,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                        .datePickerStyle(.graphical)
                    }
                }

                Section("Priority") {
                    Picker("Priority", selection: $priority) {
                        ForEach(TaskPriority.allCases) { p in
                            Text(p.displayName).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle(isEditing ? "Edit Task" : "New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Save" : "Create") {
                        onSave(
                            title.trimmingCharacters(in: .whitespaces),
                            notes.trimmingCharacters(in: .whitespaces),
                            hasDeadline ? deadline : nil,
                            priority
                        )
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
