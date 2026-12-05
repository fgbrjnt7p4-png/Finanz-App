import Foundation
import Capacitor
import Security
import LocalAuthentication

@objc(FinanceNativeSecurityPlugin)
public class FinanceNativeSecurityPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "FinanceNativeSecurityPlugin"
    public let jsName = "FinanceNativeSecurity"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "status", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "enroll", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "unlock", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "remove", returnType: CAPPluginReturnPromise)
    ]
    private let queue = DispatchQueue(label: "finance.security.local")
    private func query() -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: "app.meinefinanzen.local.vault",
         kSecAttrAccount as String: "biometric-key",
         kSecAttrSynchronizable as String: false]
    }
    @objc func status(_ call: CAPPluginCall) {
        let context = LAContext()
        var error: NSError?
        let available = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        call.resolve(["available": available, "type": context.biometryType == .faceID ? "Face ID" : "Touch ID"])
    }
    @objc func enroll(_ call: CAPPluginCall) {
        guard let encoded = call.getString("key"), let key = Data(base64Encoded: encoded), key.count == 32,
              let salt = call.getString("salt"), let saltBytes = Data(base64Encoded: salt), saltBytes.count == 16 else {
            call.reject("Ungültiger Tresorschlüssel"); return
        }
        queue.async {
            let context = LAContext()
            var error: NSError?
            guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
                call.reject("Biometrie nicht verfügbar"); return
            }
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Finanztresor biometrisch schützen") { success, _ in
                guard success else { call.reject("Authentifizierung abgebrochen"); return }
                self.queue.async {
                    guard let access = SecAccessControlCreateWithFlags(nil, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly, .biometryCurrentSet, nil) else {
                        call.reject("Schlüsselschutz nicht verfügbar"); return
                    }
                    var q = self.query()
                    q[kSecAttrAccessControl as String] = access
                    q[kSecValueData as String] = saltBytes + key
                    let deleted = SecItemDelete(self.query() as CFDictionary)
                    guard deleted == errSecSuccess || deleted == errSecItemNotFound else { call.reject("Alter Schlüssel konnte nicht entfernt werden"); return }
                    let result = SecItemAdd(q as CFDictionary, nil)
                    guard result == errSecSuccess else { call.reject("Schlüsselbund konnte nicht speichern"); return }
                    call.resolve()
                }
            }
        }
    }
    @objc func unlock(_ call: CAPPluginCall) {
        guard let salt = call.getString("salt"), let expected = Data(base64Encoded: salt), expected.count == 16 else {
            call.reject("Ungültiger Tresor"); return
        }
        queue.async {
            let context = LAContext()
            context.localizedReason = "Finanztresor entsperren"
            context.localizedFallbackTitle = ""
            var q = self.query()
            q[kSecUseAuthenticationContext as String] = context
            q[kSecReturnData as String] = true
            q[kSecMatchLimit as String] = kSecMatchLimitOne
            var item: CFTypeRef?
            let result = SecItemCopyMatching(q as CFDictionary, &item)
            guard result == errSecSuccess, let bytes = item as? Data, bytes.count == 48,
                  Data(bytes.prefix(16)) == expected else {
                call.reject("Biometrische Entsperrung nicht möglich. Passwort verwenden."); return
            }
            call.resolve(["key": Data(bytes.suffix(32)).base64EncodedString()])
        }
    }
    @objc func remove(_ call: CAPPluginCall) {
        queue.async {
            let result = SecItemDelete(self.query() as CFDictionary)
            guard result == errSecSuccess || result == errSecItemNotFound else { call.reject("Schlüssel konnte nicht gelöscht werden"); return }
            call.resolve()
        }
    }
}
