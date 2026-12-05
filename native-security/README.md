# Native security
Device-only Keychain item with biometryCurrentSet and passcode-required accessibility. No biometric templates or network calls. AES key is returned to the local WebView after OS authentication; it is not a non-exportable Secure Enclave key. Password fallback remains. Requires real device tests and independent review.
