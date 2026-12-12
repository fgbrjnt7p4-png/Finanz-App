import Foundation
import Capacitor

// Prototype: read-only bridge. No vault keys, purchases or financial data cross it.
@objc(FinoveyaCapabilitiesPlugin)
public class FinoveyaCapabilitiesPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "FinoveyaCapabilitiesPlugin"
    public let jsName = "FinoveyaCapabilities"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "status", returnType: CAPPluginReturnPromise)
    ]
    @objc func status(_ call: CAPPluginCall) {
        call.resolve([
            "platform": "ios",
            "bridgeVersion": 1,
            "nativeVaultEnabled": false,
            "nativeRemindersEnabled": false,
            "nativePurchasesEnabled": false
        ])
    }
}
