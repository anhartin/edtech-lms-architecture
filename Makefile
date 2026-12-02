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
>	@./cm generate -i $(PUML_DIR)/context-map.cml -g plantuml -o $(BUILD)/
>    @map_puml=$$(find $(BUILD) -name "context-map_ContextMap.puml"); \
>   if [ -z "$$map_puml" ]; then map_puml=$$(find $(BUILD) -name '*.puml' | head -1); fi; \
>   if [ -n "$$map_puml" ]; then \
>       cp "$$map_puml" $(BUILD)/context-map.puml; \
>       java -jar plantuml.jar -tpng $(BUILD)/context-map.puml -o $(CURDIR)/$(EVIDENCE)/; \
>       java -jar plantuml.jar -tsvg $(BUILD)/context-map.puml -o $(CURDIR)/$(EVIDENCE)/; \
>       echo "Карта из DSL: $$map_puml -> $(EVIDENCE)/context-map.png + .svg"; \
>   else \
>       echo "ОШИБКА: генератор не создал PlantUML"; \
>       find $(BUILD) -type f | head; \
>       exit 1; \
>   fi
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
