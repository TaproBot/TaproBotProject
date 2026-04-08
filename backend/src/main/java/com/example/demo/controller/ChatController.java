package com.example.demo.controller;

import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.example.demo.dto.ChatRequest;
import com.example.demo.dto.ChatResponse;
import com.example.demo.service.ChatService;

import lombok.RequiredArgsConstructor;
@RestController
@RequestMapping("/api/chat")
@RequiredArgsConstructor
@CrossOrigin(origins = "*") // Adjust this to match your React app's URL

public class ChatController {
    
    private final ChatService chatService;

@PostMapping
    public ChatResponse chat (@RequestBody ChatRequest request){
        String userMessage = request.getMessage();

        if (request.getMetadata() != null) {
            System.out.println("Additional metadata received: " + request.getMetadata());
        }

        System.out.println("Received message from React:" + userMessage);
        return chatService.processUserQuery(userMessage);
    }
}
