package com.example.demo.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor

public class ChatResponse {

    private String text; //bot response text

    private String emotionalTheme; //emotional theme of the response, e.g., "happy", "sad", "neutral"

    private Object dataPayload; //If we find relevant response we attach them here, otherwise it will be null
    
}

