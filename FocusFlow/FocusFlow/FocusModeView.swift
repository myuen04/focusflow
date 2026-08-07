//
// FocusModeView.swift
// TimeManagementApp
//
// Created by Rosie Vasquez on 11/15/25.
//

import SwiftUI

struct FocusModeView: View {
    private var timer: PomodoroTimer = PomodoroTimer(workInSeconds: 25 * 60, breakInSeconds: 5 * 60)
    @AppStorage("todaySessionCount") var todaySessionCount: Int = 0
        
    var body: some View {
        ZStack {
            // Background
            Color(red: 0.88, green: 0.95, blue: 1.0)
                .ignoresSafeArea()

            VStack(spacing: 24) {

                // Top Bar
                Text("Focus Mode")
                    .font(.system(size: 20, weight: .semibold))
                    .padding(.top, 1)

                // Today's session card
                VStack(spacing: 6) {
                    Text("Today’s Sessions")
                        .font(.system(size: 16, weight: .semibold))

                    // Displays the Session Count
                    Text("\(todaySessionCount)")
                        .foregroundColor(.pink)
                        .font(.system(size: 30, weight: .bold))
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 3)
                .padding(.horizontal)

                // Timer Card
                VStack(spacing: 16) {
                    ZStack {
                        // Outer Circle
                        Circle()
                            .stroke(Color.gray.opacity(0.3), lineWidth: 10)
                            .frame(width: 200, height: 200)
                        
                        Circle()
                            .trim(from: 0, to: timer.fractionPassed)
                            .stroke(
                                Color(red: 0.85, green: 0.2, blue: 0.5),
                                style: StrokeStyle(lineWidth: 10, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .frame(width: 200, height: 200)
                            .animation(.easeInOut(duration: 0.25), value: timer.fractionPassed)
                        

                        VStack(spacing: 6) {
                            Text("\(timer.secondsLeftString)")
                                .font(.system(size: 32, weight: .semibold))

                            Text(timer.mode == .work ? "Focusing" : "Break Time")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 3)
                .padding(.horizontal)

                // buttons
                HStack(spacing: 40) {

                    // Check Button
                    Button(action: {
                        if timer.state != .idle {
                            todaySessionCount += 1
                            timer.reset()
                        }
                    }){
                        ZStack {
                            Circle()
                                .fill(Color(red: 0.77, green: 0.83, blue: 0.92))
                                .frame(width: 60, height: 60)

                            Image(systemName: "checkmark")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.black.opacity(0.7))
                        }
                    }

                    // Play/Pause Button
                    Button(action: {
                        if timer.state == .idle {
                            timer.start()
                        } else if timer.state == .running {
                            timer.pause()
                        } else if timer.state == .paused {
                            timer.resume()
                        }
                    })
                    {
                        ZStack {
                            Circle()
                                .fill(Color(red: 0.85, green: 0.2, blue: 0.5))
                                .frame(width: 60, height: 60)

                            Image(systemName:
                                timer.state == .running ? "pause.fill" :
                                timer.state == .paused  ? "play.fill" :
                                "play.fill"
                            )
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.top, 8)

                Spacer()

                // Footer Text
                VStack(spacing: 4) {
                    Text("25-minute Pomodoro sessions")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Stay focused and take breaks between sessions")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 24)
            }
        }

    }
}

#Preview {
    FocusModeView()
}
