import Foundation
import Capacitor

// Prototype: register explicitly in the native target; never expose to remote pages.
@objc(FinoveyaVaultPlugin)
public class FinoveyaVaultPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "FinoveyaVaultPlugin"
    public let jsName = "FinoveyaVault"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "enroll", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "unlock", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "remove", returnType: CAPPluginReturnPromise)
    ]
    private let queue = DispatchQueue(label: "finoveya.vault.serial")
    private func account(_ call: CAPPluginCall) -> String? {
        guard let value = call.getString("account") else { return nil }
        if value == "local" { return value }
        return UUID(uuidString: value)?.uuidString.lowercased()
    }
    @objc func enroll(_ call: CAPPluginCall) {
        guard let account = account(call), let encoded = call.getString("key"),
              let key = Data(base64Encoded: encoded), key.count == 32 else {
            call.reject("Invalid vault parameters"); return
        }
        queue.async {
            do { try VaultKeyStore().enroll(account: account, key: key); call.resolve() }
            catch { call.reject("Biometric enrollment failed") }
        }
    }
    @objc func unlock(_ call: CAPPluginCall) {
        guard let account = account(call) else { call.reject("Invalid account"); return }
        queue.async {
            do { let key = try VaultKeyStore().unlock(account: account)
                call.resolve(["key": key.base64EncodedString()]) }
            catch { call.reject("Biometric unlock failed") }
        }
    }
    @objc func remove(_ call: CAPPluginCall) {
        guard let account = account(call) else { call.reject("Invalid account"); return }
        queue.async {
            do { try VaultKeyStore().remove(account: account); call.resolve() }
            catch { call.reject("Biometric removal failed") }
        }
    }
}
