package com.medicallocker.notification.controller;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.lang.management.ManagementFactory;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Health check controller for the Notification Microservice.
 *
 * <p>Provides a lightweight health endpoint that returns the service
 * status, version, and uptime. Used by container orchestrators (Docker,
 * Kubernetes) and the main EHR backend for liveness/readiness probes.</p>
 */
@Slf4j
@RestController
@RequestMapping("/api")
public class HealthController {

    @Value("${app.version:1.0.0}")
    private String appVersion;

    private final LocalDateTime startTime = LocalDateTime.now();

    /**
     * Returns the current health status of the notification service.
     *
     * <p>Response includes:</p>
     * <ul>
     *     <li><strong>status</strong> — always {@code UP} if the service is reachable</li>
     *     <li><strong>service</strong> — the service name</li>
     *     <li><strong>version</strong> — the application version from configuration</li>
     *     <li><strong>uptime</strong> — human-readable uptime string</li>
     *     <li><strong>uptimeMillis</strong> — JVM uptime in milliseconds</li>
     *     <li><strong>timestamp</strong> — current server timestamp</li>
     * </ul>
     *
     * @return a map of health status fields
     */
    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> health() {
        long uptimeMillis = ManagementFactory.getRuntimeMXBean().getUptime();
        Duration uptime = Duration.ofMillis(uptimeMillis);

        String uptimeFormatted = String.format("%dd %dh %dm %ds",
                uptime.toDays(),
                uptime.toHoursPart(),
                uptime.toMinutesPart(),
                uptime.toSecondsPart());

        Map<String, Object> healthInfo = new LinkedHashMap<>();
        healthInfo.put("status", "UP");
        healthInfo.put("service", "notification-service");
        healthInfo.put("version", appVersion);
        healthInfo.put("uptime", uptimeFormatted);
        healthInfo.put("uptimeMillis", uptimeMillis);
        healthInfo.put("timestamp", LocalDateTime.now().toString());

        return ResponseEntity.ok(healthInfo);
    }
}
