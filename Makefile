.PHONY: all build-docs lint clean

PUML_DIR = docs/architecture
EVIDENCE_DIR = evidence

all: build-docs

build-docs:
	@mkdir -p $(EVIDENCE_DIR)
	@echo "Генерация C4 Context Diagram..."
	java -jar plantuml.jar -tpng $(PUML_DIR)/c4-context.puml -o $(EVIDENCE_DIR)
	@echo "Генерация C4 Container Diagram..."
	java -jar plantuml.jar -tpng $(PUML_DIR)/c4-container.puml -o $(EVIDENCE_DIR)
	@echo "Генерация Context Map Diagram..."
	java -jar plantuml.jar -tpng $(PUML_DIR)/context-map.puml -o $(EVIDENCE_DIR)
	@echo "Генерация диаграмм завершена. Проверьте папку $(EVIDENCE_DIR)."

lint:
	@./lint.sh

clean:
	@rm -rf $(EVIDENCE_DIR)/*.png
	@echo "Папка $(EVIDENCE_DIR) очищена."
