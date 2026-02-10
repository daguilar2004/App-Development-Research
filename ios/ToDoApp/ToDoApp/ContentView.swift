import SwiftUI

struct ContentView: View {
    @StateObject private var store = TaskStore()
    @State private var showingCreate = false
    @State private var editing: Todo?

    var body: some View {
        ZStack {
            // True night background
            Color.black.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 14) {

                VStack(alignment: .leading, spacing: 6) {
                    Text("Task Manager")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(.white)

                    Text("\(store.totalCount) total tasks • \(store.completedCount) completed")
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)

                if let err = store.errorMessage, !err.isEmpty {
                    Text(err)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.red)
                        .padding(.horizontal)
                }

                HStack(spacing: 12) {
                    Button {
                        showingCreate = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "plus")
                            Text("Create Task")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(SolidPillButton())

                    Menu {
                        ForEach(SortOption.allCases) { opt in
                            Button {
                                Task { await store.setSort(opt) }
                            } label: {
                                HStack {
                                    Text(opt.rawValue)
                                    if store.sort == opt { Image(systemName: "checkmark") }
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "line.3.horizontal.decrease")
                                .foregroundStyle(.secondary)
                            Text(store.sort.rawValue)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .frame(width: 240)
                    }
                }
                .padding(.horizontal)

                ScrollView {
                    if store.todos.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "checklist")
                                .font(.system(size: 40))
                                .foregroundStyle(.secondary)
                            Text("No tasks yet")
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text("Tap “Create Task” to add your first one.")
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                        .padding(.horizontal)
                    } else {
                        VStack(spacing: 14) {
                            ForEach(store.todos) { todo in
                                TodoCard(
                                    todo: todo,
                                    onToggle: { Task { await store.toggle(todo) } },
                                    onEdit: { editing = todo },
                                    onDelete: { Task { await store.delete(todo) } }
                                )
                                .opacity(todo.completed ? 0.45 : 1)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 18)
                    }
                }
            }
            .padding(.top, 10)
        }
        .onAppear { Task { await store.load() } }
        .sheet(isPresented: $showingCreate) {
            TodoForm(title: "Create Task", initial: nil) { title, notes, due, pri in
                Task { await store.add(title: title, notes: notes, dueDate: due, priority: pri) }
            }
        }
        .sheet(item: $editing) { todo in
            TodoForm(title: "Edit Task", initial: todo) { title, notes, due, pri in
                Task { await store.update(todo, title: title, notes: notes, dueDate: due, priority: pri) }
            }
        }
    }
}

struct TodoCard: View {
    let todo: Todo
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: todo.completed ? "checkmark.square.fill" : "square")
                    .font(.system(size: 18))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)

            VStack(alignment: .leading, spacing: 6) {
                Text(todo.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    .strikethrough(todo.completed)

                Text(todo.notes ?? "")
                    .foregroundStyle(.secondary)

                if let due = todo.dueDate {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                            .foregroundStyle(.secondary)
                        Text(due.formatted(date: .abbreviated, time: .shortened))
                            .foregroundStyle(.secondary)
                    }
                    .font(.system(size: 14))
                    .padding(.top, 2)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 10) {
                PriorityPill(priority: todo.priority)

                HStack(spacing: 14) {
                    Button(action: onEdit) { Image(systemName: "pencil") }
                        .foregroundStyle(.secondary)

                    Button(action: onDelete) { Image(systemName: "trash") }
                        .foregroundStyle(.red)
                }
                .font(.system(size: 16))
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.06)) // dark glass look
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct PriorityPill: View {
    let priority: Priority

    private var bg: Color {
        switch priority {
        case .high: return Color(.systemRed).opacity(0.20)
        case .medium: return Color(.systemOrange).opacity(0.20)
        case .low: return Color(.systemGreen).opacity(0.20)
        }
    }

    private var fg: Color {
        switch priority {
        case .high: return Color(.systemRed)
        case .medium: return Color(.systemOrange)
        case .low: return Color(.systemGreen)
        }
    }

    var body: some View {
        Text(priority.rawValue.capitalized)
            .font(.system(size: 13, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(bg)
            .foregroundStyle(fg)
            .clipShape(Capsule())
    }
}

struct SolidPillButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white)
            .padding(.vertical, 6)
            .padding(.horizontal, 18)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(configuration.isPressed ? 0.14 : 0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
    }
}
