# IRON RUINS · Technik

## Cartridge

Die Datei umfasst 196.624 Bytes mit 16 Bytes iNES-Header, 128 KiB PRG-ROM und 64 KiB CHR-ROM. Mapper 4 verwendet MMC3 mit 8 KiB ungesichertem PRG-RAM. Der Header setzt vertikale Spiegelung beim Einschalten. Die Engine konfiguriert die Spiegelung bei jedem Raumwechsel neu. Die Zielplattform ist das NTSC-NES mit 2A03 und 256 × 240 PPU-Pixeln.

| CPU-Adressen | Verwendung |
|---|---|
| $0000–$0057 | Zero Page für Eingaben, Physik, Zeiger, Bild- und Audiostatus |
| $0100–$01FF | Hardware-Stack |
| $0200–$02FF | OAM-Schattenseite für DMA |
| $0300–$0437 | 13 Felder zu jeweils 24 Bytes für Spielobjekte |
| $6000–$63FF | Veränderliche Raumkarte im PRG-RAM |
| $8000–$9FFF | MMC3 R6, eine der Weltbanken 0–4 |
| $A000–$BFFF | MMC3 R7, eine der Musikbanken 5–13 |
| $C000–$FFFF | Feste Banken 14 und 15 mit Code, Tabellen und Vektoren |

Der Reset-Code sperrt Mapper-IRQs, deaktiviert DMC und APU-Frame-IRQ, wartet die PPU-Initialisierung ab, löscht den internen RAM und aktiviert PRG-RAM über $A001. MMC3 hat PRG-Modus 0 und CHR-Inversion 0. Das Spiel benötigt keine Scanline-IRQs. Der Linker schreibt die drei Vektoren nach $FFFA–$FFFF. Das genaue Layout erzeugt `ld65` in `build/game.map`.

## Grafik und Bildaufbau

| 1-KiB-CHR-Banken | Inhalt |
|---|---|
| 0–3 | Titel und Schrift |
| 4–7 | Figuren, Gegner, Effekte und HUD |
| 8–27 | Fünf Sätze Weltgrafik |
| 28–47 | Fünf Sätze für die Bossräume |
| 48–57 | Zweite Animationsphase der Umgebung je Welt |
| 58–59 | Reserve |
| 60–63 | Orbitsequenz und Schrift |

`tools/art.py` beschreibt die Grafik auf dem nativen Pixelraster. Die Funktion `tile` packt jede Kachel in die zwei 8-Byte-Bitebenen der PPU. Der Hintergrund liegt über R0 und R1 bei $0000. R2 bis R5 liefern die 8×8-Sprites bei $1000. Je vier Hintergrund- und Spritepaletten teilen die jeweilige transparente Grundfarbe. Eine 16×16-Kachel besteht aus vier aufeinanderfolgenden CHR-Kacheln. Das Attributbyte kombiniert die Paletten von vier solchen Blöcken. Veränderungen im laufenden Bild verwenden die vorhandene Palette.

Das Hauptprogramm bereitet OAM, Kamera und höchstens eine geänderte 16×16-Kachel vor. Es setzt anschließend `ready`. Nur bei fertigem Bild überträgt der NMI die OAM-Seite über $4014, wählt R1, schreibt bis zu vier Kacheln und eine Palettenfarbe und setzt PPUCTRL, Scroll und PPUMASK. Der Bildaufbau ist während kompletter Nametable- und Palettenwechsel abgeschaltet. Der Zeitbedarf der Objektlogik fällt außerhalb des VBlank-Transfers an. Beim Pausieren bleiben Raumkarte und Objektfelder erhalten.

Der Spieler besteht normalerweise aus sechs Sprites, die Rolle aus vier. Die HUD-Zeile nutzt acht. Die Reihenfolge der Gegner rotiert pro Frame, um Ausfälle am Limit von acht Sprites je Scanline zu verteilen. Bei knapper OAM-Kapazität schrumpfen Explosionen auf einzelne Funken. Große Wächter bestehen aus 6 × 5 Hintergrundblöcken und einem bewegten Auge. Die Zerstörung entfernt die 30 Platten in versetzter Reihenfolge.

## Räume und Simulation

`tools/levels.py` enthält die ausdrücklich gesetzten Wege, Gegner, Liftstrecken, Schalter und Verstecke. Jede Weltbank speichert sieben Karten zu je 1.024 Bytes und sieben Begegnungslisten zu je 64 Bytes ab Offset $1C00. Die ersten 48 Bytes jeder Liste fassen acht Objekte zu je sechs Bytes. Danach stehen die Koordinaten der verriegelten Tür.

