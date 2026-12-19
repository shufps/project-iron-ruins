.PHONY: all test smoke package
all: iron_ruins.nes
ASSETS := build/tiles.chr build/title.map build/orbit.map build/pal.inc build/tracks build/w0 build/w1 build/w2 build/w3 build/w4
$(ASSETS) &: tools/art.py tools/levels.py tools/music.py
	mkdir -p build
	python3 tools/art.py
	python3 tools/levels.py
	python3 tools/music.py
iron_ruins.nes: src/*.s src/*.cfg $(ASSETS)
	ca65 -g -I build -I src -o build/game.o src/main.s
	ld65 -C src/cart.cfg -o $@ -Ln build/labels -m build/game.map build/game.o
smoke: iron_ruins.nes
	bash tests/run.sh smoke
test: smoke
	bash tests/run.sh checks
	bash tests/run.sh tour
	bash tests/run.sh audio
	bash tests/run.sh routes
package: test
	zip -q -FS iron_ruins.zip iron_ruins.nes README.md TECHNICAL.md Makefile src/* tools/*.py tests/* screenshots/*.png
