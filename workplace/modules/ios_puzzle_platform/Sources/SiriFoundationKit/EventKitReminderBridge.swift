#if canImport(EventKit)
import EventKit
import Foundation

public enum ReminderBridgeError: Error, Equatable {
    case userConfirmationRequired
    case invalidTitle
    case permissionDenied
    case noWritableCalendar
}

public actor EventKitReminderBridge {
    private let eventStore = EKEventStore()

    public init() {}

    public static func validatedTitle(_ title: String) throws -> String {
        let normalized = title.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard !normalized.isEmpty, normalized.count <= 200 else {
            throw ReminderBridgeError.invalidTitle
        }
        return normalized
    }

    public func createReminder(title: String, dueDate: Date? = nil, userConfirmed: Bool) async throws -> String {
        let reminderTitle = try Self.validatedTitle(title)
        guard userConfirmed else {
            throw ReminderBridgeError.userConfirmationRequired
        }
        guard try await eventStore.requestFullAccessToReminders() else {
            throw ReminderBridgeError.permissionDenied
        }
        guard let calendar = eventStore.defaultCalendarForNewReminders() else {
            throw ReminderBridgeError.noWritableCalendar
        }

        let reminder = EKReminder(eventStore: eventStore)
        reminder.title = reminderTitle
        reminder.calendar = calendar
        if let dueDate {
            reminder.dueDateComponents = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: dueDate
            )
        }
        try eventStore.save(reminder, commit: true)
        return reminder.calendarItemIdentifier
    }
}
#endif
