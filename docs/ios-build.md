# iOS Vorbereitung
Nicht gebaut oder getestet. Capacitor 8 als vorläufige Grundlage; Abhängigkeiten und Xcode-Kompatibilität vor Installation prüfen. App-ID ist Platzhalter.

Auf einem geeigneten Mac: npm install, npm run ios:add, npm run ios:sync, npx cap open ios. Lockfile nach geprüfter Installation einchecken. Native Projektdateien nach Generierung prüfen.

Freigabesperren: native sichere Schlüsselablage und Face ID (keine bloße biometrische UI-Sperre), Migration vorhandener Web-Tresore, WebView-Origin und Supabase Redirects, native Lifecycle-Tests, StoreKit 2 und verifizierte Berechtigungen, Kontolöschung, Datenschutzmanifest, App-Icon und Launch Screen, Signierung und TestFlight. Keine Produktionsdaten in ungetestete Builds übernehmen. Apple-Konto erst für erforderliche Signierung/Verteilung einrichten.
