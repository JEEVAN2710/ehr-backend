package com.medicallocker.notification.model;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Request DTO for sending notifications.
 *
 * <p>Contains validated fields for the recipient address, subject,
 * body content, notification type, and optional user association.</p>
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class NotificationRequest {

    /** Recipient email address. Must be a valid email format. */
    @NotBlank(message = "Recipient email is required")
    @Email(message = "Invalid email format")
    private String to;

    /** Email subject line. */
    @NotBlank(message = "Subject is required")
    @Size(max = 500, message = "Subject must not exceed 500 characters")
    private String subject;

    /** Email body content. */
    @NotBlank(message = "Body is required")
    @Size(max = 10000, message = "Body must not exceed 10,000 characters")
    private String body;

    /**
     * Notification type (e.g., EMAIL, OTP, ALERT).
     * Defaults to EMAIL if not specified.
     */
    @Builder.Default
    private String type = "EMAIL";

    /** Optional user ID to associate this notification with a user's history. */
    private String userId;
}
