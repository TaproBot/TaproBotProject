package com.example.demo.dto;

// A helper record class to hold both the intent and the confidence score
public record IntentResult(String intent, double confidence) {
}
