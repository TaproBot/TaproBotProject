package com.taprobot.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Data Transfer Object representing the outgoing response back to the React frontend.
 * Carries the synthesized text, emotional state instructions for the avatar, and nested graph data.
 * * Architectural Layer: DTO (Business logic to Presentation)
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ChatResponse {

    private String text; //bot response text
    private String emotionalTheme; //emotional theme of the response, e.g., "happy", "sad", "neutral"
    private Object dataPayload; //If we find relevant response we attach them here; otherwise it will be null
}
