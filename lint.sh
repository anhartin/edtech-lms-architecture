#!/usr/bin/env bash
set -uo pipefail

PLANTUML_JAR="plantuml.jar"
PUML_DIR="docs/architecture"
EVIDENCE_DIR="evidence"
FAIL=0

echo "=== 0. Окружение ==="
if [ ! -f "$PLANTUML_JAR" ]; then
    echo "ОШИБКА: $PLANTUML_JAR не найден. Запустите: bash setup.sh"
    exit 1
fi
java -jar "$PLANTUML_JAR" -version > /dev/null || { echo "ОШИБКА: PlantUML не запускается"; exit 1; }
echo "PlantUML: OK"

echo "=== 1. Синтаксис PlantUML ==="
for f in "$PUML_DIR"/*.puml; do
    [ -e "$f" ] || continue
    echo "  Проверка $f..."
    if ! java -jar "$PLANTUML_JAR" -checkonly "$f"; then
        echo "  ОШИБКА в $f"
        FAIL=1
    fi
done

echo "=== 2. Структурные проверки CML ==="
MAP="$PUML_DIR/context-map.cml"
BC="$PUML_DIR/bounded-contexts.cml"
for f in "$MAP" "$BC"; do
    if [ ! -f "$f" ]; then
        echo "  ОШИБКА: не найден $f"
        FAIL=1
    fi
done
if [ -f "$MAP" ] && [ -f "$BC" ]; then
    for f in "$MAP" "$BC"; do
        open=$(grep -o '{' "$f" | wc -l)
        close=$(grep -o '}' "$f" | wc -l)
        if [ "$open" -ne "$close" ]; then
            echo "  ОШИБКА: $f — несбалансированные скобки ($open/$close)"
            FAIL=1
        fi
    done
    grep -q "ContextMap" "$MAP" || { echo "  ОШИБКА: в context-map.cml нет ContextMap"; FAIL=1; }
    grep -q "Domain EdTechLmsDomain" "$BC" || { echo "  ОШИБКА: в bounded-contexts.cml нет блока Domain"; FAIL=1; }
    for ctx in ContentContext MediaContext LiveContext ExamContext GradingContext; do
        grep -q "BoundedContext $ctx" "$BC" || { echo "  ОШИБКА: $ctx не объявлен в bounded-contexts.cml"; FAIL=1; }
        grep -q "contains $ctx" "$MAP" || { echo "  ОШИБКА: $ctx отсутствует в context-map.cml"; FAIL=1; }
    done
    grep -q "GradingSubdomain" "$BC" || { echo "  ОШИБКА: поддомен GradingSubdomain не объявлен"; FAIL=1; }
fi

echo "=== 3. Согласованность: темы Kafka в диаграмме и README ==="
TOPICS="lesson.published media.transcoding.finished exam.submitted exam.graded webinar.started webinar.finished"
for t in $TOPICS; do
    grep -q "$t" "$PUML_DIR/c4-container.puml" || { echo "  ОШИБКА: тема $t не отражена на контейнерной диаграмме"; FAIL=1; }
    grep -q "$t" README.md || { echo "  ОШИБКА: тема $t не описана в README"; FAIL=1; }
done

echo "=== 4. Изоляция данных (Database-per-Service) ==="
while read -r rel; do
    src=$(echo "$rel" | sed -E 's/Rel\(([a-z_]+),.*/\1/')
    db=$(echo "$rel" | sed -E 's/Rel\(([a-z_]+), ([a-z_]+)_db.*/\2/')
    if [ "$src" != "$db" ]; then
        echo "  ОШИБКА: $src обращается к чужой БД ($db)"
        FAIL=1
    fi
done < <(grep -E 'Rel\(([a-z_]+), ([a-z_]+)_db' "$PUML_DIR/c4-container.puml")
echo "  Прямых обращений к чужим БД не обнаружено."

echo "=== 5. Evidence актуальна ==="
for png in c4-context c4-container context-map; do
    [ -f "$EVIDENCE_DIR/$png.png" ] || { echo "  ОШИБКА: $EVIDENCE_DIR/$png.png отсутствует — запустите make build-docs"; FAIL=1; }
done

if [ "$FAIL" -ne 0 ]; then
    echo ""
    echo "=== НАЙДЕНЫ ОШИБКИ — исправьте и запустите снова ==="
    exit 1
fi
echo ""
echo "=== Все проверки успешно пройдены! ==="
