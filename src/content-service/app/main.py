from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse

from .errors import CourseArchivedError, CourseNotFoundError, DomainError
from .models import Course, CourseCreateRequest, QuestionsResponse

app = FastAPI(title="Content Service", version="1.0.0")

# ---------------------------------------------------------------------------
# Хранилище в памяти (детерминированное — нужно для Pact-верификации без БД).
# Курс 000000000066 гарантированно в архиве: провоцирует доменный отказ 422.
# ---------------------------------------------------------------------------
COURSES: dict[str, Course] = {
    "000000000001": Course(courseId="000000000001", title="Введение в программирование",
                           description="Базовый курс: синтаксис, структуры данных",
                           status="published", questionsCount=3),
    "000000000002": Course(courseId="000000000002", title="Архитектура программных систем",
                           description="Микросервисы, DDD, контрактное тестирование",
                           status="published", questionsCount=3),
    "000000000066": Course(courseId="000000000066", title="Архивный курс",
                           description="Курс выведен из эксплуатации",
                           status="archived", questionsCount=3),
}

QUESTIONS: dict[str, list[dict]] = {
    "000000000001": [
        {"questionId": "q-1", "text": "Какая структура данных обеспечивает доступ за O(1)?",
         "type": "single_choice", "points": 2},
        {"questionId": "q-2", "text": "Чем отличается стек от очереди?",
         "type": "text", "points": 3},
        {"questionId": "q-3", "text": "Какие сортировки имеют сложность O(n log n)?",
         "type": "multiple_choice", "points": 5},
    ],
    "000000000002": [
        {"questionId": "q-10", "text": "Назовите назначение ограниченного контекста (Bounded Context).",
         "type": "text", "points": 3},
        {"questionId": "q-11", "text": "Что описывает стандарт RFC 7807?",
         "type": "single_choice", "points": 2},
        {"questionId": "q-12", "text": "Перечислите паттерны интеграции контекстов.",
         "type": "multiple_choice", "points": 5},
    ],
    "000000000066": [
        {"questionId": "q-20", "text": "Вопрос архивного курса.",
         "type": "text", "points": 1},
    ],
}

_next_id = 3


def _problem_response(status: int, title: str, detail: str) -> JSONResponse:
    """Единый генератор ошибок RFC 7807 (ProblemDetails)."""
    return JSONResponse(
        status_code=status,
        media_type="application/problem+json",
        content={"type": "about:blank", "title": title,
                 "status": status, "detail": detail},
    )


# Перехват валидации Pydantic/путей → 400 (а не дефолтный {"detail": [...]})
@app.exception_handler(RequestValidationError)
async def validation_handler(request: Request, exc: RequestValidationError):
    first = str(exc.errors()[0].get("msg", "Validation failed"))
    return _problem_response(400, "Validation error", first)


# Доменные отказы → 422 (архив), но 404 для отсутствующего курса
@app.exception_handler(DomainError)
async def domain_handler(request: Request, exc: DomainError):
    status = 404 if type(exc).__name__ == "CourseNotFoundError" else 422
    return _problem_response(status, exc.title, exc.detail)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/courses", status_code=201, response_model=Course,
          response_model_by_alias=True)
def create_course(request: CourseCreateRequest):
    global _next_id
    course_id = f"000000000{_next_id:02d}"
    _next_id += 1
    course = Course(courseId=course_id, title=request.title,
                    description=request.description, status="draft",
                    questionsCount=0)
    COURSES[course_id] = course
    return course


@app.get("/courses/{course_id}", response_model=Course,
         response_model_by_alias=True)
def get_course(course_id: str):
    course = COURSES.get(course_id)
    if course is None:
        raise CourseNotFoundError()
    return course


@app.get("/courses/{course_id}/questions", response_model=QuestionsResponse,
         response_model_by_alias=True)
def get_course_questions(course_id: str, count: int = 10):
    course = COURSES.get(course_id)
    if course is None:
        raise CourseNotFoundError()
    if course.status == "archived":
        raise CourseArchivedError()
    questions = QUESTIONS.get(course_id, [])[:max(count, 1)]
    return QuestionsResponse(courseId=course_id, questions=questions)


@app.post("/_pact/provider-states")
def provider_states(state: dict):
    """Прекондиции для верификатора Pact (без БД — состояние детерминировано)."""
    return {"ready": True, "state": state.get("state", "")}



from fastapi import Body

@app.post("/_pact/provider-states")
def pact_provider_states(payload: dict = Body(default={})):
    """Эндпоинт Pact-верификатора: данные провайдера фиксированы,
    любое согласованное состояние уже выполнено — подтверждаем готовность."""
    return {"ok": True}
