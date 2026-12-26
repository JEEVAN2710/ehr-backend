package com.medicallocker.notification.model;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * Response DTO returned after processing a notification request.
 *
 * <p>Contains the delivery outcome, a unique message identifier,
 * and a timestamp. Error details are included only when present.</p>
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class NotificationResponse {

    /** Whether the notification was sent successfully. */
    private boolean success;

    /** Unique identifier for the dispatched message. */
    private String messageId;

    /** Timestamp when the response was generated. */
    @Builder.Default
    private LocalDateTime timestamp = LocalDateTime.now();

    /** Human-readable status message. */
    private String message;

    /** Error details, included only when the notification fails. */
    private String error;

    /**
     * Factory method for a successful notification response.
     *
     * @param messageId the unique message identifier
     * @param message   a human-readable success message
     * @return a populated {@link NotificationResponse}
     */
    public static NotificationResponse success(String messageId, String message) {
        return NotificationResponse.builder()
                .success(true)
                .messageId(messageId)
                .message(message)
                .timestamp(LocalDateTime.now())
                .build();
    }

    /**
     * Factory method for a failed notification response.
     *
     * @param error   the error description
     * @param message a human-readable failure message
     * @return a populated {@link NotificationResponse}
     */
    public static NotificationResponse failure(String error, String message) {
        return NotificationResponse.builder()
                .success(false)
                .error(error)
                .message(message)
                .timestamp(LocalDateTime.now())
                .build();
    }
}
