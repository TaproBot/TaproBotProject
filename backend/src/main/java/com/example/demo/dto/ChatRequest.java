package com.example.demo.dto;

import java.util.Map;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
@Data
@NoArgsConstructor
@AllArgsConstructor

public class ChatRequest {
    
    private String message;
    private Map<String, Object> metadata; // Optional additional context for the query
    }
