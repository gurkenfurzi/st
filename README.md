# Studia Schedule 5.0 – Soll-Wochenstunden

- Verwaltung → Stammdaten → Lehrkräfte → Bearbeiten: Soll-Wochenstunden eingeben (leer = keine feste Vorgabe, 0 = keine Unterrichtsstunden). Es zählen Unterrichtszeitfenster, nicht Zeitstunden. Dieselbe Vorgabe gilt pro A- und B-Woche.
- Die Tabelle zeigt Ist/Soll und fehlende bzw. überschüssige Stunden. Der Generator bevorzugt Lehrkräfte mit offenen Sollstunden und verhindert Überschreitung. Bei nicht erfüllter Vorgabe oder fehlendem Fachbedarf wird die Veröffentlichung blockiert.
- Keine Vertretungsplanung mehr. Beim Laden alter Daten werden vorhandene Vertretungseinträge zu Entfällen umgewandelt; vorher ggf. JSON-Backup sichern. Der reguläre Plan bleibt bei Abwesenheiten unverändert.
- Bestehende Lehrerdaten ohne Vorgabe bleiben ohne Vorgabe. Neue Demo-Daten haben fiktive Sollwerte.

# Pastel-Design (Version 3)

Neue Creme-Oberfläche mit Lehrkraftnamen in allen Unterrichtskarten, kompakter Tagesauswahl und ausgeblendeten leeren Schlussstunden in den persönlichen Ansichten. Die sechs Namen im Demo-Stundenplan sind frei erfunden. Verwaltung → Stammdaten → Lehrkräfte erlaubt die Änderung. Vorhandene echte Daten bleiben erhalten; ausschließlich der unveränderte alte Beispieldatensatz wird auf die neuen Namen/Farben umgestellt. Die bestehende Datenbankstruktur bleibt unverändert.

# Studia Schedule 2.0
Eigenständiger Schulplaner, entwickelt als Browser-Web-App (HTML, CSS, JavaScript).

## Sofort testen
`index.html` in einem normalen Browser öffnen. Die mitgelieferten Klassen MD 12A/12B, Lehrkräfte und Räume sind **fiktive Beispieldaten**, keine Daten der PHS. Im lokalen Demo-Modus lassen sich alle drei Rollen wechseln. Daten und Notizen werden im Browser gespeichert; regelmäßig JSON exportieren. Bei Browsern, die lokalen Dateizugriff oder LocalStorage sperren, die App über GitHub Pages öffnen.

## GitHub Pages
1. ZIP entpacken und alle enthaltenen Dateien ins Hauptverzeichnis eines GitHub-Repositorys hochladen (nicht den ZIP-Ordner selbst).
2. Settings → Pages → Build and deployment → Deploy from a branch → main / (root) → Save.
3. Die von GitHub angezeigte Website öffnen. Die HTTPS-Seite ist als PWA vorgesehen; im Browser-Menü lässt sie sich gegebenenfalls installieren. Der Service Worker speichert nur die App-Dateien, nicht die privaten Cloud-Antworten.

