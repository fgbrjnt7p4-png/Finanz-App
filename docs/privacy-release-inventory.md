# Finoveya – Datenschutzinventar (Entwurf)
Nicht zur Veröffentlichung freigegeben. Keine abschließende Rechtsberatung oder App-Store-Deklaration.

| Daten / Verarbeitung | Ort / Empfänger | Zweck | Vor Freigabe prüfen |
|---|---|---|---|
| Finanzdaten, Transaktionen, Ziele | lokaler verschlüsselter Tresor | Finanzorganisation | lokale Löschung, Exporte, Gerätebackups |
| E-Mail, Konto-ID, Authentifizierung | Supabase | optionales Online-Konto | Region, Verträge, Protokolle, Fristen |
| Verschlüsselter Tresor, Revision, Zeitstempel | Supabase | optionale Sicherung | Zugriffsschutz, Löschung, Backups, Aufbewahrung |
| E-Mail-Versand | Brevo über Auth-Dienst | Bestätigung, Wiederherstellung | Empfänger, Metadaten, Protokolle, Fristen |
| Webhosting und Verbindungsdaten | GitHub Pages | Bereitstellung Web-App | tatsächliche Logs und Transfers |
| Biometrische Freigabe | Geräte-/Browserfunktion | Tresorentsperrung | keine biometrischen Rohdaten in App; native Implementierung testen |
| Lokale Erinnerungen | iOS (geplant) | Zahlungshinweise | Berechtigungen, Sperrbildschirm, Löschung |
| Kaufstatus | Apple StoreKit (geplant) | Premium | tatsächliche Transaktionsdaten, Verknüpfung, Aufbewahrung |

## App Store
Vor Abgabe tatsächlichen nativen Build und sämtliche SDKs prüfen. Datentypen, Verknüpfung mit Identität, Zwecke, Tracking, erforderliche Privacy-Manifeste und Required Reason APIs anhand tatsächlicher Implementierung und aktueller Apple-Vorgaben bestimmen. Verschlüsselung allein begründet keine pauschale Ausnahme von Offenlegung. Keine Werbung oder Tracking geplant; Netzwerkverkehr und SDKs vor dieser Aussage prüfen. Öffentliche Datenschutz- und Support-URLs erforderlich prüfen.

## Betreiberentscheidungen
Name/Rechtsform, ladungsfähige Anschrift, Support- und Datenschutzkontakt, Zielmärkte, Aufbewahrungsfristen, Dienstleisterverträge, Rechtsgrundlagen und Löschprozess. Keine privaten Daten im öffentlichen Repository ablegen, bevor Veröffentlichung ausdrücklich abgestimmt ist.
## Markenprüfung
Finoveya ist Arbeitsname. DPMAregister, EUIPO/TMview, ähnliche Zeichen und einschlägige Waren/Dienstleistungen, App Stores und Domains prüfen; keine Freigabe aus bloßer Trefferlosigkeit ableiten.
