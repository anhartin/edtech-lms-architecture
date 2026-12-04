.PHONY: up down test-api rate-limit pact

up:
docker compose up -d --build

down:
docker compose down

test-api:
@echo "== health через шлюз =="
@curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/api/content/courses/000000000001
@echo "== 201 create attempt =="
@curl -s -o /dev/null -w "%{http_code}\n" -X POST http://localhost:8080/api/exam/attempts \
-H "Content-Type: application/json" -d '{"courseId":"000000000001"}'
@echo "== 422 archived course =="
@curl -s -o /dev/null -w "%{http_code}\n" -X POST http://localhost:8080/api/exam/attempts \
-H "Content-Type: application/json" -d '{"courseId":"000000000066"}'

rate-limit:
@echo "== 15 последовательных запросов =="
@for i in $$(seq 1 15); do \
curl -s -o /dev/null -w "%{http_code} " http://localhost:8080/api/content/courses/000000000001; \
done; echo

pact:
@echo "Pact-этап добавляется следующим шагом (см. README)."
