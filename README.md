# Nexa ESP Lab

Der bisherige Monolith ist als Roblox-/Rojo-Projekt in eigenständige Module aufgeteilt.

## Struktur

```text
src/StarterPlayerScripts/NexaESP/
├── init.client.luau
├── App.luau
├── Config/
│   ├── Settings.luau
│   └── Theme.luau
├── Core/
│   └── Runtime.luau
├── ESP/
│   └── Controller.luau
└── UI/
    ├── Controls.luau
    ├── Navigation.luau
    ├── Pages.luau
    ├── Primitives.luau
    ├── Shell.luau
    ├── StatusPulse.luau
    └── WindowController.luau
```

`init.client.luau` wird durch Rojo zum LocalScript `NexaESP`. Die übrigen Dateien werden zu dessen untergeordneten ModuleScripts. UI und ESP erhalten dieselbe frische Settings-Tabelle aus `App.luau`, damit Änderungen an Toggles und Slidern unmittelbar im ESP-Loop ankommen.

## Nutzung mit Rojo

1. Rojo installieren.
2. Im Projektordner `rojo serve default.project.json` ausführen.
3. Das Projekt mit dem Rojo-Plugin in Roblox Studio verbinden.
4. Im Play-Modus testen.

Alternativ kann die in `src/StarterPlayerScripts/NexaESP` abgebildete Instanzstruktur manuell in Studio angelegt werden.

Ein Build lässt sich mit folgendem Befehl prüfen:

```powershell
rojo build default.project.json --output nexa-autoaim.rbxlx
```
