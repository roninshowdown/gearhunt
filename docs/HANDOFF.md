# Übergabe · Erlenfurt · 25. Dezember 2026

**Stand: lokaler Einzelspieler-Grafiktest, kein vollständiger Run.** Der Auftrag ist ein eigenständiges Fantasy-Koop-Roguelike. Nicht das Wellen-Sample ausbauen. Das Ziel steht in [GameSpec](../GameSpec.md); die bisherige [Roadmap](ROADMAP.md) beschreibt den Vorgänger.

## Spiel testen

[Windows-ZIP](../builds/GearHunt-Erlenfurt.zip) über „Download raw file“ laden und vollständig entpacken. `GearHunt.exe` starten oder auf dem Surface `Surface.cmd` neben der EXE ausführen. SHA-256 der ersten ZIP: `e182697760c65c38d1bfc2277a791c540e0fdc9da5264541e3806e4773e079c6`.

WASD laufen, D vom Start über die Brücke, linke Maustaste für die Schwertanimation. Mausrad zoomt, Q/E neigen, R setzt die Kamera zurück, F1 zeigt den Status, F11 schaltet Vollbild, Esc beendet. Das Portal ist Dekoration. Kein Schaden, keine Gegner, Klassenwahl, Beute, prozeduralen Stages, Audio, Spielstände oder Multiplayer im neuen Projekt.

| Ziel (Konzept, nicht Engine) | Aktueller Build | Surface-Profil auf Desktop-GPU |
|---|---|---|
| ![D](visuals/Style-D.png) | ![Forward+](visuals/Erlenfurt-high.png) | ![Compatibility](visuals/Erlenfurt-low.png) |

Weitere [Artstyles](visuals/Vergleich.jpg), [Klassen](visuals/Klassen.png), [Wald](visuals/Wald.png) und [Boss-Idee](visuals/Boss.png) sind Inspiration, keine freigegebenen Spielinhalte. Design D ist die bevorzugte Richtung, nicht die endgültige Abnahme. Warme, plastische Fantasywelt, gut lesbare Figuren. Steile feste ARPG-Kamera, mehr sichtbarer Boden als in D. Startwerte 57° Neigung, 34° vertikales Sichtfeld, Abstand 28. Keine Behauptung über exakte Diablo-Werte.

## Reproduktion auf Windows (PowerShell im Repo-Stamm)

Godot Standard 4.7.2 mit gleichnamigen Windows-Exportvorlagen. Auf dem bisherigen Entwicklungs-PC liegen Tools außerhalb des Repos. Auf einem neuen PC Pfade anpassen. Die eingebundenen GLBs reichen zum Bauen; Blender ist nur bei Geometrieänderungen nötig.

```powershell
$g = "$HOME\GearHuntKit\Godot_v4.7.2-stable_win64_console.exe"
Set-Location playground
& $g --headless --import
& $g --headless -s tests/check.gd
& $g --headless -s tests/scene.gd
& $g -- --shot
& $g --rendering-method gl_compatibility -- --low --shot
.\tools\build.cmd $g
```

Prüfe Exitcodes und Konsolenfehler. Erwartet: `PASS crossing and movement`, projizierte Testhöhe etwa 0,0804 und x > 9 nach Querung. Bilder: `%APPDATA%\Godot\app_userdata\GearHunt - Erlenfurt\high.png` und `low.png`. Export: `playground/export/`. Für eine neue ZIP nur `GearHunt.exe`, `Surface.cmd`, `Liesmich.txt` aus demselben geprüften Build packen. Prüfsumme und Referenzbilder bei Neubau aktualisieren. Keine neue Kopie je Test einchecken.

Optional: mit Python 3.13 und `bpy==5.3.1` in eigener Umgebung die Modelle neu erzeugen, lokal aus `playground/` mit `& "$HOME\GearHuntKit\forge\Scripts\python.exe" tools/forge.py`. Das Skript setzt seine Blender-Szene zurück; nur in separatem Prozess starten. Danach neu importieren und Änderungen der GLBs kontrollieren.

## Codekarte

- `playground/main.tscn` → `src/app/main.gd`: Eingabe, Kamera, Darstellung, animierte Körperteile, Profile und Screenshot-Modus. Kein fertiges Skeleton oder Kampfsystem.
- `src/sim/world.gd`: feste 60 Schritte/s, Bewegung auf X/Z als Vector2, Grenzen, Fluss und Hindernisse. Keine Nodes oder Eingaben in Simulationsregeln.
- `src/view/kit.gd`: feste Lichtung, Instanzen, MultiMeshes und aktuelle Hindernisliste. `ground.gdshader` und `leaves.gdshader`: Boden, Wasser, Wind. `tools/forge.py`: erzeugt die originalen GLBs in `models/`.
- `tests/check.gd` und `tests/scene.gd` prüfen Bewegung, Fluss, Eingabe und Kamera. Die 181 Checks sowie Netzwerk- und Screenshot-Tour des Stammprojekts betreffen nur das alte Spiel.

## Nächste Session – Reihenfolge und Abnahme

- [ ] **Leitmotiv mit dem Nutzer besprechen** (GameSpec, Abschnitt 3). Drei eigene Ideen mit je einem Boss und einer konkreten Loot- oder Koop-Entscheidung skizzieren. Noch kein Thema festlegen oder umsetzen.

1. **Playtest vor Features.** Feedback zu Kamerahöhe, Zoom, Bewegung, Verdeckung und Optik auswerten. Falls noch keines vorliegt, Referenzbilder reproduzieren, Ecken und Brücke ablaufen, Baum-Ausblendung und Überlappungen am Ufer prüfen. Erste Kandidaten: abrupte Baumwechsel, Kontakt von Figur und Boden, Materialdetails an Brücke und Ruinen. Vorher/Nachher mit gleicher Kamera vergleichen. Nicht voreilig den Stil wechseln.
2. **Surface wirklich testen.** Compatibility startet mit 1200×800, 30-FPS-Limit und reduzierten Effekten. Beide Profile liefen auf einer RTX 3070 Ti, nicht auf dem Surface Pro 4 i7/16 GB. Dort Fensterbetrieb, 3:2, Eingabe, Bildrate nach längerer Laufzeit und Grafikfehler protokollieren. Kein FPS-Versprechen. High-Profil nicht für Low beschneiden.
3. **Nach visueller Freigabe: erster echter Treffer.** Layout und Kollisionen aus `kit.gd` in gemeinsame Simulationsdaten verlagern. Zuerst Tests für Reichweite, Richtung, Abklingzeit und genau einen Treffer pro Schwung an einem Übungsziel. Dann Ziel, HP, Trefferfeedback und eine lesbare gegnerische Warnfläche darstellen. Kein allgemeiner Roll- oder Sprungbefehl. Animation bleibt von Schaden getrennt. Keine neuen Netzwerkregeln im Renderer.
4. Danach erst Gegner, zwei aktive und eine passive Fähigkeit, Boss, Beute und Portal. Online- und lokaler Koop bis vier Spieler gemeinsam planen. Host-Simulation und Snapshots früh berücksichtigen; Steam, ActionSystem/MCP und prozedurale Stages sind Ziele, keine bestehenden Features. Offene Designfragen siehe GameSpec Abschnitt 3.

Zum Session-Ende den Stand oben aktualisieren: getesteter Build, neue Entscheidungen, bekannte Probleme, nächster prüfbarer Schritt. In der Antwort zwischen tatsächlich gemessenen Ergebnissen und Zielen unterscheiden.
