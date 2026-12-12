import Foundation
import StoreKit

// Prototype only; product ID must match App Store Connect.
@MainActor
final class PremiumStore {
    static let productID = "com.finanzapp.premium.monthly"
    enum PurchaseState { case active, pending, cancelled, inactive }
    enum StoreError: Error { case unavailable, unverified }
    func product() async throws -> Product {
        guard let product = try await Product.products(for: [Self.productID]).first,
              product.type == .autoRenewable else { throw StoreError.unavailable }
        return product
    }
    func isActive() async -> Bool {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID,
               transaction.revocationDate == nil,
               let expiration = transaction.expirationDate,
               expiration > Date(),
               !transaction.isUpgraded {
                return true
            }
        }
        return false
    }
    func purchase() async throws -> PurchaseState {
        let item = try await product()
        switch try await item.purchase() {
        case .success(let result):
            guard case .verified(let transaction) = result,
                  transaction.productID == Self.productID else { throw StoreError.unverified }
            await transaction.finish()
            return await isActive() ? .active : .inactive
        case .pending: return .pending
        case .userCancelled: return .cancelled
        @unknown default: return .inactive
        }
    }
    func restore() async throws -> Bool {
        try await AppStore.sync()
        return await isActive()
    }
    func observe(_ onChange: @escaping @MainActor (Bool) -> Void) async {
        for await result in Transaction.updates {
            if Task.isCancelled { return }
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID {
                await transaction.finish()
                onChange(await isActive())
            }
        }
    }
}
