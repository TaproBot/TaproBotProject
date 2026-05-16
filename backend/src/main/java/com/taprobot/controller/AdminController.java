package com.taprobot.controller;

import com.taprobot.dto.UnrecognizedQueryResponse;
import com.taprobot.dto.TrainRequest;
import com.taprobot.exception.DuplicateEntryException;
import com.taprobot.exception.TrainingException;
import com.taprobot.service.AdminService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Administrative API Controller exposing REST endpoints for the Human-In-The-Loop dashboard.
 * Provides interfaces to read pending queries, fetch routing lists, purge noise, and trigger dynamic retraining.
 */
@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
@Slf4j
public class AdminController {

    private final AdminService adminService;

    /**
     * Fetches all unresolved queries actively waiting in the administrative queue.
     *
     * @return List of UnrecognizedQueryResponse DTOs.
     */
    @GetMapping("/unrecognized")
    public List<UnrecognizedQueryResponse> getPendingQueries() {
        log.debug("EVENT: [AdminController.getPendingQueries] Administrative fetch request intercepted.");
        return adminService.getPendingQueries();
    }

    /**
     * Aggregates a combined array of distinct database keys used for frontend dropdown routing selection.
     *
     * @return Sorted List of String intent categories.
     */
    @GetMapping("/intents")
    public List<String> getAvailableIntents() {
        log.debug("EVENT: [AdminController.getAvailableIntents] Administrative mapping list requested.");
        return adminService.getAllAvailableIntents();
    }

    /**
     * Hard-deletes an irrelevant sequence from the queue without compiling it into the matrix.
     *
     * @param id The primary key of the query to purge.
     * @return standard HTTP 200 acknowledgment.
     */
    @DeleteMapping("/unrecognized/{id}") // Changed wildcard to String
    public ResponseEntity<String> deleteQuery(@PathVariable Integer id) {
        log.debug("EVENT: [AdminController.deleteQuery] Discard execution initiated for ID: {}", id);
        adminService.deleteQuery(id);
        return ResponseEntity.ok("Deleted");
    }

    /**
     * Accepts verified mapping associations, updates persistent files, and forces in-memory model re-compilation.
     *
     * @param request DTO containing the mapped intent and query ID.
     * @return HTTP 200 on success, or HTTP 409 if a strict data duplication conflict is caught.
     */
    @PostMapping("/train") // Changed wildcard to String
    public ResponseEntity<String> trainAndReload(@RequestBody TrainRequest request) {
        log.debug("EVENT: [AdminController.trainAndReload] Active compilation command received for Query ID: {}",
                request.getQueryId());
        try {
            adminService.trainModel(request.getQueryId(), request.getIntentKeyword());
            return ResponseEntity.ok("Model trained successfully!");
        } catch (DuplicateEntryException e) { // Catch specific DuplicateEntryException
            log.warn("EVENT: [AdminController.trainAndReload] Rejected by Service due to duplication violation for Query ID: {}",
                    request.getQueryId());
            // Return CONFLICT status with the exception message
            return ResponseEntity.status(HttpStatus.CONFLICT).body(e.getMessage());
        } catch (TrainingException e) { // Catch specific TrainingException for other training failures
            log.error("EVENT: [AdminController.trainAndReload] Critical failure during training protocol for Query ID: {}.",
                    request.getQueryId(), e);
            // Return INTERNAL_SERVER_ERROR status with a generic message or the exception message
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Server Error: " + e.getMessage());
        } catch (Exception e) { // Catch any other unexpected exceptions
            log.error("EVENT: [AdminController.trainAndReload] An unexpected error occurred during training for Query ID: {}.",
                    request.getQueryId(), e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("An unexpected server error occurred.");
        }
    }
}