## Stundenplanung
- Verwaltung → Stammdaten: Klassen/Schülerzahlen, Fächer, Raumtypen, Raumkapazitäten, qualifizierte Lehrkräfte und gesperrte Zeitfenster eintragen.
- Wochenstunden: Bedarf für jede Klasse und jedes Fach anlegen, feste Lehrkraft oder automatische Wahl, optionale Doppelstunden.
- Stundenplan → Automatisch planen. Der Generator verwendet mehrere heuristische Suchläufe. Er prüft Raum, Lehrkraft, Klasse, Verfügbarkeit, Raumtyp und Kapazität. Er kann bei komplexen Schulen unvollständige Lösungen liefern, auch wenn eine andere Lösung möglich wäre. Nicht eingeplante Stunden werden gemeldet; ein vollständiger, gültiger Plan ist Voraussetzung für die lokale Veröffentlichung.
- Unterrichtsstunden ziehen oder anklicken und auf ein freies Zielfeld setzen; Kollisionen werden blockiert. Stunden können fixiert werden. Im Dialog können Lehrkraft/Raum bearbeitet werden, soweit Bedarf und Konfliktprüfung es erlauben.
- Werkzeuge: A-/B-Wochen aktivieren und einen Montag als Anker setzen. Per Wochenpfeil wechseln. Bedarf, Entwurf und Veröffentlichung je Woche separat erstellen. Rückgängig-Verlauf gilt pro aktuell bearbeiteter Woche.
- Änderungen & Kalender: Ferien, Praktika, Entfälle, Raumwechsel, Prüfungen, Hinweise und sonstige Termine erfassen. Bei datumsbezogenen Einzeländerungen im passenden Wochenmodell arbeiten. Schnellzugriff: Lehrkraft und Zeitraum wählen; Entfall oder Hinweis eintragen.
- Gesetzliche Feiertage Rheinland-Pfalz können jährlich eingetragen werden. Schulferien und bewegliche Ferientage müssen manuell erfasst werden. Quelle für Feiertage: https://mdi.rlp.de/themen/buerger-und-staat/verfassung-und-verwaltung/sonn-und-feiertagsrecht
- Kalenderexport bezieht sich auf die gewählte Klasse bzw. Lehrkraft und die sichtbare Woche. CSV exportiert den Grundplan. Drucken öffnet den Browser-Druckdialog (PDF möglich).

## Echte Online-Konten (optional, Supabase)
GitHub Pages stellt nur die Benutzeroberfläche bereit. Für gemeinsame Daten und Benutzerkonten wird ein eigener Supabase-Bestand benötigt. Die Dateien enthalten keine echte Projektverbindung.
1. Ein Supabase-Projekt erstellen, bevorzugt eine für die Schule geeignete EU-Region. Data API und E-Mail/Passwort-Authentifizierung aktivieren. Öffentliche Registrierung deaktivieren; Konten nur durch autorisierte Verwaltung anlegen.
2. Im SQL Editor den gesamten Inhalt von `schema.sql` ausführen. Er erstellt vier Tabellen, Row-Level-Security-Regeln und die transaktionale Verwaltungsfunktion `studia_commit`. Ein Projekt entspricht einer Schule.
3. Authentication → Users: einen Testadministrator anlegen. UUID kopieren. Im SQL Editor ausführen (UUID ersetzen):
   ```sql
   insert into public.studia_profiles(user_id,role,entity_id)
   values ('HIER-ADMIN-UUID','admin','');
   ```
4. Projekt-URL und **Publishable Key** (alternativ alter `anon`-Key) im Connect-Dialog kopieren. Niemals einen Secret- oder Service-Role-Key verwenden. Optional die leeren Werte `DEFAULT_CLOUD` in index.html mit URL und öffentlichem Schlüssel befüllen, damit Nutzer diese nicht selbst eingeben müssen. Diese Werte dürfen im Repository stehen; Passwörter niemals.
5. App öffnen → Online anmelden → URL, öffentlicher Schlüssel, E-Mail und Passwort. Beim ersten Administrator kann der aktuelle lokale Beispielbestand übernommen oder ein leerer Schulbestand angelegt werden.
6. Klassen und Lehrkräfte anlegen. Unter Verwaltung → Werkzeuge → Kontozuordnung die IDs ablesen. Für jedes Schüler-/Lehrerkonto in Authentication einen Nutzer anlegen und entsprechend zuordnen:
   ```sql
   insert into public.studia_profiles(user_id,role,entity_id)
   values ('HIER-SCHUELER-UUID','student','c0');
   insert into public.studia_profiles(user_id,role,entity_id)
   values ('HIER-LEHRER-UUID','teacher','t0');
   ```
   `c0` und `t0` sind nur Beispiel-IDs; für eigene Daten durch die in der App gezeigten IDs ersetzen. Schülerkonten derselben Klasse sehen denselben Stundenplan, aber jeweils eigene Notizen.
