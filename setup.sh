#!/usr/bin/env bash
set -e
if [ ! -f plantuml.jar ]; then
    echo "Скачиваю PlantUML 1.2024.7..."
    wget -q -O plantuml.jar "https://github.com/plantuml/plantuml/releases/download/v1.2024.7/plantuml-1.2024.7.jar"
fi
java -jar plantuml.jar -version > /dev/null && echo "PlantUML готов."
