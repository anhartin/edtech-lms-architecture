package edu.lms.exam.api

data class CreateAttemptRequest(val courseId: String)

data class ProviderQuestion(
    val questionId: String,
    val text: String,
    val type: String,
    val points: Int
)

data class AttemptResponse(
    val attemptId: String,
    val courseId: String,
    val status: String,
    val questions: List<ProviderQuestion>
)
