package edu.lms.exam.api

import edu.lms.exam.client.ContentClient
import edu.lms.exam.domain.InvalidCourseIdException
import org.springframework.http.HttpStatus
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController
import java.util.concurrent.atomic.AtomicInteger

@RestController
@RequestMapping("/attempts")
class AttemptController(private val contentClient: ContentClient) {

    private val counter = AtomicInteger(0)

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    fun createAttempt(@RequestBody request: CreateAttemptRequest): AttemptResponse {
        if (request.courseId.isBlank()) {
            throw InvalidCourseIdException("courseId must not be blank")
        }
        // Синхронный запрос к поставщику: без вопросов экзаменационную
        // попытку создать нельзя (согласовано с картой контекстов ЛР1).
        val questions = contentClient.getQuestions(request.courseId)
        val attemptId = "att-%05d".format(counter.incrementAndGet())
        return AttemptResponse(
            attemptId = attemptId,
            courseId = request.courseId,
            status = "created",
            questions = questions.questions
        )
    }
}
