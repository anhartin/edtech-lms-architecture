package edu.lms.exam

import edu.lms.exam.api.ApiExceptionHandler
import edu.lms.exam.api.AttemptController
import edu.lms.exam.api.ProviderQuestion
import edu.lms.exam.client.ContentClient
import edu.lms.exam.client.ProviderQuestions
import edu.lms.exam.domain.ExamRejectedException
import edu.lms.exam.domain.ProviderUnavailableException
import io.mockk.every
import io.mockk.mockk
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import org.springframework.http.MediaType
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import org.springframework.test.web.servlet.setup.MockMvcBuilders

class AttemptControllerTest {

    private val contentClient = mockk<ContentClient>()
    private val mvc: MockMvc = MockMvcBuilders
        .standaloneSetup(AttemptController(contentClient))
        .setControllerAdvice(ApiExceptionHandler())
        .build()

    @Test
    fun `create attempt returns 201 with camelCase body`() {
        every { contentClient.getQuestions("000000000001") } returns ProviderQuestions(
            courseId = "000000000001",
            questions = listOf(
                ProviderQuestion("q-1", "Какая структура данных O(1)?", "single_choice", 2)
            )
        )
        mvc.perform(
            post("/attempts")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""{"courseId":"000000000001"}""")
        )
            .andExpect(status().isCreated)
            .andExpect(jsonPath("$.attemptId").exists())
            .andExpect(jsonPath("$.courseId").value("000000000001"))
            .andExpect(jsonPath("$.questions[0].questionId").value("q-1"))
    }

    @Test
    fun `archived course propagates 422 problem details`() {
        every { contentClient.getQuestions("000000000066") } throws
            ExamRejectedException("Course is archived", "Курс в архиве")
        val result = mvc.perform(
            post("/attempts")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""{"courseId":"000000000066"}""")
        )
            .andExpect(status().isUnprocessableEntity)
            .andExpect(jsonPath("$.title").value("Course is archived"))
            .andReturn()
        assertTrue(result.response.contentType.startsWith("application/problem+json"))
    }

    @Test
    fun `provider outage yields 502 problem details`() {
        every { contentClient.getQuestions(any()) } throws
            ProviderUnavailableException("Connection refused")
        mvc.perform(
            post("/attempts")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""{"courseId":"000000000001"}""")
        )
            .andExpect(status().isBadGateway)
            .andExpect(jsonPath("$.title").value("Provider unavailable"))
    }

    @Test
    fun `blank courseId yields 400 problem details`() {
        mvc.perform(
            post("/attempts")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""{"courseId":""}""")
        )
            .andExpect(status().isBadRequest)
            .andExpect(jsonPath("$.status").value(400))
    }

    @Test
    fun `attempt ids grow deterministically`() {
        every { contentClient.getQuestions(any()) } returns ProviderQuestions(
            "000000000001", emptyList()
        )
        val first = mvc.perform(
            post("/attempts")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""{"courseId":"000000000001"}""")
        ).andReturn()
        val second = mvc.perform(
            post("/attempts")
                .contentType(MediaType.APPLICATION_JSON)
                .content("""{"courseId":"000000000001"}""")
        ).andReturn()
        val a = com.jayway.jsonpath.JsonPath.read<String>(first.response.contentAsString, "$.attemptId")
        val b = com.jayway.jsonpath.JsonPath.read<String>(second.response.contentAsString, "$.attemptId")
        assertTrue(a != b)
        assertEquals("att-00001", a)
        assertEquals("att-00002", b)
    }
}
