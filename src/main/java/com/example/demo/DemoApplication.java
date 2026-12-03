package com.example.demo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@SpringBootApplication
@RestController
public class DemoApplication {

    public static void main(String[] args) {
        SpringApplication.run(DemoApplication.class, args);
    }

    @GetMapping("/")
    public String home() {
        return "Welcome to the Java DevOps CI/CD Project!";
    }

    @GetMapping("/health")
    public String health() {
        return "Application is healthy";
    }

    // Shows which Kubernetes pod and node answered this request
    @GetMapping("/info")
    public String info() {
        String pod = System.getenv().getOrDefault("POD_NAME", "not-in-kubernetes");
        String podIp = System.getenv().getOrDefault("POD_IP", "n/a");
        String node = System.getenv().getOrDefault("NODE_NAME", "n/a");
        return "Served by pod " + pod + " (pod IP " + podIp + ") on Kubernetes node " + node;
    }
}
