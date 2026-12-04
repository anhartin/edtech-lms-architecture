from pydantic import BaseModel, Field


class CourseCreateRequest(BaseModel):
    title: str = Field(min_length=3, max_length=200)
    description: str = Field(default="", max_length=2000)


class Course(BaseModel):
    courseId: str
    title: str
    description: str = ""
    status: str = Field(pattern="^(draft|published|archived)$")
    questionsCount: int = 0


class Question(BaseModel):
    questionId: str
    text: str
    type: str = Field(pattern="^(single_choice|multiple_choice|text)$")
    points: int = Field(ge=1, le=10)


class QuestionsResponse(BaseModel):
    courseId: str
    questions: list[Question]
from pydantic import BaseModel, Field


class CourseCreateRequest(BaseModel):
    title: str = Field(min_length=3, max_length=200)
    description: str = Field(default="", max_length=2000)


class Course(BaseModel):
    courseId: str
    title: str
    description: str = ""
    status: str = Field(pattern="^(draft|published|archived)$")
    questionsCount: int = 0


class Question(BaseModel):
    questionId: str
    text: str
    type: str = Field(pattern="^(single_choice|multiple_choice|text)$")
    points: int = Field(ge=1, le=10)


class QuestionsResponse(BaseModel):
    courseId: str
    questions: list[Question]

