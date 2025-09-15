import SwiftUI

struct HabitChartView: View {
    @ObservedObject var habitStore: HabitStore
    let habit: Habit
    
    private static let calendar = Calendar.current
    
    private var dates: [Date] {
        let today = Self.calendar.startOfDay(for: Date())
        
        // Find the earliest completion date for this specific habit
        let earliestDate = habit.completedDates.min() ?? today
        
        // Ensure we have a valid date range
        let startDate = min(earliestDate, today)
        let endDate = max(earliestDate, today)
        
        // Calculate the number of days between dates
        let daysBetween = Self.calendar.dateComponents([.day], from: startDate, to: endDate).day ?? 0
        
        // Create array of dates from start to end
        let dates = Array((0...daysBetween).map { day in
            Self.calendar.date(byAdding: .day, value: day, to: startDate)!
        })
        
        // Debug print
        print("Chart dates for habit '\(habit.name)':")
        print("Start date: \(startDate)")
        print("End date: \(endDate)")
        print("Number of days to show: \(daysBetween + 1)")
        print("All completed dates for this habit:")
        habit.completedDates.forEach { date in
            print("- \(date)")
        }
        print("Dates in chart:")
        dates.forEach { date in
            print("- \(date) (completed: \(habit.isCompleted(on: date)))")
        }
        
        return dates
    }
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(dates, id: \.self) { date in
                    VStack {
                        Text(Self.calendar.shortWeekdaySymbols[Self.calendar.component(.weekday, from: date) - 1])
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Text("\(Self.calendar.component(.day, from: date))")
                            .font(.caption)
                        
                        Button(action: {
                            print("Toggling date in chart: \(date)")
                            habitStore.toggleHabit(habit, on: date)
                        }) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    .frame(width: 30, height: 30)
                                
                                if habit.isCompleted(on: date) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.green)
                                        .frame(width: 30, height: 30)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(width: 40)
                }
            }
            .padding()
        }
    }
} 
