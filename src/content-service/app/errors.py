class DomainError(Exception):
    """Базовый доменный отказ: конвертируется в HTTP 422 (ProblemDetails)."""
    title = "Domain error"
    detail = "Request rejected by domain rules"

    def __init__(self, detail: str | None = None):
        if detail:
            self.detail = detail
        super().__init__(self.detail)


class CourseNotFoundError(DomainError):
    """Запрашиваемый курс не существует: HTTP 404."""
    title = "Course not found"
    detail = "Course with the given id does not exist"


class CourseArchivedError(DomainError):
    """Курс в архиве: выдача вопросов запрещена, HTTP 422."""
    title = "Course is archived"
    detail = "The course is archived and cannot be used for exam sessions"

