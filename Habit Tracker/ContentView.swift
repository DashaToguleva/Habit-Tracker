//
//  ContentView.swift
//  Habit Tracker
//
//  Created by Daria Toguleva on 5/12/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var habitStore = HabitStore()
    @State private var showingAddHabit = false
    @State private var selectedTab = 0
    @State private var selectedDate = Calendar.current.startOfDay(for: Date())
    
    private let calendar = Calendar.current
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: selectedDate)
    }
    
    private func moveDate(by days: Int) {
        if let newDate = calendar.date(byAdding: .day, value: days, to: selectedDate) {
            selectedDate = calendar.startOfDay(for: newDate)
        }
    }
    
    var body: some View {
        NavigationView {
            TabView(selection: $selectedTab) {
                // Today's Habits Tab
                List {
                    ForEach(habitStore.habits) { habit in
                        HStack {
                            Text(habit.name)
                            Spacer()
                            Button(action: {
                                habitStore.toggleHabit(habit, on: selectedDate)
                            }) {
                                Image(systemName: habit.isCompleted(on: selectedDate) ? "checkmark.square.fill" : "square")
                                    .foregroundColor(habit.isCompleted(on: selectedDate) ? .green : .gray)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .tabItem {
                    Label("Today", systemImage: "list.bullet")
                }
                .tag(0)
                
                // Charts Tab
                List {
                    ForEach(habitStore.habits) { habit in
                        VStack(alignment: .leading) {
                            HStack {
                                Text(habit.name)
                                    .font(.headline)
                                Spacer()
                                if selectedTab == 1 {
                                    Button(action: {
                                        selectedTab = 0
                                        selectedDate = calendar.startOfDay(for: Date())
                                    }) {
                                        Text("Today")
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                    }
                                }
                            }
                            HabitChartView(habitStore: habitStore, habit: habit)
                                .overlay(
                                    GeometryReader { geometry in
                                        if let dateIndex = dates.firstIndex(where: { calendar.isDate($0, inSameDayAs: selectedDate) }) {
                                            Rectangle()
                                                .stroke(Color.blue, lineWidth: 2)
                                                .frame(width: 30, height: 30)
                                                .offset(x: CGFloat(dateIndex) * 40 - geometry.size.width/2 + 20)
                                        }
                                    }
                                )
                        }
                        .padding(.vertical, 8)
                    }
                }
                .tabItem {
                    Label("Charts", systemImage: "chart.bar.fill")
                }
                .tag(1)
            }
            .navigationTitle(dateString)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if selectedTab == 0 {
                        HStack {
                            Button(action: { moveDate(by: -1) }) {
                                Image(systemName: "chevron.left")
                            }
                            Button(action: { moveDate(by: 1) }) {
                                Image(systemName: "chevron.right")
                            }
                        }
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddHabit = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView(habitStore: habitStore)
            }
        }
    }
    
    private var dates: [Date] {
        let today = calendar.startOfDay(for: Date())
        let startDate = calendar.startOfDay(for: habitStore.firstUseDate)
        let daysBetween = calendar.dateComponents([.day], from: startDate, to: today).day ?? 0
        return Array((0...daysBetween).map { day in
            calendar.date(byAdding: .day, value: day, to: startDate)!
        })
    }
}

#Preview {
    ContentView()
}
