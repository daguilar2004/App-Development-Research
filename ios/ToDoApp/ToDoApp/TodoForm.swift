import SwiftUI
import Combine

struct TodoForm: View {
    let title: String
    let initial: Todo?
    let onSave: (String, String, Date?, Priority) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var taskTitle = ""
    @State private var notes = ""
    @State private var hasDeadline = true
    @State private var dueDate = Date()
    @State private var priority: Priority = .medium

    @FocusState private var focusedField: Field?
    private enum Field { case title, notes }

    var body: some View {
        NavigationStack {
            Form {
                Section("Task") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Title")
                            .font(.footnote)
                            .foregroundStyle(.secondary)

                        TextField("Enter a title", text: $taskTitle)
                            .textInputAutocapitalization(.sentences)
                            .autocorrectionDisabled(false)
                            .focused($focusedField, equals: .title)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Notes")
                            .font(.footnote)
                            .foregroundStyle(.secondary)

                        TextEditor(text: $notes)
                            .frame(minHeight: 90)
                            .focused($focusedField, equals: .notes)
                    }
                }

                Section("Deadline") {
                    Toggle("Has deadline", isOn: $hasDeadline)
                    if hasDeadline {
                        DatePicker("Due", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                    }
                }

                Section("Priority") {
                    HStack(spacing: 10) {
                        priorityPill(.low)
                        priorityPill(.medium)
                        priorityPill(.high)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let trimmed = taskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        onSave(trimmed, notes, hasDeadline ? dueDate : nil, priority)
                        dismiss()
                    }
                    .disabled(taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focusedField = nil }
                }
            }
            .onAppear {
                if let t = initial {
                    taskTitle = t.title
                    notes = t.notes ?? ""
                    priority = t.priority
                    if let d = t.dueDate {
                        hasDeadline = true
                        dueDate = d
                    } else {
                        hasDeadline = false
                    }
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    focusedField = .title
                }
            }
        }
    }

    @ViewBuilder
    private func priorityPill(_ p: Priority) -> some View {
        let isSelected = (priority == p)

        Button {
            priority = p
        } label: {
            Text(p.rawValue.capitalized)
                .font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isSelected ? Color(.systemGray4) : Color(.systemGray6))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(isSelected ? Color.primary.opacity(0.35) : Color.clear, lineWidth: 1)
                )
                .foregroundStyle(isSelected ? .primary : .secondary)
                .opacity(isSelected ? 1.0 : 0.55)
        }
        .buttonStyle(.plain)
    }
}
