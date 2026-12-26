package com.medicallocker.notification.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * Domain model representing a stored notification record.
 *
 * <p>Each notification tracks the recipient, content, delivery status,
 * and associated metadata for audit and history purposes.</p>
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Notification {

    /** Unique identifier for the notification. */
    private String id;

    /** The user ID this notification belongs to. */
    private String userId;

    /** Recipient email address. */
    private String to;

    /** Email subject line. */
    private String subject;

    /** Email body content. */
    private String body;

    /** Type of notification (e.g., EMAIL, OTP, ALERT). */
    private String type;

    /** Current delivery status (e.g., SENT, FAILED, PENDING). */
    private String status;

    /** Timestamp when the notification was created. */
    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();

    /** Timestamp when the notification was last updated. */
    @Builder.Default
    private LocalDateTime updatedAt = LocalDateTime.now();

    /** Error message if the notification failed to send. */
    private String errorMessage;
}
