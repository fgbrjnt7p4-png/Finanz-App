# Finanz-App
Kostenloser persönlicher Finanzassistent für Ausgaben, Budgets und Sparziele.

## Freigabetests: Anmeldung und iOS

Vor einer Veröffentlichung auf einem echten iPhone mit einem separaten Testkonto und Testdaten prüfen:

- [ ] Registrierung, Bestätigungslink in Safari und anschließende Anmeldung.
- [ ] Neue Anmeldung öffnet den Tresor ohne zusätzliche biometrische Abfrage, sofern das Kontopasswort den Tresor entsperrt.
- [ ] App schließen und erneut öffnen: gemerktes Konto mit Tresorpasswort oder eingerichtetem Passkey entsperren.
- [ ] Abgebrochene Biometrie erlaubt weiterhin die Passwort-Eingabe.
- [ ] Passwort-Reset: neues Kontopasswort funktioniert; bisheriges Tresorpasswort bleibt gültig.
- [ ] Offline-Zugriff auf vorhandenen lokalen Tresor; keine unbestätigte Cloud-Sicherung als erfolgreich anzeigen.
- [ ] Kontowechsel trennt die lokalen Tresore; keine Daten des vorherigen Kontos sichtbar.
- [ ] Zwei-Faktor-Anmeldung mit gültigem, falschem und abgebrochenem Code prüfen.
- [ ] Cloud-Wiederherstellung ausschließlich mit Testdaten und vorheriger lokaler Sicherung prüfen.
- [ ] Kontolöschung erst nach Freigabe und Prüfung der Serverfunktion als verfügbar bezeichnen.

### Lokale technische Prüfung

`npm ci`, anschließend `npm run check` und `npm run build`. Für ein vorhandenes iOS-Projekt `npm run ios:sync` ausführen. Statische Prüfungen ersetzen weder Gerätetests noch eine Sicherheitsprüfung. Keine echten Zugangsdaten oder Finanzdaten in Testprotokollen speichern.

## Änderungen nach Version 3.4.11

- Offline-Fallback bei temporären HTTP-Serverfehlern.
- Zusätzliche Manifest- und Offline-Asset-Prüfungen.
- Einheitliche öffentliche HTTPS-Adresse für Registrierung und Passwort-Reset.
- Erneuter Versand der Bestätigungs-E-Mail.
- Verbesserte E-Mail-Eingabe, zugängliche Statusmeldungen und deutsche Authentifizierungsfehler.
- Offline-Hinweise vor E-Mail-Anfragen.

Zwischenprüfung: 53 Inline-JavaScript-Blöcke syntaktisch geprüft, keine doppelten literalen HTML-IDs gefunden. Vollständiger Build, Supabase-Integration und iPhone-Gerätetests stehen noch aus. Die öffentliche Callback-Adresse muss in Supabase freigegeben sein.
