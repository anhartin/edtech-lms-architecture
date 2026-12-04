package edu.lms.exam.domain

/** Некорректный запрос потребителя: HTTP 400 (ProblemDetails). */
class InvalidCourseIdException(message: String) : RuntimeException(message)

/** Доменный отказ согласован с контрактом: HTTP 422 (ProblemDetails). */
class ExamRejectedException(val problemTitle: String, message: String) :
    RuntimeException(message)

/** Поставщик недоступен или ответил не по контракту: HTTP 502 (ProblemDetails). */
class ProviderUnavailableException(message: String) : RuntimeException(message)
