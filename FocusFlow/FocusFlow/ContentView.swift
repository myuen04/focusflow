//
//  ContentView.swift
//  FocusFlow
//
//  Created by Rosie Vasquez on 11/10/25.
//

import SwiftUI

struct ContentView: View {
    
    @AppStorage("savedTasks") var tasksData: Data = Data()
    @AppStorage("todaySessionCount") var todayFocusSessionCount: Int = 0
    
    // Logic for Task Subtitle
    var pendingTaskCount: Int {
        if let decodedTasks = try? JSONDecoder().decode([TaskItem].self, from: tasksData) {
            return decodedTasks.filter {!$0.isCompleted}.count
        }
        return 0
    }
    
    var taskSubtitle: String {
        let count = pendingTaskCount
            if count == 0 {
                return "0 tasks pending"
            } else if count == 1 {
                return "1 task pending"
            } else {
                return "\(count) tasks pending"
            }
    }
    
    // Logic for Focus Sessions Subtitle
    var focusSubtitle: String {
        let count = todayFocusSessionCount
        if count == 0 {
            return "0 sessions completed today"
        } else if count == 1 {
            return "1 session completed today"
        } else {
            return "\(count) sessions completed today"
        }
    }
    
    var body: some View {
        NavigationStack {
            
            ScrollView {
                VStack(spacing: 50) {
                    
                    VStack {
                        // Title
                        Text("FocusFlow")
                            .font(.largeTitle)
                            .bold()
                            .foregroundColor(Color.blue.opacity(0.8))
                        
                        Text("Stay Organized and Focused")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding()
                    
                    // 1. Your Task Button
                    NavigationLink(destination: YourTaskView()) {
                        HomeCardView(icon: "list.bullet.clipboard", iconColor: .blue, title: "Your Task", subtitle: taskSubtitle)
                    }
                    .buttonStyle(.plain)
                    
                    // 2. Daily Goals Button
                    NavigationLink(destination: DailyGoals()) {
                        HomeCardView(icon: "target", iconColor: .green, title: "Daily Goals", subtitle: "set your goals")
                    }
                    .buttonStyle(.plain)
                    
                    // 3. Focus Mode Button
                    NavigationLink(destination: FocusModeView()) {
                        HomeCardView(icon: "alarm.fill", iconColor: .pink, title: "Focus Mode", subtitle: focusSubtitle)
                    }
                    .buttonStyle(.plain)

                    // 4. Stats Button
                    NavigationLink(destination: StatsView()) {
                        HomeCardView(icon: "chart.bar.fill", iconColor: .orange, title: "Daily Stats", subtitle: "view your progress")
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
            .background(
                Color(red: 0.90, green: 0.95, blue: 1)
                    .ignoresSafeArea()
            )
            
        } // NavigationStack
    } // body
} // ContentView

// subview for the homecard buttons
struct HomeCardView: View {
    var icon: String
    var iconColor: Color
    var title: String
    var subtitle: String

    var body: some View {
        HStack {
            // Icon Background
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(iconColor.opacity(0.2))
                    .frame(width: 60, height: 60)
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(iconColor)
            }
            
            // Text Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.black)

                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            Spacer()

            // Arrow Icon
            Image(systemName: "chevron.right")
                .font(.system(size: 20))
                .foregroundColor(.gray)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.15), radius: 10)
        )
    }
}

#Preview {
    ContentView()
}
