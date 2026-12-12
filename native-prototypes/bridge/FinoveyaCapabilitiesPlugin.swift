import Foundation
import Capacitor
import LocalAuthentication
import UserNotifications

// Prototype: read-only bridge. No vault keys, purchases or financial data cross it.
@objc(FinoveyaCapabilitiesPlugin)
public class FinoveyaCapabilitiesPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "FinoveyaCapabilitiesPlugin"
    public let jsName = "FinoveyaCapabilities"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "status", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "reminderPermission", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "requestReminderPermission", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "replaceReminders", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "clearReminders", returnType: CAPPluginReturnPromise)
    ]
    private let scheduler = FinanceReminderScheduler()
    @objc func replaceReminders(_ call: CAPPluginCall) {
        guard let rows = call.getArray("reminders", JSObject.self), rows.count <= 48 else {
            call.reject("Invalid reminder list")
            return
        }
        var reminders: [FinanceReminder] = []
        for row in rows {
            guard let rawID = row["id"] as? String, let id = UUID(uuidString: rawID),
                  let timestamp = row["timestamp"] as? Double, timestamp.isFinite,
                  timestamp > Date().timeIntervalSince1970,
                  timestamp < Date().timeIntervalSince1970 + 366 * 86400,
                  let rawKind = row["kind"] as? String,
                  let kind = FinanceReminder.Kind(rawValue: rawKind) else {
                call.reject("Invalid reminder")
                return
            }
            reminders.append(FinanceReminder(id: id, date: Date(timeIntervalSince1970: timestamp), kind: kind))
        }
        guard Set(reminders.map { $0.id }).count == reminders.count else {
            call.reject("Duplicate reminder")
            return
        }
        Task {
            do {
                try await scheduler.replace(reminders)
                call.resolve(["accepted": reminders.count])
            } catch {
                call.reject("Reminder scheduling failed; schedule may be partially updated")
            }
        }
    }
    @objc func clearReminders(_ call: CAPPluginCall) {
        Task {
            do {
                try await scheduler.clear()
                call.resolve()
            } catch {
                call.reject("Reminder removal failed")
            }
        }
    }
    @objc func requestReminderPermission(_ call: CAPPluginCall) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if error != nil {
                call.reject("Notification permission request failed")
                return
            }
            call.resolve(["granted": granted])
        }
    }
    @objc func reminderPermission(_ call: CAPPluginCall) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            let state: String
            switch settings.authorizationStatus {
            case .authorized: state = "authorized"
            case .denied: state = "denied"
            case .notDetermined: state = "notDetermined"
            case .provisional: state = "provisional"
            case .ephemeral: state = "ephemeral"
            @unknown default: state = "unknown"
            }
            call.resolve(["state": state])
        }
    }
    @objc func status(_ call: CAPPluginCall) {
        let context = LAContext()
        var error: NSError?
        let biometricAvailable = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        call.resolve([
            "biometricAvailable": biometricAvailable,
            "faceIDAvailable": biometricAvailable && context.biometryType == .faceID,
            "platform": "ios",
            "bridgeVersion": 1,
            "nativeVaultEnabled": false,
            "nativeRemindersEnabled": false,
            "nativePurchasesEnabled": false
        ])
    }
}
