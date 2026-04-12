package com.example.demo.controller;

import com.example.demo.dto.TrainRequest;
import com.example.demo.entity.UnrecognizedQuery;
import com.example.demo.service.AdminService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class AdminController {

    private final AdminService adminService;

    @GetMapping("/unrecognized")
    public List<UnrecognizedQuery> getPendingQueries() {
        return adminService.getPendingQueries();
    }

    @GetMapping("/intents")
    public List<String> getAvailableIntents() {
        return adminService.getAllAvailableIntents();
    }

    @DeleteMapping("/unrecognized/{id}")
    public ResponseEntity<?> deleteQuery(@PathVariable Integer id) {
        adminService.deleteQuery(id);
        return ResponseEntity.ok("Deleted");
    }

    @PostMapping("/train")
    public ResponseEntity<?> trainAndReload(@RequestBody TrainRequest request) {
        try {
            adminService.trainModel(request.getQueryId(), request.getIntentKeyword());
            return ResponseEntity.ok("Model trained successfully!");
        } catch (RuntimeException e) {
            if (e.getMessage().contains("DUPLICATE_ERROR")) {
                return ResponseEntity.status(HttpStatus.CONFLICT).body(e.getMessage());
            }
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Server Error");
        }
    }
}
