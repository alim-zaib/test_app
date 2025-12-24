import Foundation

extension Date {
    func dayBounds(calendar: Calendar = .current) -> (start: Date, end: Date) {
        let start = calendar.startOfDay(for: self)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(24 * 60 * 60)
        return (start, end)
    }
}
