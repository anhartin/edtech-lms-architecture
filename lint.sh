#!/usr/bin/env bash
set -uo pipefail

PLANTUML_JAR="plantuml.jar"
PUML_DIR="docs/architecture"
EVIDENCE_DIR="evidence"
CML_FILE="$PUML_DIR/context-map.cml"
FAIL=0

echo "=== 0. Окружение ==="
[ -f "$PLANTUML_JAR" ] || { echo "ОШИБКА: $PLANTUML_JAR не найден. Запустите: bash setup.sh"; exit 1; }
java -jar "$PLANTUML_JAR" -version > /dev/null || { echo "ОШИБКА: PlantUML не запускается"; exit 1; }
[ -x ./cm ] || { echo "ОШИБКА: Context Mapper CLI не найден (./cm). Запустите: bash setup.sh"; exit 1; }
echo "PlantUML и Context Mapper CLI: OK"

echo "=== 1. Синтаксис PlantUML ==="
for f in "$PUML_DIR"/*.puml; do
    [ -e "$f" ] || continue
    echo "  Проверка $f..."
    if ! java -jar "$PLANTUML_JAR" -checkonly "$f"; then echo "  ОШИБКА в $f"; FAIL=1; fi
done

echo "=== 2. Валидация CML инструментом Context Mapper ==="
if [ ! -f "$CML_FILE" ]; then
    echo "  ОШИБКА: не найден $CML_FILE"; FAIL=1
else
    if ! ./cm validate -i "$CML_FILE"; then echo "  ОШИБКА валидации CML"; FAIL=1; fi
    for ctx in ContentContext MediaContext LiveContext ExamContext GradingContext; do
        grep -q "contains $ctx" "$CML_FILE" || { echo "  ОШИБКА: $ctx не входит в карту"; FAIL=1; }
    done
    grep -q '\[P\] <-> \[P\]' "$CML_FILE" || { echo "  ОШИБКА: связь Exam-Grading должна быть Partnership"; FAIL=1; }
    if grep -q 'ExamContext \[U' "$CML_FILE" && grep -q 'GradingContext \[U' "$CML_FILE"; then
        echo "  ОШИБКА: цикл U/D между ExamContext и GradingContext"; FAIL=1
    fi
fi

echo "=== 3. Согласованность тем Kafka ==="
TOPICS="lesson.published media.transcoding.finished exam.submitted exam.graded webinar.started webinar.finished"
for t in $TOPICS; do
    grep -q "$t" "$PUML_DIR/c4-container.puml" || { echo "  ОШИБКА: тема $t не отражена на контейнерной диаграмме"; FAIL=1; }
    grep -q "$t" README.md || { echo "  ОШИБКА: тема $t не описана в README"; FAIL=1; }
done

echo "=== 4. Изоляция данных (Database-per-Service) ==="
while read -r rel; do
    src=$(echo "$rel" | sed -E 's/Rel\(([a-z_]+),.*/\1/')
    db=$(echo "$rel" | sed -E 's/Rel\(([a-z_]+), ([a-z_]+)_db.*/\2/')
    if [ "$src" != "$db" ]; then echo "  ОШИБКА: $src обращается к чужой БД ($db)"; FAIL=1; fi
done < <(grep -E 'Rel\(([a-z_]+), ([a-z_]+)_db' "$PUML_DIR/c4-container.puml")
echo "  Прямых обращений к чужим БД не обнаружено."

echo "=== 5. Доказательная база (PNG и SVG) ==="
for base in c4-context c4-container context-map; do
    for ext in png svg; do
        [ -f "$EVIDENCE_DIR/$base.$ext" ] || { echo "  ОШИБКА: $EVIDENCE_DIR/$base.$ext отсутствует — запустите make build-docs"; FAIL=1; }
    done
done

if [ "$FAIL" -ne 0 ]; then
    echo ""
    echo "=== НАЙДЕНЫ ОШИБКИ — исправьте и запустите снова ==="
    exit 1
fi
echo ""
echo "=== Все проверки успешно пройдены! ==="
