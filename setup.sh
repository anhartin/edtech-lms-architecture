#!/usr/bin/env bash
set -euo pipefail

have() { command -v "$1" >/dev/null 2>&1; }

fetch() {
    if have curl; then curl -fsSL -o "$2" "$1"; return 0; fi
    if have wget;  then wget -qO "$2" "$1";  return 0; fi
    echo "ОШИБКА: не найден ни curl, ни wget" >&2
    return 1
}

have java || { echo "ОШИБКА: java не найдена"; exit 1; }
echo "Java: $(java -version 2>&1 | head -1)"
have dot || echo "ПРЕДУПРЕЖДЕНИЕ: graphviz не найден (sudo apt install -y graphviz)"

PLANTUML_URL="https://github.com/plantuml/plantuml/releases/download/v1.2024.7/plantuml-1.2024.7.jar"
if [ ! -f plantuml.jar ]; then
    echo "Скачиваю PlantUML 1.2024.7..."
    fetch "$PLANTUML_URL" plantuml.jar
fi
if ! java -jar plantuml.jar -version > /dev/null 2>&1; then
    echo "plantuml.jar повреждён — перекачиваю..."
    rm -f plantuml.jar
    fetch "$PLANTUML_URL" plantuml.jar
fi
echo "PlantUML: OK"

if [ -x ./cm ] && ./cm 2>&1 | grep -q "Context Mapper"; then
    echo "Context Mapper CLI: уже установлен."
else
    rm -rf tools/cm-cli cm cm-cli.zip
    mkdir -p tools/cm-cli
    echo "Скачиваю Context Mapper CLI 6.12.0 с Maven Central..."
    fetch "https://repo1.maven.org/maven2/org/contextmapper/context-mapper-cli/6.12.0/context-mapper-cli-6.12.0.zip" cm-cli.zip
    [ -s cm-cli.zip ] || { echo "ОШИБКА: архив CLI пуст"; exit 1; }
    unzip -tq cm-cli.zip > /dev/null 2>&1 || { echo "ОШИБКА: архив CLI повреждён"; exit 1; }
    unzip -oq cm-cli.zip -d tools/cm-cli
    rm -f cm-cli.zip

    CM_BIN=$(find tools/cm-cli -type f -name cm | head -1)
    [ -n "$CM_BIN" ] || { echo "ОШИБКА: исполняемый cm не найден в архиве"; find tools/cm-cli -maxdepth 2 | head -20; exit 1; }
    chmod +x "$CM_BIN"
    echo "Найден бинарник: $CM_BIN"

    printf '#!/usr/bin/env bash\nexec "%s/%s" "$@"\n' "$PWD" "$CM_BIN" > cm
    chmod +x cm

    if ! ./cm 2>&1 | grep -q "Context Mapper"; then
        echo ""
        echo "ОШИБКА: CLI не запускается — вывод ошибки выше."
        echo "UnsupportedClassVersionError -> sudo apt install -y openjdk-17-jre"
        exit 1
    fi
fi
echo "Context Mapper CLI: OK"
echo "Все инструменты готовы."
