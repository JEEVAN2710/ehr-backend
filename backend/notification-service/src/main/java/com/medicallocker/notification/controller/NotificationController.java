package com.medicallocker.notification.controller;

import com.medicallocker.notification.model.Notification;
import com.medicallocker.notification.model.NotificationRequest;
import com.medicallocker.notification.model.NotificationResponse;
import com.medicallocker.notification.service.NotificationService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * REST controller for notification operations.
 *
 * <p>Exposes endpoints for sending general notifications, OTP emails,
 * and retrieving notification history per user. All request payloads
 * are validated using Jakarta Bean Validation.</p>
 */
@Slf4j
@RestController
@RequestMapping("/api/notifications")
@RequiredArgsConstructor
public class NotificationController {

    private final NotificationService notificationService;

    /**
     * Sends a notification (email) to the specified recipient.
     *
     * @param request the validated notification request payload
     * @return a {@link NotificationResponse} with delivery outcome
     */
    @PostMapping("/send")
    public ResponseEntity<NotificationResponse> sendNotification(
            @Valid @RequestBody NotificationRequest request) {

        log.info("Received send notification request to: {}", request.getTo());
        NotificationResponse response = notificationService.sendNotification(request);

        HttpStatus status = response.isSuccess() ? HttpStatus.OK : HttpStatus.INTERNAL_SERVER_ERROR;
        return ResponseEntity.status(status).body(response);
    }

    /**
     * Sends a one-time password (OTP) to the specified email address.
     *
     * @param request the validated request containing the recipient email
     * @return a {@link NotificationResponse} with delivery outcome
     */
    @PostMapping("/otp")
    public ResponseEntity<NotificationResponse> sendOtp(
            @Valid @RequestBody NotificationRequest request) {

        log.info("Received OTP request for: {}", request.getTo());
        NotificationResponse response = notificationService.sendOtp(request);

        HttpStatus status = response.isSuccess() ? HttpStatus.OK : HttpStatus.INTERNAL_SERVER_ERROR;
        return ResponseEntity.status(status).body(response);
    }

    /**
     * Retrieves the notification history for a specific user.
     *
     * @param userId the user ID whose history is requested
     * @return a list of {@link Notification} records
     */
    @GetMapping("/history/{userId}")
    public ResponseEntity<List<Notification>> getHistory(@PathVariable String userId) {
        log.info("Fetching notification history for user: {}", userId);
        List<Notification> history = notificationService.getHistory(userId);
        return ResponseEntity.ok(history);
    }
}
