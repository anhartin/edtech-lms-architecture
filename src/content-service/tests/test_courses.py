from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health():
    r = client.get("/health")
    assert r.status_code == 200


def test_create_course_returns_201():
    r = client.post("/courses", json={"title": "Новый курс"})
    assert r.status_code == 201
    assert r.json()["status"] == "draft"


def test_create_course_invalid_title_returns_400_problem_details():
    r = client.post("/courses", json={"title": "Аб"})  # короче 3 символов
    assert r.status_code == 400
    assert r.headers["content-type"].startswith("application/problem+json")
    assert r.json()["status"] == 400


def test_get_unknown_course_returns_404():
    r = client.get("/courses/999999999999")
    assert r.status_code == 404
    assert r.json()["title"] == "Course not found"


def test_archived_course_questions_returns_422():
    r = client.get("/courses/000000000066/questions")
    assert r.status_code == 422
    assert r.json()["title"] == "Course is archived"


def test_published_course_questions_returns_200_camel_case():
    r = client.get("/courses/000000000001/questions", params={"count": 2})
    assert r.status_code == 200
    body = r.json()
    assert body["courseId"] == "000000000001"
    assert len(body["questions"]) == 2
    assert "questionId" in body["questions"][0]

