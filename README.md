# UptimeMenuBar (macOS)

Kleine macOS-Menüleisten-App in Swift, die die Laufzeit seit dem letzten Neustart anzeigt.

<p align="center">
  <img src="Assets/AppIcon-1024.png" alt="UptimeMenuBar Icon" width="140" />
</p>

Anzeige in der Menüleiste:
- Kompakt: `23T 23h`
- Aktualisierung: jede Minute

Zusätzliche Funktionen:
- `Info`-Menüpunkt mit kurzer App-Info und aktueller Uptime
- `Beim Login starten` mit Bestätigungsdialog
- `Beenden` zum Schließen der App

---

## Voraussetzungen

- macOS (empfohlen: 12 oder neuer)
- Xcode Command Line Tools (für `swiftc`, `swift`, `sips`, `iconutil`)

Prüfen:

```bash
xcode-select -p
swift --version
```

Falls nicht vorhanden:

```bash
xcode-select --install
```

---

## Projektstruktur

```text
Uptime_OSX/
├── Sources/
│   └── main.swift
├── Scripts/
│   └── generate_icon.swift
└── build.sh
```

---

## Installation (lokal)

1. In den Projektordner wechseln:

```bash
cd "/Users/saschaburkard/Library/CloudStorage/SynologyDrive-Burkard/Dokumente/Python/Uptime_OSX"
```

2. Build-Script ausführbar machen (einmalig):

```bash
chmod +x build.sh
```

---

## Build

App bauen:

```bash
./build.sh
```

Das Script erledigt:
- Kompilieren von `Sources/main.swift`
- Erzeugen eines App-Icons über `Scripts/generate_icon.swift`
- Erzeugen eines `.app`-Bundles unter `build/UptimeMenuBar.app`

---

## App starten

```bash
open "build/UptimeMenuBar.app"
```

Nach dem Start erscheint die App in der macOS-Menüleiste (ohne Dock-Icon).

---

## Nutzung

Klick auf den Menüleisten-Eintrag öffnet das Menü mit:

- `Info`  
  Zeigt ein Infofenster mit aktueller Uptime.

- `Beim Login starten`  
  Aktiviert/Deaktiviert Autostart nach Rückfrage.

- `Beenden`  
  Schließt die App.

---

## Fehlerbehebung

- Build bricht ab mit fehlenden Tools:
  - Xcode Command Line Tools installieren: `xcode-select --install`

- App startet, aber kein sichtbarer Eintrag:
  - Prüfen, ob bereits eine Instanz läuft
  - App neu starten:

```bash
pkill -f UptimeMenuBar || true
open "build/UptimeMenuBar.app"
```

- Autostart lässt sich nicht aktivieren:
  - App normal aus dem `.app`-Bundle starten (nicht nur Binary)
  - Bei Bedarf einmal neu starten und erneut im Menü aktivieren

---

## Hinweis

Die Menüleiste ist praktisch einzeilig. Deshalb wird die Uptime absichtlich im kompakten Format `T/h` angezeigt.
