# Tauben-Simulator

Roblox-Simulator mit serverauthoritativen Wirtschaftssystem, Training, Futterwürfen, Taubensammlung, vier Gehegen, 100 Weltabschnitten und Speichersystem.

## Implementierte Kernfunktionen

- Trainingsstange mit Level 0–50, Verdopplungslogik und serverseitiger Max-Level-Sperre
- Alle Münzpreise mit Faktor 3; Robux-Preise bleiben separat
- 24 Futtersorten mit Freischaltwelten, Wurfkraft und Seltenheitsbonus
- Timing-Wurf von 0–20 % mit serverseitiger Zeitberechnung
- 100 Hauptwelten und 300 Taubendefinitionen
- Neun Seltenheitsstufen bis Celestial sowie Normal-, Gold-, Rainbow- und Shadow-Varianten
- Vier Gehege, automatisches Ausrüsten der besten Tauben und Münzeneinnahmen pro Sekunde
- Inventar, Verkauf, Fusion, Entwicklung, Level und XP
- Tägliche Aufgaben und Belohnungen
- Offline-Einnahmen, automatisch und beim Verlassen gespeicherte DataStores
- Grafikqualitätsstufen und reduzierte Effekte bei niedriger Qualität
- Keine Diamanten-Währung, -Variante oder -Pakete

## Projektstruktur

- `src/ReplicatedStorage/Shared`: gemeinsame Konfiguration, Kataloge und Spiellogik
- `src/ServerScriptService`: Serverlogik, Speicherung, Modelle und Weltgenerator
- `src/StarterPlayer/StarterPlayerScripts`: GUI, Eingabe und Animationen
- `tests`: Logik- und Statiktests

## Projekt öffnen

1. Roblox Studio öffnen und ein neues Projekt anlegen.
2. Rojo mit `default.project.json` starten.
3. In Roblox Studio unter **Plugins → Rojo → Connect** die lokale Projektverbindung herstellen.
4. Für DataStore-Tests **Studio Access to API Services** in den Game-Einstellungen aktivieren.
5. Das Spiel starten und Training, Futterkauf, Wurf, Entdeckung und Ausrüsten testen.

Die Spielwelt und Oberfläche werden beim Start aus den mitgelieferten Skripten aufgebaut.

## Tests

```bash
lua tests/run_logic_tests.lua .
python3 -m unittest discover -s tests -p 'check_*.py' -v
```

Die Lua-Logiktests benötigen einen Lua-Interpreter. Die Python-Tests verwenden nur die Standardbibliothek.

## Noch offene Erweiterungsphasen

Robux-Shop mit echten Gamepass-/Developer-Product-IDs, Tauschsystem, Bestenlisten, Events, Prestige und soziale Funktionen sind in dieser Iteration noch nicht aktiviert. Es werden bewusst keine funktionslosen Kauf- oder Menübuttons angezeigt.
