package com.example.demo.service;

import java.util.List;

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

public class ChatService {

    private final KnowledgeBaseRepository knowledgeRepo;
    private final TravelPackageRepository packageRepo;
    private final UnrecognizedQueryRepository unrecognizedRepo;

    public ChatResponse processUserQuery (String userInput) {
        String query = userInput.toLowerCase();

        List<TravelPackage> packages = packageRepo.findByDestinationContainingIgnoreCase(query);
        if (!packages.isEmpty()) {
            return new ChatResponse(
                "I found some wonderful travel packages for" + query + "!",
                "POSITIVE",
                packages);
        }

        // 2. Check the Knowledge Base for matching static concepts (visa, tuktuk info, etc)
        // Since we are matching raw strings here without complex vector NLP, we iterate and check keywords
        List<KnowledgeBase> allKnowledge = knowledgeRepo.findAll();
        for (KnowledgeBase kb : allKnowledge) {
            if (query.contains(kb.getIntentKeyword().toLowerCase())) {
                return new ChatResponse(
                    kb.getResponseText(),
                    "NEUTRAL", // Standard informative UI Theme
                    null
                );
            }
        }
        // 3. THE ACTIVE LOOP: If we don't recognize it, save to Database for reinforcement learning
        UnrecognizedQuery unknown = new UnrecognizedQuery();
        unknown.setRawQuery(userInput);
        unknown.setResolved(false);
        unrecognizedRepo.save(unknown);
        return new ChatResponse(
            "I'm sorry, I don't quite understand that request yet. I have logged it so my administrative team can teach me exactly how to help you next time!",
            "APOLOGETIC", // Red/Sorry UI Theme
            null
        );
    }
}
      


