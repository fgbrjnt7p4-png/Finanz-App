import Foundation
import UserNotifications

// Prototype: not compiled or connected to the web application.
struct FinanceReminder {
    let id: UUID
    let date: Date
    let kind: Kind
    enum Kind: String {
        case bill, cancellation, subscription, savings
        var title: String {
            switch self {
            case .bill: return "Anstehende Rechnung"
            case .cancellation: return "Kündigungsfrist"
            case .subscription: return "Anstehendes Abonnement"
            case .savings: return "Sparziel-Erinnerung"
            }
        }
    }
}
enum ReminderError: Error { case permissionDenied, invalidSchedule }
actor FinanceReminderScheduler {
    private let center = UNUserNotificationCenter.current()
    private let prefix = "finance.reminder."
    private var changing = false
    func requestPermission() async throws -> Bool {
        try await center.requestAuthorization(options: [.alert, .sound])
    }
    func replace(_ reminders: [FinanceReminder]) async throws {
        guard !changing else { throw ReminderError.invalidSchedule }
        changing = true
        defer { changing = false }
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else { throw ReminderError.permissionDenied }
        let upcoming = reminders.filter { $0.date.timeIntervalSinceNow > 1 }.sorted { $0.date < $1.date }
        let selected = Array(upcoming.prefix(48))
        guard Set(selected.map { $0.id }).count == selected.count else { throw ReminderError.invalidSchedule }
        let pending = await center.pendingNotificationRequests()
        let otherCount = pending.filter { !$0.identifier.hasPrefix(prefix) }.count
        guard otherCount + selected.count <= 64 else { throw ReminderError.invalidSchedule }
        var keep = Set<String>()
        for reminder in selected {
            let id = prefix + reminder.id.uuidString
            let content = UNMutableNotificationContent()
            content.title = "Finoveya-Erinnerung"
            content.body = "Öffne deine Finanz-App für weitere Informationen."
            content.sound = .default
            let delay = reminder.date.timeIntervalSinceNow
            guard delay > 0 else { continue }
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
            try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            keep.insert(id)
        }
        center.removePendingNotificationRequests(withIdentifiers: pending.filter { $0.identifier.hasPrefix(prefix) && !keep.contains($0.identifier) }.map { $0.identifier })
    }
    func clear() async throws {
        guard !changing else { throw ReminderError.invalidSchedule }
        changing = true
        defer { changing = false }
        let pending = await center.pendingNotificationRequests()
        center.removePendingNotificationRequests(withIdentifiers: pending.filter { $0.identifier.hasPrefix(prefix) }.map { $0.identifier })
        let delivered = await center.deliveredNotifications()
        center.removeDeliveredNotifications(withIdentifiers: delivered.filter { $0.request.identifier.hasPrefix(prefix) }.map { $0.request.identifier })
    }
}