7. In der Verwaltung den Grundplan lokal veröffentlichen (bei A/B beide Wochen). Anschließend **Online veröffentlichen**. Der Schaltknopf **Entwurf online sichern** speichert nur den internen Entwurf. Die Online-Veröffentlichung ersetzt die persönlichen Plan-Feeds in einer Transaktion und schützt vor überschriebenen neueren Admin-Ständen.
8. Schüler und Lehrer melden sich über ihr eigenes Konto an. Der sichtbare Plan wird bei geöffneter App etwa alle 30 Sekunden abgefragt. Für Benachrichtigungen im geöffneten Browser muss die Berechtigung erteilt werden. Bei erneutem Öffnen ist eine neue Anmeldung erforderlich.

## Datenschutz und Grenzen
- Lokalmodus ist eine frei umschaltbare Demo, keine Sicherheitsgrenze. Im Online-Modus werden Rollen serverseitig in SQL geprüft. Nur Admins lesen den Schulbestand und schreiben Veröffentlichungen. Schüler/Lehrer lesen ihre jeweiligen Plan-Feeds. Persönliche Notizen liegen in einer kontobezogenen Tabelle; sie werden nicht in die Schulfeeds übernommen.
- Kein produktiver Supabase-End-to-End-Test durchgeführt. Erst mit separatem Testprojekt und fiktiven Konten die Rollen, REST-Zugriffe, Datenisolation, Konfliktprüfung, Backup/Restore sowie An- und Abmeldung prüfen. Kein Einsatz mit echten Schülerdaten ohne Datenschutzprüfung, Auftragsverarbeitung, Rechtekonzept und schulische Freigabe.
- Keine echten Hintergrund-Push-Nachrichten bei geschlossener App, keine automatischen Schulferien, kein Untis-Dateiimport, kein digitales Klassenbuch und keine vollständige Kontenverwaltung innerhalb der App. Konten werden im Supabase-Dashboard eingerichtet. Notizen werden kontobezogen synchronisiert, aber gleichzeitige Bearbeitung auf mehreren Geräten kann Änderungen überschreiben.
- Der Generator ist heuristisch, kein mathematischer Optimalitätsnachweis. Größere Schulen können einen dedizierten Solver benötigen. Einzeländerungen bleiben datumsbezogen; bei umfassender Neuplanung muss die Verwaltung alte Einzeländerungen prüfen.
- Die JSON-Backups des lokalen Modus enthalten alle lokalen Daten einschließlich lokaler Notizen. Nicht öffentlich hochladen. Im Online-Modus den Datenbankbestand über die autorisierte Verwaltung sichern.

## Geprüft
JavaScript-Syntax; Browser-Test mit Chromium (HTML direkt in eine Testseite geladen): Start, 48 Stunden je A-/B-Woche ohne Konflikte, Wechsel der Wochen, Konfliktprüfung, Feiertagsimport (11 Einträge), Notiz anlegen, gefilterte Plan-Feeds und Desktop-/Mobilansicht. Live-Hosting, PWA-Installation und produktiver Supabase-Zugriff sind noch zu testen.

## Schnellzugriff: Lehrkraft fehlt
In der Verwaltung oben auf **+ Lehrkraft fehlt** klicken, Lehrkraft und Datum oder Zeitraum (bis 31 Tage) auswählen. Entfall oder nur einen Hinweis wählen. Die Vorschau zeigt alle betroffenen Klassen und Stunden aus veröffentlichten Plänen. Wochenenden, allgemeine Feiertage und bereits entfallene Stunden werden übersprungen; Tage ohne veröffentlichten Plan ebenfalls. Optionale Hinweise erscheinen auf den Stundenkarten. „Nur Hinweis“ lässt den Unterricht im Plan stehen und vermerkt die Abwesenheit intern. Rückgängig im Planungsbereich entfernt den letzten Bearbeitungsschritt, solange der Verlauf noch vorhanden ist. Im Online-Modus müssen Änderungen wie bisher online veröffentlicht werden; eine Live-Datenbank wurde nicht getestet.
