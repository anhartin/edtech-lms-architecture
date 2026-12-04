package edu.lms.exam.client

import com.fasterxml.jackson.databind.ObjectMapper
import edu.lms.exam.api.ProviderQuestion
import edu.lms.exam.domain.ExamRejectedException
import edu.lms.exam.domain.ProviderUnavailableException
import org.springframework.beans.factory.annotation.Value
import org.springframework.http.client.JdkClientHttpRequestFactory
import org.springframework.stereotype.Component
import org.springframework.web.client.RestClient
import org.springframework.web.client.RestClientException
import org.springframework.web.client.RestClientResponseException
import java.net.http.HttpClient

data class ProviderQuestions(val courseId: String, val questions: List<ProviderQuestion>)

@Component
class ContentClient(
    @Value("\${content-service.base-url}") baseUrl: String,
) {
    private val mapper = ObjectMapper()

    // Принудительный HTTP/1.1: предсказуемое поведение keep-alive
    // при перевыпуске поставщика (канареечный релиз).
    private val jdk = HttpClient.newBuilder()
        .version(HttpClient.Version.HTTP_1_1)
        .build()

    private val rest = RestClient.builder()
        .requestFactory(JdkClientHttpRequestFactory(jdk))
        .baseUrl(baseUrl)
        .build()

    fun getQuestions(courseId: String): ProviderQuestions =
        try {
            rest.get()
                .uri("/courses/{courseId}/questions", courseId)
                .retrieve()
                .body(ProviderQuestions::class.java)
                ?: throw ProviderUnavailableException("Пустой ответ от Content Service")
        } catch (e: RestClientResponseException) {
            val detail = detailOf(e, "Content Service ответил ошибкой")
            when (e.statusCode.value()) {
                404 -> throw ExamRejectedException("Course not found", detail)
                422 -> throw ExamRejectedException("Course is archived", detail)
                else -> throw ProviderUnavailableException(
                    "Content Service вернул неожиданный код ${e.statusCode.value()}"
                )
            }
        } catch (e: RestClientException) {
            throw ProviderUnavailableException("Content Service недоступен: ${e.message}")
        }

    /** Достаём detail из ProblemDetails поставщика; при непонятном теле — запасной текст. */
    private fun detailOf(e: RestClientResponseException, fallback: String): String =
        try {
            val node = mapper.readTree(e.responseBodyAsString)
            node.get("detail")?.asText() ?: fallback
        } catch (_: Exception) {
            fallback
        }
}
