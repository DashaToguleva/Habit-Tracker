import Foundation
import SwiftUI

@MainActor
class HabitStore: ObservableObject {
    @Published private(set) var habits: [Habit] = []
    @Published private(set) var firstUseDate: Date
    
    private let saveKey = "SavedHabits"
    private let firstUseDateKey = "FirstUseDate"
    private static let calendar = Calendar.current
    
    init() {
        // Load or initialize first use date
        if let savedDate = UserDefaults.standard.object(forKey: firstUseDateKey) as? Date {
            print("Loading saved first use date: \(savedDate)")
            self.firstUseDate = Self.calendar.startOfDay(for: savedDate)
        } else {
            let now = Date()
            print("Setting new first use date: \(now)")
            self.firstUseDate = Self.calendar.startOfDay(for: now)
            UserDefaults.standard.set(self.firstUseDate, forKey: firstUseDateKey)
        }
        
        print("Final first use date: \(self.firstUseDate)")
        loadHabits()
    }
    
    func addHabit(_ habit: Habit) {
        print("Adding new habit: \(habit.name)")
        // Create a new habit with an empty set of completed dates
        let newHabit = Habit(id: habit.id, name: habit.name, completedDates: [], createdAt: habit.createdAt)
        habits.append(newHabit)
        saveHabits()
    }
    
    func toggleHabit(_ habit: Habit, on date: Date) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            var updatedHabit = habit
            
            // Normalize the date to start of day to ensure consistent comparison
            let normalizedDate = Self.calendar.startOfDay(for: date)
            
            print("\nToggling habit '\(habit.name)' for date: \(normalizedDate)")
            print("Current completed dates:")
            updatedHabit.completedDates.forEach { d in
                print("- \(d)")
            }
            
            // Find any date that matches the normalized date
            if let matchingDate = updatedHabit.completedDates.first(where: { Self.calendar.isDate($0, inSameDayAs: normalizedDate) }) {
                print("Removing date: \(matchingDate)")
                updatedHabit.completedDates.remove(matchingDate)
            } else {
                print("Adding date: \(normalizedDate)")
                updatedHabit.completedDates.insert(normalizedDate)
            }
            
            // Update the habit in the array
            habits[index] = updatedHabit
            
            // Save immediately after any change
            saveHabits()
            
            // Debug print all dates for this habit after update
            print("Updated dates for habit '\(habit.name)':")
            updatedHabit.completedDates.forEach { date in
                print("- \(date)")
            }
            print("")
        }
    }
    
    private func saveHabits() {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(habits)
            UserDefaults.standard.set(data, forKey: saveKey)
            print("\nSuccessfully saved habits:")
            habits.forEach { habit in
                print("Habit '\(habit.name)' dates:")
                habit.completedDates.forEach { date in
                    print("- \(date)")
                }
            }
        } catch {
            print("Error saving habits: \(error)")
        }
    }
    
    private func loadHabits() {
        if let data = UserDefaults.standard.data(forKey: saveKey) {
            do {
                let decoder = JSONDecoder()
                let loadedHabits = try decoder.decode([Habit].self, from: data)
                
                // Normalize all dates after loading
                habits = loadedHabits.map { habit in
                    var normalizedHabit = habit
                    // Only keep dates that were explicitly marked as complete
                    normalizedHabit.completedDates = Set(habit.completedDates.map { Self.calendar.startOfDay(for: $0) })
                    return normalizedHabit
                }
                
                print("\nSuccessfully loaded habits:")
                habits.forEach { habit in
                    print("Habit '\(habit.name)' dates:")
                    habit.completedDates.forEach { date in
                        print("- \(date)")
                    }
                }
            } catch {
                print("Error loading habits: \(error)")
                // If there's an error loading, start with empty habits
                habits = []
            }
        }
    }
} 