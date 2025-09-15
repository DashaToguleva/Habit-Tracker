import Foundation

struct Habit: Identifiable, Codable {
    var id: UUID
    var name: String
    var completedDates: Set<Date>
    var createdAt: Date
    
    private static let calendar = Calendar.current
    
    init(id: UUID = UUID(), name: String, completedDates: Set<Date> = [], createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.createdAt = Self.calendar.startOfDay(for: createdAt)
        // Initialize completedDates after other properties
        let normalizedDates = completedDates.map { Self.calendar.startOfDay(for: $0) }
        self.completedDates = Set(normalizedDates)
    }
    
    func isCompleted(on date: Date) -> Bool {
        let normalizedDate = Self.calendar.startOfDay(for: date)
        return completedDates.contains { Self.calendar.isDate($0, inSameDayAs: normalizedDate) }
    }
} 