# Version 3.0 – iOS foundation

Development branch ios-v3; main remains the production web app. Capacitor bundles the existing UI and PDF engine locally. No remote server URL is configured. The first cloud build is unsigned and targets the simulator; it is not an installable iPhone release.

## Next steps
1. Connect the repository to Codemagic, select ios-v3, run ios-unsigned.
2. Review compile output and dependency versions. Commit a verified lockfile and generated native project after validation.
3. Implement native Keychain storage and LocalAuthentication with user-presence protection, password fallback and migration tests. WebAuthn PRF in WKWebView is not assumed to work. Until then use the existing password vault.
4. Implement native background privacy shield and verify offline PDF, export/share, safe areas, data deletion, backups and no financial network traffic on real devices.
5. Choose final unique bundle ID, app name, icon, privacy manifest and backup policy. Review App Store privacy disclosures and legal notice.
6. Apple Developer membership and signing credentials are required for TestFlight; configure secrets in the build service, never in GitHub source.
7. Existing Safari localStorage does not automatically transfer into the native sandbox. Use encrypted export/import and test it before migration.

No claim of App Store readiness, native biometric integration, or completed device testing at this stage.
