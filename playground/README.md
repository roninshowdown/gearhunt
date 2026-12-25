# Erlenfurt • GearHunt Visual Playground

Windows x64: ZIP komplett entpacken. GearHunt.exe (Forward+) oder Surface.cmd (OpenGL, 1200×800 Startfenster, 30-FPS-Limit, weniger Vegetation, ohne Echtzeitschatten, SSAO, Glow und MSAA). F11 wechselt den Fenstermodus, dabei kann sich die Renderauflösung ändern.

WASD laufen · linke Maustaste Richtung und Schwertanimation · Mausrad Zoom · Q/E Neigung · R Kamera zurücksetzen · F1 Status · F11 Vollbild · Esc Ende. Östlich liegt der Übergang über den Bach. Das Portal ist ein Schauobjekt. Eine lokale Szene ohne Kampfregeln, Gegner, Inventar, Audio, Spielstand oder Netzwerk. Nicht das Wellen-Sample.

## Reproduktion (hier im Projektordner)

Godot 4.7.2 Standard, für Builds passende Windows-Templates. Modelle liegen bei; bei Änderungen optional mit Python 3.13 und bpy==5.3.1 über `python tools/forge.py` erzeugen. Das Skript ist für einen separaten Python-Prozess gedacht, nicht für eine offene Blender-Datei.

```
godot --headless --import
godot --headless -s tests/check.gd
godot --headless -s tests/scene.gd
godot -- --shot
godot --rendering-method gl_compatibility -- --low --shot
```

Screenshots unter `user://high.png` und `user://low.png`. Auf Windows `tools/build.cmd` mit dem Pfad zur Godot-Konsole als erstem Parameter ausführen.

`src/sim/world.gd` prüft Bewegung und Hindernisse ohne Nodes mit 60 Schritten/s. `src/app/main.gd` liest Eingaben und animiert die Darstellung. `src/view/kit.gd` baut ein festes Testgelände und liefert das Kollisionslayout einmalig beim Start. Für spätere Netzwerkspiele muss das Layout unabhängig von der Darstellung aus Inhaltsdaten entstehen. Die visuelle Zufallsstreuung ist nicht der Stage-Generator.
