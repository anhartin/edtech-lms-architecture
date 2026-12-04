package edu.lms.gateway

import org.springframework.cloud.gateway.filter.ratelimit.KeyResolver
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import reactor.core.publisher.Mono

@Configuration
class RateLimitConfig {

    /** Ключ ограничения — IP клиента: у каждого клиента свой bucket. */
    @Bean
    fun ipKeyResolver(): KeyResolver = KeyResolver { exchange ->
        val ip = exchange.request.headers.getFirst("X-Forwarded-For")
            ?: exchange.request.remoteAddress?.address?.hostAddress
            ?: "unknown"
        Mono.just(ip)
    }
}
