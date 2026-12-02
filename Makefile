.RECIPEPREFIX := >

PUML_DIR := docs/architecture
EVIDENCE := evidence
BUILD := build/cml

.PHONY: all build-docs setup lint clean

all: build-docs

setup:
>	@bash setup.sh

build-docs: setup
>	@mkdir -p $(EVIDENCE) $(BUILD)
>	@echo "Валидация CML (Context Mapper CLI)..."
>	@./cm validate -i $(PUML_DIR)/context-map.cml
>	@echo "Генерация карты контекстов из DSL..."
>	@./cm generate -i $(PUML_DIR)/context-map.cml -g context-map -o $(BUILD)/
>	@gen=$$(find $(BUILD) -name '*.png' | head -1); \
>	if [ -n "$$gen" ]; then \
>	    cp "$$gen" $(EVIDENCE)/context-map.png; \
>	    gen_svg=$$(find $(BUILD) -name '*.svg' | head -1); \
>	    [ -n "$$gen_svg" ] && cp "$$gen_svg" $(EVIDENCE)/context-map.svg; \
>	    echo "Карта из DSL: $$gen -> $(EVIDENCE)/context-map.png"; \
>	else \
>	    echo "ОШИБКА: генератор не создал изображение. Содержимое $(BUILD):"; \
>	    find $(BUILD) -type f | head; \
>	    exit 1; \
>	fi
>	@for f in $(PUML_DIR)/*.puml; do \
>	    base=$$(basename $$f .puml); \
>	    echo "Рендер $$base (PNG + SVG)..."; \
>	    java -jar plantuml.jar -tpng $$f -o $(CURDIR)/$(EVIDENCE)/; \
>	    java -jar plantuml.jar -tsvg $$f -o $(CURDIR)/$(EVIDENCE)/; \
>	done
>	@echo "Готово. Схемы (PNG и SVG) в $(EVIDENCE)/"

lint:
>	@./lint.sh

clean:
>	@rm -f $(EVIDENCE)/*.png $(EVIDENCE)/*.svg
>	@rm -rf build
>	@echo "Каталог $(EVIDENCE) очищен."
