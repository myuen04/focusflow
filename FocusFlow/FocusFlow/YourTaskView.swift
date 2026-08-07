//
//  YourTaskView.swift
//  FocusFlow
//
//  Created by Rosie Vasquez on 11/15/25.
//

import SwiftUI

// Task Model
struct TaskItem: Identifiable, Equatable, Codable {
    let id: UUID
    var title: String
    var notes: String
    var dueDate: Date
    var isCompleted: Bool

    init(id: UUID = UUID(), title: String, notes: String, dueDate: Date, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.isCompleted = isCompleted
    }
}

// Main View
struct YourTaskView: View {
    
    @Environment(\.dismiss) var dismiss
    
    @AppStorage("savedTasks") var tasksData: Data = Data()
    
    @State private var tasks: [TaskItem] = []
    
    @State private var showForm = false
    @State private var editingTask: TaskItem? = nil

    var body: some View {
        ZStack {
            // Background
            Color(red: 0.90, green: 0.95, blue: 1)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                HStack {
                    // Back Button
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(width: 44, height: 44)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
                    }

                    Spacer()

                    // Title
                    Text("Your Tasks")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue.opacity(0.8))

                    Spacer()

                    // Add Task button
                    Button {
                        editingTask = nil
                        showForm = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.blue)
                            .frame(width: 44, height: 44)
                            .background(Color.blue.opacity(0.2))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .frame(height: 60)

                if tasks.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "doc.badge.plus")
                            .font(.system(size: 42))
                            .foregroundColor(.gray.opacity(0.7))

                        Text("No Task Yet")
                            .font(.title3)
                            .fontWeight(.semibold)

                        Text("Tap + to add your first task")
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 50)
                }
                // Task List
                else {
                    ScrollView {
                        VStack(spacing: 18) {
                            ForEach(tasks) { task in
                                TaskCardView(
                                    task: task,
                                    onToggle: { toggle(task) },
                                    onEdit: { startEditing(task) },
                                    onDelete: { remove(task) }
                                )
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                    }
                }

                Spacer()
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showForm) {
            TaskForm(
                task: editingTask,
                onSave: { save($0) }
            )
            .onDisappear {
                editingTask = nil
            }
        }
        .onAppear(perform: loadTasks)
        .onChange(of: tasks) { _ in
            saveTasks()
        }
    }

    private func loadTasks() {
        if let decoded = try? JSONDecoder().decode([TaskItem].self, from: tasksData) {
            tasks = decoded
            return
        }
        tasks = []
    }

    private func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            tasksData = encoded
        }
    }

    private func save(_ item: TaskItem) {
        if let index = tasks.firstIndex(where: { $0.id == item.id }) {
            tasks[index] = item
        } else {
            tasks.append(item)
        }
    }

    private func startEditing(_ task: TaskItem) {
        editingTask = task
        showForm = true
    }

    private func remove(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
    }

    private func toggle(_ task: TaskItem) {
        if let i = tasks.firstIndex(of: task) {
            tasks[i].isCompleted.toggle()
        }
    }
}

// Task Card View
struct TaskCardView: View {
    var task: TaskItem
    var onToggle: () -> Void
    var onEdit: () -> Void
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {

                Button(action: onToggle) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 23))
                        .foregroundColor(task.isCompleted ? .blue : .gray)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(task.title)
                        .font(.headline)
                        .strikethrough(task.isCompleted)

                    Text(task.dueDate, style: .date)
                        .font(.subheadline)
                        .foregroundColor(.blue.opacity(0.85))

                    if !task.notes.isEmpty {
                        Text(task.notes)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }

                Spacer()

                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .foregroundColor(.black.opacity(0.75))
                }
                .padding(.trailing, 6)
                .opacity(task.isCompleted ? 0 : 1)

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .gray.opacity(0.25), radius: 6, x: 2, y: 3)
    }
}

// Add/Edit Task Form
struct TaskForm: View {

    @Environment(\.dismiss) private var dismiss

    var task: TaskItem?
    var onSave: (TaskItem) -> Void

    @State private var title = ""
    @State private var notes = ""
    @State private var dueDate = Date()

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {

                TextField("Task Title", text: $title)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(radius: 1)

                DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)

                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(radius: 1)

                Spacer(minLength: 0)

                Button {
                    saveTask()
                } label: {
                    Text(task == nil ? "Add Task" : "Save Changes")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
            }
            .padding()
            .navigationTitle(task == nil ? "New Task" : "Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                if let existing = task {
                    title = existing.title
                    notes = existing.notes
                    dueDate = existing.dueDate
                }
            }
        }
    }

    private func saveTask() {
        guard !title.isEmpty else { return }

        let updated = TaskItem(
            id: task?.id ?? UUID(),
            title: title,
            notes: notes,
            dueDate: dueDate,
            isCompleted: task?.isCompleted ?? false
        )

        onSave(updated)
        dismiss()
    }
}


#Preview {
    YourTaskView()
}
