package com.example.demo.service;

import java.util.List;

import com.example.demo.dto.IntentResult;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import com.example.demo.dto.ChatResponse;
import com.example.demo.entity.KnowledgeBase;
import com.example.demo.entity.TravelPackage;
import com.example.demo.entity.UnrecognizedQuery;
import com.example.demo.repository.KnowledgeBaseRepository;
import com.example.demo.repository.TravelPackageRepository;
import com.example.demo.repository.UnrecognizedQueryRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Slf4j
public class ChatService {

    private final KnowledgeBaseRepository knowledgeRepo;
    private final TravelPackageRepository packageRepo;
    private final UnrecognizedQueryRepository unrecognizedRepo;

    // Inject your new NLP Service
    private final OpenNlpIntentService nlpService;

    // Define a minimum confidence threshold
    private static final double MIN_CONFIDENCE_THRESHOLD = 0.65;

    public ChatResponse processUserQuery(String userInput) {

        // Ask OpenNLP what the user wants
        IntentResult nlpResult = nlpService.detectIntent(userInput);
        String detectedIntent = nlpResult.intent();

        log.info("NLP Detected Intent: {} | Confidence: {}", detectedIntent, nlpResult.confidence());

        // Evaluate Confidence
        if (nlpResult.confidence() >= MIN_CONFIDENCE_THRESHOLD) {

            // Try matching with dynamic travel packages first
            List<TravelPackage> packages = packageRepo.findByDestinationContainingIgnoreCase(detectedIntent);
            if (!packages.isEmpty()) {
                return new ChatResponse(
                        "I found some wonderful travel options for " + detectedIntent + "!",
                        "POSITIVE",
                        packages
                );
            }

            // Try matching with static knowledge base
            List<KnowledgeBase> allKnowledge = knowledgeRepo.findAll();
            for (KnowledgeBase kb : allKnowledge) {
                if (detectedIntent.equalsIgnoreCase(kb.getIntentKeyword())) {
                    return new ChatResponse(
                            kb.getResponseText(),
                            "NEUTRAL",
                            null
                    );
                }
            }
        }

        // THE ACTIVE LOOP: Confidence is too low, or intent wasn't in DB
        String cleanInput = userInput.trim().toLowerCase();

        // Guard Case 1: Don't log empty or completely blank queries
        if (cleanInput.isEmpty()) {
            return new ChatResponse(
                    "Please type a question so I can help you!",
                    "NEUTRAL",
                    null
            );
        }

        // THE ACTIVE LOOP: Confidence is too low, or intent wasn't in DB
        if (!unrecognizedRepo.existsByRawQueryIgnoreCaseAndResolvedFalse(cleanInput)) {
            UnrecognizedQuery unknown = new UnrecognizedQuery();
            unknown.setRawQuery(cleanInput);
            unknown.setResolved(false);
            unrecognizedRepo.save(unknown);
            log.info("Logged new unrecognized query: {}", cleanInput);
        } else {
            log.warn("Ignored duplicate query: {}", cleanInput);
        }

        return new ChatResponse(
                "I'm sorry, I don't quite understand that request yet. I have logged it so my " +
                        "administrative team can teach me exactly how to help you next time!",
                "APOLOGETIC",
                null
        );
    }
}
