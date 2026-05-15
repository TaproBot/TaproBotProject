package com.taprobot.exception;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ResponseStatus;

/**
 * Exception thrown when the backend fails to successfully write to the external
 * training file or recompile the Natural Language matrices in-memory.
 */
@ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR) // This annotation can be used for global exception handling
public class TrainingException extends RuntimeException {

    public TrainingException(String message) {
        super(message);
    }

    public TrainingException(String message, Throwable cause) {
        super(message, cause);
    }
}
