package com.example.demo;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class DemoApplicationTests {

    @Autowired
    private TestRestTemplate restTemplate;

    @Test
    void contextLoads() {
    }

    @Test
    void homeReturnsWelcomeMessage() {
        assertThat(restTemplate.getForObject("/", String.class))
                .isEqualTo("Welcome to the Java DevOps CI/CD Project!");
    }

    @Test
    void healthEndpointWorks() {
        assertThat(restTemplate.getForObject("/health", String.class))
                .isEqualTo("Application is healthy");
    }

    @Test
    void prometheusEndpointExposesMetrics() {
        assertThat(restTemplate.getForObject("/actuator/prometheus", String.class))
                .contains("jvm_memory_used_bytes");
    }
}
