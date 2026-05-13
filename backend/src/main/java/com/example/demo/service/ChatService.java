package com.example.demo.service;

import com.example.demo.dto.ChatResponse;
import com.example.demo.dto.DestinationResponsePayload;
import com.example.demo.dto.IntentResult;
import com.example.demo.entity.Destination;
import com.example.demo.entity.KnowledgeBase;
import com.example.demo.entity.UnrecognizedQuery;
import com.example.demo.repository.DestinationRepository;
import com.example.demo.repository.KnowledgeBaseRepository;
import com.example.demo.repository.UnrecognizedQueryRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
public class ChatService {

    private final KnowledgeBaseRepository knowledgeRepo;
    private final DestinationRepository destinationRepo;
    private final UnrecognizedQueryRepository unrecognizedRepo;
    private final OpenNlpIntentService nlpService;

    // Explicit classification degradation boundary
    private static final double MIN_CONFIDENCE_THRESHOLD = 0.65;

    @Transactional
    public ChatResponse processUserQuery(String userInput) {

        // 1. Natural Language Inference Execution
        IntentResult nlpResult = nlpService.detectIntent(userInput);
        String detectedIntent = nlpResult.intent().trim();

        log.info("NLP Inference Pipeline Executed -> Resolved Intent: [{}] | Statistical Confidence: [{}]",
                detectedIntent, nlpResult.confidence());

        // 2. Validate Operational Inference Threshold
        if (nlpResult.confidence() >= MIN_CONFIDENCE_THRESHOLD) {

            // Route Path A: Evaluate Relational Entities (Dynamic Travel & Mitigation Graph)
            List<Destination> destinations = destinationRepo.findByFuzzyName(detectedIntent);

            if (!destinations.isEmpty()) {
                // Take the first match. This could be enhanced with disambiguation logic if multiple results are found.
                Destination dest = destinations.get(0);
                log.debug("Target Location Entity Graph Fetched -> ID: [{}] | Location: [{}]", dest.getId(), dest.getName());

                // Construct decentralized payload cleanly mapping child sub-collections
                DestinationResponsePayload payload = DestinationResponsePayload.builder()
                        .destinationName(dest.getName())
                        .region(dest.getRegion())
                        .bestSeason(dest.getBestSeason())
                        .packages(dest.getTravelPackages().stream()
                                .map(pkg -> DestinationResponsePayload.TravelPackageDTO.builder()
                                        .id(pkg.getId())
                                        .title(pkg.getTitle())
                                        .description(pkg.getDescription())
                                        .price(pkg.getPrice())
                                        .durationDays(pkg.getDurationDays())
                                        .build())
                                .toList())
                        .advisories(dest.getTravelAdvisories().stream()
                                .map(adv -> DestinationResponsePayload.TravelAdvisoryDTO.builder()
                                        .id(adv.getId())
                                        .category(adv.getCategory())
                                        .advisoryText(adv.getAdvisoryText())
                                        .severityLevel(adv.getSeverityLevel())
                                        .build())
                                .toList())
                        .build();

                return new ChatResponse(
                        "I have retrieved complete logistics, tour packages, and regional advisories for " + dest.getName() + ".",
                        "POSITIVE",
                        payload
                );
            }

            // Route Path B: Evaluate Location-Independent Core FAQs
            List<KnowledgeBase> kbMatches = knowledgeRepo.findByFuzzyIntentKeyword(detectedIntent);

            if (!kbMatches.isEmpty()) {
                // Take the first match. This could be enhanced with disambiguation logic if multiple results are found.
                KnowledgeBase kb = kbMatches.get(0);
                log.debug("Core Knowledge Entity Executed -> Key: [{}]", kb.getIntentKeyword());
                return new ChatResponse(
                        kb.getResponseText(),
                        "NEUTRAL",
                        null
                );
            }
        }

        // 3. Fallback Route: Active Human-In-The-Loop Handling
        return handleUnrecognizedQuery(userInput);
    }

    protected ChatResponse handleUnrecognizedQuery(String userInput) {
        String cleanInput = userInput.trim().toLowerCase();

        // Safety verification check: filter whitespace edge cases
        if (cleanInput.isEmpty()) {
            return new ChatResponse(
                    "Please provide a specific query or location so I can assist you effectively.",
                    "NEUTRAL",
                    null
            );
        }

        // Prevent Duplicate Database Records via Index Checks
        if (!unrecognizedRepo.existsByRawQueryIgnoreCaseAndResolvedFalse(cleanInput)) {
            UnrecognizedQuery unknown = UnrecognizedQuery.builder()
                    .rawQuery(cleanInput)
                    .resolved(false)
                    .build();
            unrecognizedRepo.save(unknown);
            log.info("Logged Unrecognized User Utterance -> Captured Query: [{}]", cleanInput);
        } else {
            log.warn("Ignored Duplicated Ambiguous Request -> Query: [{}]", cleanInput);
        }

        return new ChatResponse(
                "I apologize, but I do not currently understand that specific inquiry. I have logged this phrase securely to our Active Training Center for human assessment.",
                "APOLOGETIC",
                null
        );
    }
}