Die Karte hat eine Zeilenbreite von 32 Blöcken. Ein horizontaler Raum belegt 32 × 15 Blöcke mit vertikaler Spiegelung und den Nametables $2000 und $2400. Ein Schacht belegt 16 × 30 Blöcke mit horizontaler Spiegelung und $2000 und $2800. Die Kamera scrollt stufenlos entlang der aktiven Achse. Bei 240 Pixeln vertikal bzw. 256 Pixeln horizontal wechselt das Nametable-Bit. Beide Bildschirmhälften liegen vor Spielbeginn im PPU-Speicher. Ein Bossraum nutzt nur den ersten Bildschirm.

Die Positionen sind in Low- und High-Bytes aufgeteilt. Die horizontale Geschwindigkeit nutzt Sechzehntelpixel mit Akku für die Nachkommastellen. Die Schwerkraft erhöht die Fallgeschwindigkeit nach jeweils drei Frames bis maximal sechs Pixel pro Frame. Frühes Loslassen von A verkürzt die Aufwärtsbewegung. Die Spielerbewegung prüft die Kollision pixelweise und getrennt je Achse. Gitter tragen nur von oben. Leitern, Brücken, Wasser, Schalter, Aufzüge und Fallen haben eigene Regeln.

| Objektindex | Aufgabe |
|---|---|
| 0 | Spielfigur |
| 1–8 | Gegner, Wächterauge oder Gleiter |
| 9–14 | Eigene Projektile und Granaten |
| 15–19 | Gegnerische Projektile |
| 20–23 | Explosionen und Funken |

## Musik

`tools/music.py` setzt Motive, Harmoniefolgen und Schlagzeugmuster in neun eigene Stücke um. Ein Stück belegt 256 Schritte zu 32 Bytes mit Periodenwerten, Tempo, Pulsbreite und Lautstärkeverläufen. Der Sequencer in `src/audio.s` läuft im Haupttakt. Puls 1 trägt die Melodie, Puls 2 die Arpeggien, Triangle den Bass und Noise das Schlagzeug. Soundeffekte übernehmen zeitweise Puls 2 und Noise. DPCM bleibt frei. Die Reihenfolge der Bänke ist Titel, fünf Welten, Boss, Game Over und Abspann.

## Prüfung und Grenzen

Getestet wurde mit FCEUX 2.6.5 im NTSC-Modus mit neuer PPU. `make test` erzeugt zu jedem Lauf ein Protokoll in `build/`.

| Skript | Prüfumfang |
|---|---|
| `smoke.lua` | Titel, erster Raum, Pause, Wiedereinstieg, Bonus und Wechsel zum Schacht |
| `checks.lua` | Briefing, Ducken, Rollen, Granate, Projektilmuster, drei Abstürze, Game Over und Continue |
| `tour.lua` | Direkte Anwahl aller 35 Räume durch RAM-Schreibzugriffe für Ladeprüfungen und Screenshots |
| `audio.lua` | SDL-Disk-Ausgabe des Emulators bei normalem Tempo und Prüfung der PCM-Amplitude |
| `routes.lua` | Vollständiger Lauf mit Controller 1, vom Titel über alle 35 Räume und die Endsequenz bis zurück zum Titel |

Der Gesamtlauf liest Zustandswerte für die Wegführung und sendet ausschließlich Controller-Eingaben. Er nutzt keine Speicheränderungen, Savestates oder Levelcodes. Gemessen wurden 16.140 emulierte Bilder, davon 15.049 ausgewertete Spielbilder ohne Wiederholung des Spielframe-Zählers. Der Zählervergleich klammert Ladezeiten, Menüs, Raumwechsel, die ersten beiden Zählerwerte und laufende Ausgangssequenzen aus. Der Emulator lief dabei im Schnellvorlauf. Diese Stichprobe belegt keine garantierte Framerate in jeder Spielsituation.

Die PNGs stammen aus `gui.gdscreenshot()` und werden ohne Skalierung aus dem GD-Puffer gespeichert. Die Dateien `world*.png` und `boss*.png` kommen aus der Einzelraumanwahl, `battle*.png` aus dem Gesamtlauf. Der Audiotest prüft ein Signal, keine subjektive Klangqualität.

Die Kampagne ist kompakt. Horizontale und vertikale Strecken wechseln sich in festen Räumen ab. Gleiter bewegen sich horizontal, die Pressen haben zwei Schaltstellungen, und Schalter reagieren auf Berührung. Es gibt keine zusätzliche Parallax-Ebene. Fortschritt und Checkpoints gelten für die laufende Sitzung. In dichten Szenen ist NES-typisches Spriteflackern möglich. Originalhardware, PAL-Timing und weitere Emulatoren wurden nicht geprüft.
