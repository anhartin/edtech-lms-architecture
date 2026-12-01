#!/usr/bin/env bash
set -e

echo "=== Проверка синтаксиса PlantUML ==="
for f in docs/architecture/*.puml; do
    if [ -f "$f" ]; then
        echo "Проверка $f..."
        # Флаг -checkonly проверяет файл, но не генерирует картинку
	java -jar plantuml.jar -checkonly "$f" || { echo "ОШИБКА в $f"; exit 1; }
    fi
done

echo "=== Проверка синтаксиса CML ==="
if command -v cml &>/dev/null; then
    echo "Утилита cml найдена. Валидация CML..."
    cml validate docs/architecture/*.cml || { echo "ОШИБКА в CML-файлах"; exit 1; }
else
    echo "Утилита cml не найдена (это нормально, если вы не ставили CLI Context Mapper)."
    echo "Выполняется базовая проверка наличия ключевых слов..."
    grep -q "ContextMap" docs/architecture/context-map.cml || { echo "ОШИБКА: В context-map.cml нет ContextMap"; exit 1; }
    grep -q "BoundedContext" docs/architecture/bounded-contexts.cml || { echo "ОШИБКА: В bounded-contexts.cml нет BoundedContext"; exit 1; }
fi

echo "=== Проверки успешно пройдены! ==="
