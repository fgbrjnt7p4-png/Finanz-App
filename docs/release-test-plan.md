# Release 4.0 – Abnahmetests (noch nicht ausgeführt)

Nur mit separaten Testkonten und synthetischen Finanzdaten testen. Produktionsdaten nicht löschen.

| Test | Erwartung |
|---|---|
| Registrierung, Bestätigung, Login | Nur bestätigte Konten erhalten Online-Zugang |
| Face ID und App-Wechsel | Wechsel ohne erneuten Login; Neustart erfordert Entsperrung |
| Passwortwechsel und MFA | Alte Online-Anmeldedaten abgelehnt; Tresorpasswort bleibt gültig |
| Cloud manuell und automatisch | Bestätigter Datenstand stimmt mit lokalem Tresor überein |
| Offline während Upload | Keine falsche Erfolgsmeldung; lokale Daten bleiben erhalten |
| Zwei Geräte mit divergierenden Daten | Konfliktmeldung statt stiller Überschreibung |
| Wiederherstellung auf neuem Gerät | Originalpasswort erforderlich; Daten stimmen überein |
| Fremdes Konto / anonymer REST-Zugriff | Keine fremden Sicherungen lesbar oder änderbar |
| Beschädigte Sicherung / falsches Passwort | Kein Überschreiben des lokalen Tresors |
| Eigene Farben und Einstellungen | Speicherung, Suche, Kontrast, iPhone/iPad prüfen |
| Offline-Start und Update | App-Shell verfügbar, kein Datenverlust |
| Kontolöschung | Noch blockiert: serverseitige Reauthentifizierung, MFA, Löschung und Tests erforderlich |

Freigabesperren: unabhängige Sicherheitsprüfung, Datenschutztexte, Kontolöschung, native iOS-Builds, praktische Abnahmetests. Syntaxprüfung allein ist keine Freigabe.
