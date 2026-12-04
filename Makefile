.RECIPEPREFIX = >

.PHONY: up down test-api rate-limit pact

up:
>docker compose up -d --build

down:
>docker compose down

test-api:
>@echo "== health через шлюз =="
>@curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/api/content/courses/000000000001
>@echo "== 201 create attempt =="
>@curl -s -o /dev/null -w "%{http_code}\n" -X POST http://localhost:8080/api/exam/attempts -H "Content-Type: application/json" -d '{"courseId":"000000000001"}'
>@echo "== 422 archived course =="
>@curl -s -o /dev/null -w "%{http_code}\n" -X POST http://localhost:8080/api/exam/attempts -H "Content-Type: application/json" -d '{"courseId":"000000000066"}'

rate-limit:
>@echo "== 15 последовательных запросов (ожидаем 200... 429...) =="
>@for i in $$(seq 1 15); do curl -s -o /dev/null -w "%{http_code} " http://localhost:8080/api/content/courses/000000000001; done; echo

pact:
>@mkdir -p pacts evidence
>@echo "== 1/2: генерация consumer-контракта =="
>@docker run --rm -v $$(pwd):/workspace -w /workspace/src/exam-service gradle:8.11.1-jdk17 gradle test --no-daemon
>@echo "== 2/2: provider-верификация =="
>@cd src/content-service && (.venv/bin/python -m uvicorn app.main:app --port 8081 >/tmp/uvicorn.log 2>&1 & echo $$! > /tmp/uvicorn-pact.pid) && sleep 3 && .venv/bin/pactman-verifier ContentService http://localhost:8081 http://localhost:8081/_pact/provider-states -l ../../pacts/ExamService-ContentService.json -v 2>&1 | tee ../../evidence/pact-verification.log; kill $$(cat /tmp/uvicorn-pact.pid) 2>/dev/null || true
