package edu.lms.exam.api

import edu.lms.exam.domain.ExamRejectedException
import edu.lms.exam.domain.InvalidCourseIdException
import edu.lms.exam.domain.ProviderUnavailableException
import org.springframework.http.MediaType
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.RestControllerAdvice

@RestControllerAdvice
class ApiExceptionHandler {

    @ExceptionHandler(InvalidCourseIdException::class)
    fun invalidCourseId(e: InvalidCourseIdException): ResponseEntity<Map<String, Any>> =
        problem(400, "Invalid course id", e.message ?: "courseId is required")

    @ExceptionHandler(ExamRejectedException::class)
    fun rejected(e: ExamRejectedException): ResponseEntity<Map<String, Any>> =
        problem(422, e.problemTitle, e.message ?: "Attempt rejected")

    @ExceptionHandler(ProviderUnavailableException::class)
    fun unavailable(e: ProviderUnavailableException): ResponseEntity<Map<String, Any>> =
        problem(502, "Provider unavailable", e.message ?: "Content Service unreachable")

    private fun problem(status: Int, title: String, detail: String): ResponseEntity<Map<String, Any>> {
        val body: Map<String, Any> = mapOf(
            "type" to "about:blank",
            "title" to title,
            "status" to status,
            "detail" to detail
        )
        return ResponseEntity.status(status)
            .contentType(MediaType.APPLICATION_PROBLEM_JSON)
            .body(body)
    }
}
