package com.taprobot.dto;

import java.util.Map;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Data Transfer Object representing the incoming conversational payload from the React frontend.
 * Encapsulates the user's natural language string and optional metadata.
 * * Architectural Layer: DTO (Presentation to Business logic)
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ChatRequest {

    private String message;
    private Map<String, Object> metadata; // Optional additional context for the query
}
