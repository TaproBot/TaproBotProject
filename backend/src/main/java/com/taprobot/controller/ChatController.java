package com.taprobot.controller;

import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.taprobot.dto.ChatRequest;
import com.taprobot.dto.ChatResponse;
import com.taprobot.service.ChatService;

import lombok.RequiredArgsConstructor;

/**
 * Primary presentation layer endpoint for the TaproBot React client.
 * Intercepts incoming conversational payloads, logs contextual metadata,
 * and delegates processing to the core NLP routing service.
 * * Architectural Layer: API Controller (Tier 1 Integration)
 */
@RestController
@RequestMapping("/api/chat")
@RequiredArgsConstructor
@CrossOrigin(origins = "*") // Allows cross-origin requests from the React frontend
@Slf4j
public class ChatController {

    private final ChatService chatService;

    /**
     * Consumes user messages from the frontend and initiates the inference pipeline.
     *
     * @param request The deserialized JSON payload containing the user's raw message and optional metadata.
     * @return ChatResponse containing the synthesized text, emotional state, and compound DTO payloads.
     */
    @PostMapping
    public ChatResponse chat(@RequestBody ChatRequest request) {
        String userMessage = request.getMessage();
        log.debug("EVENT: [ChatController.chat] Initiated. Payload extraction successful.");

        // Conditionally log metadata if the client provides extended context
        if (request.getMetadata() != null) {
            log.info("Additional metadata received: {}", request.getMetadata());
        }

        log.info("Received message from React:{}", userMessage);

        // Delegate to business logic layer for NLP evaluation and DB routing
        ChatResponse response = chatService.processUserQuery(userMessage);
        log.debug("EVENT: [ChatController.chat] Completed. Dispatching response payload to client.");

        return response;
    }
}
