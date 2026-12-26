package com.medicallocker.notification;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the MedicalLocker Notification Microservice.
 *
 * <p>This Spring Boot application provides notification capabilities
 * (email, OTP) for the MedicalLocker EHR system. It runs on port 8081
 * and exposes REST APIs for sending notifications and retrieving history.</p>
 */
@SpringBootApplication
public class NotificationServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(NotificationServiceApplication.class, args);
    }
}
