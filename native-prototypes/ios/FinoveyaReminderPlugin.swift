import Foundation
import Capacitor

@objc(FinoveyaReminderPlugin)
public class FinoveyaReminderPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "FinoveyaReminderPlugin"
    public let jsName = "FinoveyaReminders"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "requestPermission", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "replace", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "clear", returnType: CAPPluginReturnPromise)
    ]
    private let scheduler = FinanceReminderScheduler()
    @MainActor private var running = false
    @objc func requestPermission(_ call: CAPPluginCall) {
        Task { @MainActor in
            guard !running else { call.reject("Reminder operation busy"); return }
            running = true
            defer { running = false }
            do { call.resolve(["granted": try await scheduler.requestPermission()]) }
            catch { call.reject("Permission request failed") }
        }
    }
    @objc func replace(_ call: CAPPluginCall) {
        guard let rows = call.getArray("reminders", JSObject.self), rows.count <= 256 else {
            call.reject("Invalid reminders"); return
        }
        var reminders: [FinanceReminder] = []
        var ids = Set<UUID>()
        for row in rows {
            guard let raw = row["id"] as? String, let id = UUID(uuidString: raw),
                  ids.insert(id).inserted, let ms = row["timestampMs"] as? Double,
                  ms.isFinite, ms > 0, ms < 4102444800000,
                  let type = row["kind"] as? String, let kind = FinanceReminder.Kind(rawValue: type) else {
                call.reject("Invalid reminder"); return
            }
            reminders.append(FinanceReminder(id: id, date: Date(timeIntervalSince1970: ms / 1000), kind: kind))
        }
        Task { @MainActor in
            guard !running else { call.reject("Reminder operation busy"); return }
            running = true
            defer { running = false }
            do { try await scheduler.replace(reminders); call.resolve() }
            catch { call.reject("Reminder scheduling failed; reconcile before retry") }
        }
    }
    @objc func clear(_ call: CAPPluginCall) {
        Task { @MainActor in
            guard !running else { call.reject("Reminder operation busy"); return }
            running = true
            defer { running = false }
            await scheduler.clear()
            call.resolve()
        }
    }
}
