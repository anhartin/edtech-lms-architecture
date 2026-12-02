.RECIPEPREFIX := >

PUML_DIR := docs/architecture
EVIDENCE := evidence

.PHONY: all build-docs setup lint clean

all: build-docs

setup:
>	@bash setup.sh

build-docs: setup
>	@mkdir -p $(EVIDENCE)
>	@for f in $(PUML_DIR)/*.puml; do base=$$(basename $$f .puml); echo "Рендер $$base (PNG + SVG)..."; java -jar plantuml.jar -tpng $$f -o $(CURDIR)/$(EVIDENCE)/; java -jar plantuml.jar -tsvg $$f -o $(CURDIR)/$(EVIDENCE)/; done
>	@echo "Готово. Схемы (PNG и SVG) в $(EVIDENCE)/"

lint:
>	@./lint.sh

clean:
>	@rm -f $(EVIDENCE)/*.png $(EVIDENCE)/*.svg
>	@echo "Каталог $(EVIDENCE) очищен."
