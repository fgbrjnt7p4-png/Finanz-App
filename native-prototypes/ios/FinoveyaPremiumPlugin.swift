import Foundation
import Capacitor
import StoreKit

@objc(FinoveyaPremiumPlugin)
public class FinoveyaPremiumPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "FinoveyaPremiumPlugin"
    public let jsName = "FinoveyaPremium"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "offer", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "status", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "purchase", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "restore", returnType: CAPPluginReturnPromise)
    ]
    @MainActor private lazy var store = PremiumStore()
    @MainActor private var busy = false
    @objc func offer(_ call: CAPPluginCall) {
        Task { @MainActor in
            do {
                let product = try await store.product()
                guard let period = product.subscription?.subscriptionPeriod,
                      period.unit == .month, period.value == 1 else {
                    call.reject("Unexpected subscription period"); return
                }
                call.resolve(["name": product.displayName, "price": product.displayPrice, "period": "month"])
            } catch { call.reject("Subscription unavailable") }
        }
    }
    @objc func status(_ call: CAPPluginCall) {
        Task { @MainActor in call.resolve(["active": await store.isActive()]) }
    }
    @objc func purchase(_ call: CAPPluginCall) {
        Task { @MainActor in
            guard !busy else { call.reject("Purchase operation busy"); return }
            busy = true
            defer { busy = false }
            do {
                let product = try await store.product()
                guard let period = product.subscription?.subscriptionPeriod,
                      period.unit == .month, period.value == 1 else {
                    call.reject("Unexpected subscription period"); return
                }
                let state = try await store.purchase()
                switch state {
                case .active: call.resolve(["state":"active"])
                case .pending: call.resolve(["state":"pending"])
                case .cancelled: call.resolve(["state":"cancelled"])
                case .inactive: call.resolve(["state":"inactive"])
                }
            } catch { call.reject("Purchase could not be confirmed") }
        }
    }
    @objc func restore(_ call: CAPPluginCall) {
        Task { @MainActor in
            guard !busy else { call.reject("Purchase operation busy"); return }
            busy = true
            defer { busy = false }
            do { call.resolve(["active": try await store.restore()]) }
            catch { call.reject("Restore could not be confirmed") }
        }
    }
}
