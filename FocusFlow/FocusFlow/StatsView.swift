//
//  StatsView.swift
//  FocusFlow
//
//  Created by Rosie Vasquez on 11/16/25.
//

import SwiftUI

struct StatsView: View {
    @AppStorage("savedTasks") var tasksData: Data = Data()
    @AppStorage("todaySessionCount") var todayFocusSessionCount: Int = 0
    @AppStorage("dailyGoalsData") var dailyGoalsData: Data = Data()
    
    var completedTaskCount: Int {
        if let decodedTasks = try? JSONDecoder().decode([TaskItem].self, from: tasksData) {
            return decodedTasks.filter { $0.isCompleted }.count
        }
        return 0
    }
    
    var completedGoalCount: Int {
        if let decodedGoals = try? JSONDecoder().decode([DailyGoalItem].self, from: dailyGoalsData) {
            return decodedGoals.filter { $0.isCompleted }.count
        }
        return 0
    }

    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color(red: 0.90, green: 0.95, blue: 1)
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    
                    Text("Today's Progress")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.blue.opacity(0.85))
                        .padding(.top, 20)

                    // Card Grid for Metrics
                    HStack(spacing: 15) {
                        StatCardView(
                            count: completedTaskCount, 
                            title: "Tasks Completed",
                            iconName: "checkmark.square.fill",
                            color: .blue
                        )
                        
                        StatCardView(
                            count: completedGoalCount,
                            title: "Goals Checked",
                            iconName: "target",
                            color: .green
                        )
                    }
                    .padding(.horizontal)
                    
                    // Focus Sessions Card
                    StatCardView(
                        count: todayFocusSessionCount,
                        title: "Focus Sessions Done",
                        iconName: "clock.fill",
                        color: .pink
                    )
                    .padding(.horizontal)

                    Spacer()
                    
                    VStack(spacing: 4) {
                        Text("Data is reset daily at midnight.")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text("Keep up the great work!")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.gray)
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct StatCardView: View {
    let count: Int
    let title: String
    let iconName: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            // Icon
            Image(systemName: iconName)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(color)
                .padding(8)
                .background(color.opacity(0.15))
                .clipShape(Circle())
            
            // Count
            Text("\(count)")
                .font(.system(size: 40, weight: .heavy))
                .foregroundColor(.primary)
            
            // Title
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.gray)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    StatsView()
}
