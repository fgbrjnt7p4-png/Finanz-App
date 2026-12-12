import Foundation
import Security
import LocalAuthentication

// Native prototype. Not yet wired to Capacitor or compiled.
enum VaultKeyError: Error { case invalidInput, accessControl, status(OSStatus), invalidData }
struct VaultKeyStore {
    private let service = "com.finanzapp.vault.biometry"
    private func validAccount(_ account: String) -> Bool {
        account == "local" || UUID(uuidString: account) != nil
    }
    private func query(_ account: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }
    func enroll(account: String, key: Data) throws {
        guard validAccount(account), key.count == 32 else { throw VaultKeyError.invalidInput }
        var error: Unmanaged<CFError>?
        guard let control = SecAccessControlCreateWithFlags(nil, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly, .biometryCurrentSet, &error) else { throw VaultKeyError.accessControl }
        var q = query(account)
        q[kSecAttrAccessControl as String] = control
        q[kSecValueData as String] = key
        let status = SecItemAdd(q as CFDictionary, nil)
        guard status == errSecSuccess else { throw VaultKeyError.status(status) }
    }
    func unlock(account: String) throws -> Data {
        guard validAccount(account) else { throw VaultKeyError.invalidInput }
        let context = LAContext()
        context.localizedReason = "Finanztresor entsperren"
        defer { context.invalidate() }
        var q = query(account)
        q[kSecUseAuthenticationContext as String] = context
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(q as CFDictionary, &result)
        guard status == errSecSuccess else { throw VaultKeyError.status(status) }
        guard let data = result as? Data, data.count == 32 else { throw VaultKeyError.invalidData }
        return data
    }
    func remove(account: String) throws {
        guard validAccount(account) else { throw VaultKeyError.invalidInput }
        let status = SecItemDelete(query(account) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw VaultKeyError.status(status) }
    }
}
