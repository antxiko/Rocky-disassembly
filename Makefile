# Rocky (Dinamic, 1985, MSX) - desensamblado
#
# Una cinta con siete ficheros: el cargador en BASIC, ROCKY (el que carga los demas), CONF (busca la RAM), DIBU (la pantalla
# de carga), GRAF1 y GRAF2 (los graficos) y ASSEM (el juego). tools/modulos.py los parte en nueve modulos, cada uno con la
# direccion donde se ejecuta o se lee.
#
# `make` saca los bloques, traza el codigo, genera los listados y comprueba que al ensamblarlos y montar la cinta sale
# EXACTAMENTE la original, byte a byte. La cinta no se distribuye: hace falta en la raiz como rocky.tsx.

TSX   = rocky.tsx
SHA   = 576115ca183e37e086cbdc91f70f8447e40ace7fd8536dba4f313fa6219fe47a
W     = work
WORK  = work
MONTA = $(W)/monta
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
MODS  = cargador conf dibu graf1 mueve1 graf2 mueve2 juego rutinas
MSX_BIOS ?= C:/Users/Antxiko/Documents/openMSX/share/systemroms/vg8020_basic-bios1.rom
export W MSX_BIOS

all: listado verify sanity

$(TSX):
	@echo " Falta $@, y este repositorio NO lo distribuye: es la cinta de Rocky (Dinamic, 1985) para MSX en formato TSX."
	@echo "     sha256: $(SHA)"
	@false

cinta: $(W)/.extraido
$(W)/.extraido: $(TSX) tools/modulos.py tools/tsx_parse.py
	@echo "$(SHA)  $(TSX)" | shasum -a 256 -c -
	@python3 tools/modulos.py extrae
	@touch $@

$(W)/%.trace.json: $(W)/.extraido src/%.entries src/%.nocode tools/z80trace.py
	@python3 tools/z80trace.py $(W)/$*.raw $$(python3 tools/modulos.py org $*) src/$*.entries $(W)/$* src/$*.nocode

trace: $(MODS:%=$(W)/%.trace.json)

listado: trace
	@python3 tools/modulos.py simbolos
	@for m in $(MODS); do \
	  s=$(W)/msx.sym; [ $$m = juego ] && s=$(W)/juego.sym; \
	  python3 tools/mkasm.py $(W)/$$m.raw $$(python3 tools/modulos.py org $$m) $(W)/$$m.trace.json \
	    src/$$m.notes $$s src/$$m.asm "$$(python3 tools/modulos.py titulo $$m)" || exit 1; done

# La prueba que decide si el desensamblado es fiable: cada listado da sus bytes, y con ellos la cinta entera.
verify: $(W)/.extraido
	@mkdir -p $(MONTA)
	@for m in $(MODS); do sh tools/verify_build.sh src/$$m.asm $(W)/$$m.raw 0 sin $(MONTA) > $(MONTA)/$$m.txt || { cat $(MONTA)/$$m.txt; exit 1; }; \
	  echo "  $$m: reproducible byte a byte"; done
	@python3 tools/modulos.py monta

# Lo que el reensamblado NO puede cazar: datos leidos como codigo, entradas dentro de datos, notas fuera de sitio, bytes sin
# explicar.
sanity: trace
	@for m in $(MODS); do echo "== $$m"; \
	  python3 tools/check_trace.py $(W)/$$m.trace.json src/$$m.nocode || exit 1; \
	  JUEGO=$$m python3 tools/check_datos_como_codigo.py $(W) src || exit 1; \
	  python3 tools/check_entradas.py src/$$m.entries src/$$m.notes src/$$m.nocode || exit 1; \
	  python3 tools/check_notas.py src/$$m.notes src/$$m.asm || exit 1; \
	  JUEGO=$$m ORG=$$(python3 tools/modulos.py org $$m) TAM=$$(python3 tools/modulos.py tam $$m) \
	    python3 tools/presupuesto.py $(W) src || exit 1; done

densidad:
	@for m in $(MODS); do echo "== $$m"; python3 tools/densidad.py src/$$m.asm; done

test:
	@python3 -m unittest tests.test_listado -v

# ---------------------------------------------------------------------------
# Lo que sale de dibujar y ejecutar la cinta. Necesitan PIL, numpy y lameenc (el python de Programs).
# ---------------------------------------------------------------------------
SALIDA ?= $(W)/web

imagenes: $(W)/.extraido
	$(PYIMG) tools/imagenes.py $(SALIDA)/imagenes

sonidos: $(W)/.extraido
	$(PYIMG) tools/sonidos.py $(SALIDA)/audio

# Los diez combates seguidos, jugados por tools/partida.py: unos once minutos. De ahi parten los GIF y las medidas.
$(W)/partida.pkl:
	$(PYIMG) tools/partida.py
$(W)/finales.pkl: $(W)/partida.pkl
	$(PYIMG) tools/escenas.py finales
$(W)/medidas.json: $(W)/finales.pkl
	$(PYIMG) tools/medidas.py

gif: $(W)/finales.pkl
	$(PYIMG) tools/escenas.py todas $(SALIDA)/gif

test_juego: $(W)/medidas.json
	$(PYIMG) -m unittest tests.test_juego -v

.PHONY: imagenes sonidos gif test_juego
.PHONY: all cinta trace listado verify sanity densidad test

JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
