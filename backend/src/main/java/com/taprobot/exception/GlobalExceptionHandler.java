package com.taprobot.exception;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.time.LocalDateTime;

/**
 * Global exception handler operating as a centralized cross-cutting concern.
 * Intercepts custom application exceptions and translates them into uniform,
 * standard JSON HTTP responses for seamless consumption by the React presentation layer.
 * * Architectural Layer: API Controller Advice
 */
@RestControllerAdvice
@Slf4j
public class GlobalExceptionHandler {

    /**
     * Intercepts DuplicateEntryException and maps it to HTTP 409 (Conflict).
     */
    @ExceptionHandler(DuplicateEntryException.class)
    public ResponseEntity<ErrorResponsePayload> handleDuplicateEntryException(DuplicateEntryException ex) {
        log.warn("Handled DuplicateEntryException: {}", ex.getMessage());
        ErrorResponsePayload response = new ErrorResponsePayload(
                HttpStatus.CONFLICT.value(),
                ex.getMessage(),
                LocalDateTime.now()
        );
        return new ResponseEntity<>(response, HttpStatus.CONFLICT);
    }

    /**
     * Intercepts ResourceNotFoundException and maps it to HTTP 404 (Not Found).
     */
    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ErrorResponsePayload> handleResourceNotFoundException(ResourceNotFoundException ex) {
        log.warn("Handled ResourceNotFoundException: {}", ex.getMessage());
        ErrorResponsePayload response = new ErrorResponsePayload(
                HttpStatus.NOT_FOUND.value(),
                ex.getMessage(),
                LocalDateTime.now()
        );
        return new ResponseEntity<>(response, HttpStatus.NOT_FOUND);
    }

    /**
     * Intercepts TrainingException and maps it to HTTP 500 (Internal Server Error).
     */
    @ExceptionHandler(TrainingException.class)
    public ResponseEntity<ErrorResponsePayload> handleTrainingException(TrainingException ex) {
        log.error("Handled TrainingException: {}", ex.getMessage(), ex);
        ErrorResponsePayload response = new ErrorResponsePayload(
                HttpStatus.INTERNAL_SERVER_ERROR.value(),
                ex.getMessage(),
                LocalDateTime.now()
        );
        return new ResponseEntity<>(response, HttpStatus.INTERNAL_SERVER_ERROR);
    }

    /**
     * Fallback handler for any uncaught generalized exceptions to prevent exposing raw stack traces.
     */
    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorResponsePayload> handleGlobalException(Exception ex) {
        log.error("Handled Uncaught Exception", ex);
        ErrorResponsePayload response = new ErrorResponsePayload(
                HttpStatus.INTERNAL_SERVER_ERROR.value(),
                "An unexpected internal framework error occurred.",
                LocalDateTime.now()
        );
        return new ResponseEntity<>(response, HttpStatus.INTERNAL_SERVER_ERROR);
    }

    /**
     * Internal DTO utilized strictly for serializing consistent error structures.
     */
    @Data
    @AllArgsConstructor
    public static class ErrorResponsePayload {
        private int status;
        private String message;
        private LocalDateTime timestamp;
    }
}
