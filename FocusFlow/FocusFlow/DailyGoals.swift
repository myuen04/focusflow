//
//  DailyGoals.swift
//  FocusFlow
//
//  Created by Rosie Vasquez on 11/15/25.
//

import SwiftUI

// Goal Model
struct DailyGoalItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var currentProgress: Int = 0
    var targetProgress: Int
    
    var isCompleted: Bool {
        currentProgress >= targetProgress
    }
}

// Main View
struct DailyGoals: View {
    
    @Environment(\.dismiss) var dismiss
    @AppStorage("dailyGoalsData") var goalsData: Data = Data()
    
    @State private var goals: [DailyGoalItem] = [] // Use the new model name
    @State private var showingGoalForm = false

    var body: some View {
        ZStack {
            // Background color
            Color(red: 0.90, green: 0.95, blue: 1.0)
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
                    Text("Daily Goals")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)

                    Spacer()

                    // Add Goal Button
                    Button {
                        showingGoalForm = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.green)
                            .frame(width: 44, height: 44)
                            .background(Color.green.opacity(0.25))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .frame(height: 60)

                if goals.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "target")
                            .font(.system(size: 42))
                            .foregroundColor(.gray.opacity(0.7))

                        Text("Set Your Goals")
                            .font(.title3)
                            .fontWeight(.semibold)

                        Text("Tap + to add a new goal")
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 50)
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach($goals) { $goal in
                                GoalCardView(goal: $goal, onDelete: { remove(goal) })
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 15)
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showingGoalForm) {
            GoalForm(onSave: saveGoal)
        }
        .onAppear(perform: loadGoals)
        .onChange(of: goals) { _ in saveGoals() }
    }

    private func loadGoals() {
        if let decoded = try? JSONDecoder().decode([DailyGoalItem].self, from: goalsData) {
            goals = decoded
            return
        }
        goals = []
    }

    private func saveGoals() {
        if let encoded = try? JSONEncoder().encode(goals) {
            goalsData = encoded
        }
    }

    private func saveGoal(_ goal: DailyGoalItem) {
        goals.append(goal)
    }
    
    private func remove(_ goal: DailyGoalItem) {
        goals.removeAll { $0.id == goal.id }
    }
}

struct GoalCardView: View {
    
    @Binding var goal: DailyGoalItem
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            // Goal Title and Delete Button
            HStack {
                Text(goal.title)
                    .font(.headline)
                    .strikethrough(goal.isCompleted)
                    .foregroundColor(.black.opacity(0.85))
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
            
            // Progress Bar and Text
            HStack {
                
                // Progress Bar
                ProgressView(value: Double(goal.currentProgress), total: Double(goal.targetProgress))
                    .progressViewStyle(LinearProgressViewStyle(tint: goal.isCompleted ? .green : .orange))
                
                // Progress Text
                Text("\(goal.currentProgress) / \(goal.targetProgress)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.gray)
                
                // Increment Button
                if !goal.isCompleted {
                    Button {
                        goal.currentProgress += 1
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.green)
                            .font(.title2)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 3)
    }
}

struct GoalForm: View {
    
    @Environment(\.dismiss) var dismiss
    
    var onSave: (DailyGoalItem) -> Void
    
    @State private var title: String = ""
    @State private var targetProgress: Int = 1
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                
                TextField("Goal Title", text: $title)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(8)
                
                Stepper(value: $targetProgress, in: 1...100) {
                    Text("Target Steps: **\(targetProgress)**")
                }
                .padding(.horizontal)
                
                Spacer()
                
                Button {
                    saveNewGoal()
                } label: {
                    Text("Save Goal")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                }
                .disabled(title.isEmpty)
            }
            .padding()
            .navigationTitle("Set New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
    
    private func saveNewGoal() {
        let newGoal = DailyGoalItem(
            title: title,
            currentProgress: 0,
            targetProgress: targetProgress
        )
        onSave(newGoal)
        dismiss()
    }
}

#Preview {
    DailyGoals()
}
