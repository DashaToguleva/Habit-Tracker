import SwiftUI

struct AddHabitView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var habitStore: HabitStore
    @State private var habitName = ""
    
    var body: some View {
        NavigationView {
            Form {
                TextField("Habit Name", text: $habitName)
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let habit = Habit(name: habitName)
                        habitStore.addHabit(habit)
                        dismiss()
                    }
                    .disabled(habitName.isEmpty)
                }
            }
        }
    }
} 