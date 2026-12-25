# GearHunt – Einstieg für die nächste Session

**Arbeite auf `feat/visual-playground` in `playground/`.** Das Godot-Projekt im Repo-Stamm ist das alte Wellen-Sample. Nicht versehentlich dessen Tests, Grafik oder Netzwerkfunktionen dem neuen Spiel zurechnen. `main` bleibt bis zur Freigabe unberührt. Keine fremden Änderungen überschreiben.

1. `git status -sb`, `git log -3 --oneline` und `git remote -v` prüfen. Bei frischem Clone `git switch feat/visual-playground`. Kein Reset bei lokalen Änderungen.
2. [Übergabe und nächster Arbeitsauftrag](docs/HANDOFF.md), [Spielregeln](GameSpec.md), [Art Direction](Design-Guidelines.md), [Architektur](docs/ARCHITECTURE.md), [Bau und Tests](playground/README.md) und `CLAUDE.md` lesen. Neuere Entscheidungen zum Playground haben Vorrang vor Regeln des Samples. Vorschläge nicht mit bestätigten Regeln verwechseln.
3. Bestehenden Build reproduzieren, persönliche Rückmeldungen zum Playtest vorziehen. Ohne neue Vorgabe mit dem ersten offenen Punkt der Übergabe beginnen.
4. Nutzer kommuniziert auf Deutsch und möchte spielen, nicht im Editor arbeiten. Alle Spielinhalte selbst erzeugen; keine Asset-Packs. Erst testen, dann echte Aufnahmen zeigen. Keine Screenshots durch Konzeptbilder ersetzen.
5. Vor Abschluss Tests, Profile, Export und Stand der Übergabe prüfen. Änderungen, offene Fehler und nächsten konkreten Schritt dokumentieren. Keine Credentials, lokalen Toolchains oder `.godot/`-Caches einchecken.
