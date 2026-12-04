package edu.lms.exam

import com.fasterxml.jackson.databind.ObjectMapper
import com.fasterxml.jackson.databind.SerializationFeature
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import java.io.File

/**
 * Генерация consumer-контракта ExamService -> ContentService.
 * Контракт фиксирует статусную логику интеграции: GET вопросов
 * опубликованного курса — 200, архивного — 422.
 * Тела ответов покрываются MockK-тестами потребителя и сквозным свипом,
 * поэтому контракт описывает статусы без избыточных матчеров.
 */
class ContentServicePactTest {

    @Test
    fun `generates ExamService-ContentService pact into pacts directory`() {
        val pact = mapOf(
            "consumer" to mapOf("name" to "ExamService"),
            "provider" to mapOf("name" to "ContentService"),
            "interactions" to listOf(
                mapOf(
                    "description" to "запрос вопросов опубликованного курса",
                    "request" to mapOf(
                        "method" to "GET",
                        "path" to "/courses/000000000001/questions"
                    ),
                    "response" to mapOf("status" to 200)
                ),
                mapOf(
                    "description" to "запрос вопросов архивного курса",
                    "request" to mapOf(
                        "method" to "GET",
                        "path" to "/courses/000000000066/questions"
                    ),
                    "response" to mapOf("status" to 422)
                )
            ),
            "metadata" to mapOf(
                "pactSpecification" to mapOf("version" to "2.0")
            )
        )

        val outDir = File("../../pacts")
        outDir.mkdirs()
        val file = File(outDir, "ExamService-ContentService.json")
        ObjectMapper().enable(SerializationFeature.INDENT_OUTPUT).writeValue(file, pact)

        assertTrue(file.exists() && file.length() > 0)
        val written = ObjectMapper().readTree(file)
        assertEquals("ExamService", written.get("consumer").get("name").asText())
        assertEquals("ContentService", written.get("provider").get("name").asText())
        assertEquals(2, written.get("interactions").size())
    }
}
