package com.example.demo;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.actuate.observability.AutoConfigureObservability;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;

// Metrics endpoints are disabled in tests by default; this turns them back on
@AutoConfigureObservability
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
    void infoEndpointShowsPod() {
        assertThat(restTemplate.getForObject("/info", String.class))
                .startsWith("Served by pod");
    }

    @Test
    void prometheusEndpointExposesMetrics() {
        assertThat(restTemplate.getForObject("/actuator/prometheus", String.class))
                .contains("jvm_memory_used_bytes");
    }
}
