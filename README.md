# IRON RUINS

Ein Run-and-Gun für einen Spieler auf dem NTSC-NES. Im Jahr 2187 kommt ein Funkspruch aus einem längst verlassenen Industrieplaneten. Zwischen den überwucherten Fabriken laufen die ersten Maschinen wieder an. Finde die fünf Wächter und zerstöre das Reaktorherz.

![Titelbild](screenshots/title.png) ![Forgotten Jungle](screenshots/bridge.png)

## Losspielen

[iron_ruins.nes](iron_ruins.nes) in einem NES-Emulator mit MMC3-Unterstützung öffnen. Controller 1 als normales NES-Gamepad einrichten. **Start** wählt im Titelmenü **Deploy** und beginnt die Expedition. Mit **Select** oder **Oben / Unten** wechselst du zu **Briefing** für die Vorgeschichte. Auf den Gebietskarten kürzt **Start** die Wartezeit ab.

| Eingabe | Aktion |
|---|---|
| Links / Rechts | Laufen, abbremsen, umdrehen |
| A | Springen. Für hohe Sprünge gedrückt halten |
| B | Dauerfeuer in Blickrichtung |
| B halten, dann Oben | Schräg nach oben schießen |
| B halten, dann Unten in der Luft | Schräg nach unten schießen |
| Oben halten und B neu drücken | Eine Granate im Bogen werfen |
| Unten am Boden | Ducken und tief schießen |
| Unten + A am Boden | In die Rollform wechseln. Mit A bei freiem Platz aufstehen |
| Oben / Unten an Leitern | Klettern. Mit A abspringen |
| Select | Zur nächsten Waffe wechseln |
| Start | Pausieren und fortsetzen |

Eine Leiter hat beim Klettern Vorrang vor der Rollform. Für den Granatenwurf müssen Munition und ein freier Schussplatz vorhanden sein. Bei leerem Vorrat schießt du regulär. Die Granaten füllst du mit blauen Munitionskisten auf.

## Im Einsatz

Das HUD zeigt von links nach rechts acht Energiepunkte, die aktuelle Waffe, die Granaten mit Anzahl und die Zahl der Anzüge. Im Bossraum steht oben rechts die Energie des Wächters.

* **Blaster** feuert schnell geradeaus. **Dreifachschuss** deckt einen Fächer ab. **Plasma** fliegt durch Gegner und richtet mehr Schaden an. **Abpraller** prallen an festen Wänden und Böden ab. **Granaten** verursachen Flächenschaden.
* Durch die schmalen Gitterplattformen kannst du nach oben springen. Die dicken Stahlblöcke sind fest. Warte vor breiten Schluchten auf den Gleiter, spring auf ihn und lass dich mitnehmen.
* Beschieße rissige Platten. In manchen steckt ein Extraleben. Flache Wartungsschächte erreichst du in Rollform.
* Die Doppelpfeile markieren den Ausgang. Bei einem Schloss musst du zuerst das Schaltfeld mit dem Pfeil nach unten berühren. Kreuze füllen die Energie auf. Beobachte den Takt der Pressen und Lichtschranken.
* Triff bei Wächtern das bewegliche Auge. Wenn die Energie auf die Hälfte sinkt, ändert sich das Angriffsmuster.
* Jeder Raum ist ein Checkpoint. Nach drei verlorenen Startanzügen und eventuellen Extraleben gibt es im Menü **Continue** drei neue Anzüge für den aktuellen Raum. Beim Ausschalten geht der Fortschritt verloren.

## Expedition

Jede Welt hat zwei Abschnitte mit jeweils zwei horizontalen Räumen und einem Kletterschacht dazwischen. Anschließend folgt die Arena.

| Welt | Besonderheit | Wächter |
|---|---|---|
| Forgotten Jungle | Brechende Brücken und Geschütztürme | Moss Titan |
| The Sunken Temple | Wasser, Stacheln und bewegliche Plattformen | Tide Idol |
| Industrial Nightmare | Förderbänder, Pressen und glühende Schächte | Foundry |
| Machine Hive | Wandorganismen und fliegende Angreifer | Brood Eye |
| Reactor Core | Elektrische Sperren und Sicherheitssysteme | Zero Heart |

![Tempel](screenshots/world1.png) ![Fabrik](screenshots/world2.png)

![Maschinenstock](screenshots/world3.png) ![Reaktor](screenshots/battle4.png)

## Aus dem Quellcode bauen

Benötigt werden GNU Make ab 4.3, Python 3 und die cc65-Werkzeuge ca65 und ld65. Die Build-Skripte verwenden die Python-Standardbibliothek. Alle Spieldaten sind im Projekt enthalten.

```sh
make -B
```

Der Befehl erzeugt die Grafik-, Karten- und Musikbanken unter `build/` und schreibt die ROM ins Projektverzeichnis. Die komplette Spiellogik ist in 6502-Assembler geschrieben. Die Python-Dateien liefern die Entwicklungswerkzeuge für die Daten.

## Emulator-Tests

Unter Linux zusätzlich FCEUX mit Lua, Bash, GNU timeout und Pillow installieren. Der Testlauf setzt das Home-Verzeichnis des Emulators auf `build/home` und nutzt Qt ohne sichtbares Fenster. Die Testskripte sind für FCEUX 2.6.5 ausgelegt.

```sh
make smoke
make test
```

Der Kurztest spielt den ersten Raum mit Pause und Bonus. Der vollständige Test umfasst auch Waffen, Continue, alle Raumladungen, eine Audioaufnahme und einen Durchlauf vom Titel über alle fünf Welten bis zum Abspann und zurück. Die Tests schreiben Protokolle unter `build/` und unvergrößerte Emulatorbilder unter [screenshots/](screenshots/). Einzelheiten und Grenzen stehen in [TECHNICAL.md](TECHNICAL.md).
