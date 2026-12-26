package com.medicallocker.notification.service;

import com.medicallocker.notification.model.Notification;
import com.medicallocker.notification.model.NotificationRequest;
import com.medicallocker.notification.model.NotificationResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

/**
 * Business logic layer for notification dispatch and history management.
 *
 * <p>Coordinates with {@link EmailService} to send notifications and
 * maintains an in-memory notification history keyed by user ID. In a
 * production environment, this would be backed by a persistent store.</p>
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class NotificationService {

    private final EmailService emailService;

    /** Thread-safe in-memory store for notification history, keyed by userId. */
    private final Map<String, List<Notification>> notificationHistory = new ConcurrentHashMap<>();

    /** Secure random generator for OTP codes. */
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    /**
     * Sends a notification based on the provided request and records it in history.
     *
     * @param request the validated notification request
     * @return a {@link NotificationResponse} indicating success or failure
     */
    public NotificationResponse sendNotification(NotificationRequest request) {
        String messageId = UUID.randomUUID().toString();
        log.info("Processing notification [{}] of type '{}' to '{}'",
                messageId, request.getType(), request.getTo());

        Notification notification = Notification.builder()
                .id(messageId)
                .userId(request.getUserId())
                .to(request.getTo())
                .subject(request.getSubject())
                .body(request.getBody())
                .type(request.getType())
                .status("PENDING")
                .build();

        try {
            emailService.sendEmail(request.getTo(), request.getSubject(), request.getBody());

            notification.setStatus("SENT");
            notification.setUpdatedAt(LocalDateTime.now());
            storeNotification(notification);

            log.info("Notification [{}] sent successfully", messageId);
            return NotificationResponse.success(messageId, "Notification sent successfully");

        } catch (Exception e) {
            notification.setStatus("FAILED");
            notification.setErrorMessage(e.getMessage());
            notification.setUpdatedAt(LocalDateTime.now());
            storeNotification(notification);

            log.error("Failed to send notification [{}]: {}", messageId, e.getMessage(), e);
            return NotificationResponse.failure(e.getMessage(), "Failed to send notification");
        }
    }

    /**
     * Generates and sends a 6-digit OTP to the specified email address.
     *
     * @param request the notification request containing the recipient email and userId
     * @return a {@link NotificationResponse} indicating success or failure
     */
    public NotificationResponse sendOtp(NotificationRequest request) {
        String messageId = UUID.randomUUID().toString();
        String otp = generateOtp();

        log.info("Sending OTP [{}] to '{}'", messageId, request.getTo());

        Notification notification = Notification.builder()
                .id(messageId)
                .userId(request.getUserId())
                .to(request.getTo())
                .subject("MedicalLocker - Your OTP Code")
                .body("OTP: " + otp)
                .type("OTP")
                .status("PENDING")
                .build();

        try {
            emailService.sendOtpEmail(request.getTo(), otp);

            notification.setStatus("SENT");
            notification.setUpdatedAt(LocalDateTime.now());
            storeNotification(notification);

            log.info("OTP [{}] sent successfully to '{}'", messageId, request.getTo());
            return NotificationResponse.success(messageId, "OTP sent successfully");

        } catch (Exception e) {
            notification.setStatus("FAILED");
            notification.setErrorMessage(e.getMessage());
            notification.setUpdatedAt(LocalDateTime.now());
            storeNotification(notification);

            log.error("Failed to send OTP [{}]: {}", messageId, e.getMessage(), e);
            return NotificationResponse.failure(e.getMessage(), "Failed to send OTP");
        }
    }

    /**
     * Retrieves the notification history for a specific user.
     *
     * @param userId the user ID to look up
     * @return an unmodifiable list of notifications, or an empty list if none exist
     */
    public List<Notification> getHistory(String userId) {
        log.debug("Fetching notification history for userId: {}", userId);
        return Collections.unmodifiableList(
                notificationHistory.getOrDefault(userId, Collections.emptyList())
        );
    }

    /**
     * Stores a notification record in the in-memory history.
     *
     * @param notification the notification to store
     */
    private void storeNotification(Notification notification) {
        if (notification.getUserId() != null && !notification.getUserId().isBlank()) {
            notificationHistory
                    .computeIfAbsent(notification.getUserId(), k -> new CopyOnWriteArrayList<>())
                    .add(notification);
        }
    }

    /**
     * Generates a cryptographically secure 6-digit OTP code.
     *
     * @return a zero-padded 6-digit string
     */
    private String generateOtp() {
        int otp = 100_000 + SECURE_RANDOM.nextInt(900_000);
        return String.valueOf(otp);
    }
}
