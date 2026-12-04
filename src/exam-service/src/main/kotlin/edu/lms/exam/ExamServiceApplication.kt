package edu.lms.exam

import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.runApplication

@SpringBootApplication
class ExamServiceApplication

fun main(args: Array<String>) {
    runApplication<ExamServiceApplication>(*args)
}
