package com.taprobot.service;

import com.taprobot.dto.ChatResponse;
import com.taprobot.dto.DestinationResponsePayload;
import com.taprobot.dto.IntentResult;
import com.taprobot.entity.Destination;
import com.taprobot.entity.KnowledgeBase;
import com.taprobot.entity.UnrecognizedQuery;
import com.taprobot.repository.DestinationRepository;
import com.taprobot.repository.KnowledgeBaseRepository;
import com.taprobot.repository.UnrecognizedQueryRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * Core business logic orchestrator for TaproBot.
 * Evaluates natural language utterances against the OpenNLP model,
 * routes execution paths to appropriate relational DB structures (Destinations vs FAQs),
 * and manages the Human-In-The-Loop active learning fallback loop.
 * * Architectural Layer: Service (Tier 2)
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class ChatService {

    private final KnowledgeBaseRepository knowledgeRepo;
    private final DestinationRepository destinationRepo;
    private final UnrecognizedQueryRepository unrecognizedRepo;
    private final OpenNlpIntentService nlpService;

    // Explicit classification degradation boundary. Results below this trigger the HITL fallback.
    private static final double MIN_CONFIDENCE_THRESHOLD = 0.65;

    /**
     * Processes unparsed conversational strings, executes intent extraction,
     * and performs conditional graph fetch routines based on statistical confidence.
     *
     * @param userInput The raw natural language string submitted by the user.
     * @return A fully populated ChatResponse mapped to frontend UI states.
     */
    @Transactional
    public ChatResponse processUserQuery(String userInput) {
        log.debug("EVENT: [ChatService.processUserQuery] Starting pipeline for input length: {}", userInput.length());

        // 1. Natural Language Inference Execution
        IntentResult nlpResult = nlpService.detectIntent(userInput);
        String detectedIntent = nlpResult.intent().trim();

        log.info("NLP Inference Pipeline Executed -> Resolved Intent: [{}] | Statistical Confidence: [{}]",
                detectedIntent, nlpResult.confidence());

        // 2. Validate Operational Inference Threshold
        if (nlpResult.confidence() >= MIN_CONFIDENCE_THRESHOLD) {
            log.debug("EVENT: [ChatService.processUserQuery] Confidence check passed. " +
                    "Proceeding to relational evaluation.");

            // Route Path A: Evaluate Relational Entities (Dynamic Travel & Mitigation Graph)
            List<Destination> destinations = destinationRepo.findByFuzzyName(detectedIntent);

            if (!destinations.isEmpty()) {
                // Extrapolate the primary entity graph from the first resulting match
                Destination dest = destinations.get(0);
                log.debug("Target Location Entity Graph Fetched -> ID: [{}] | Location: [{}]",
                        dest.getId(), dest.getName());

                // Construct decentralized payload cleanly mapping child sub-collections to avoid cyclic serialization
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

                log.debug("EVENT: [ChatService.processUserQuery] Route Path A (Destinations) completed.");
                return new ChatResponse(
                        "I have retrieved complete logistics, tour packages, and regional advisories for " +
                                dest.getName() + ".",
                        "POSITIVE",
                        payload
                );
            }

            // Route Path B: Evaluate Location-Independent Core FAQs
            log.debug("EVENT: [ChatService.processUserQuery] Route Path A yielded no results. " +
                    "Evaluating static Knowledge Base.");
            List<KnowledgeBase> kbMatches = knowledgeRepo.findByFuzzyIntentKeyword(detectedIntent);

            if (!kbMatches.isEmpty()) {
                // Route to static text response logic
                KnowledgeBase kb = kbMatches.get(0);
                log.debug("Core Knowledge Entity Executed -> Key: [{}]", kb.getIntentKeyword());
                return new ChatResponse(
                        kb.getResponseText(),
                        "NEUTRAL",
                        null
                );
            }
        } else {
            log.debug("EVENT: [ChatService.processUserQuery] Confidence check failed ({} < {}). Bypassing DB search.",
                    nlpResult.confidence(), MIN_CONFIDENCE_THRESHOLD);
        }

        // 3. Fallback Route: Active Human-In-The-Loop Handling
        log.debug("EVENT: [ChatService.processUserQuery] Entering fallback routing protocol.");
        return handleUnrecognizedQuery(userInput);
    }

    /**
     * Persists unclassified sequences into the MySQL database for administrative mapping.
     * Incorporates strict duplication checks to prevent database bloat from repeated identical queries.
     *
     * @param userInput The unclassified raw string.
     * @return An apologetic fallback response DTO.
     */
    protected ChatResponse handleUnrecognizedQuery(String userInput) {
        String cleanInput = userInput.trim().toLowerCase();

        // Safety verification check: filter whitespace edge cases from logging
        if (cleanInput.isEmpty()) {
            log.debug("EVENT: [ChatService.handleUnrecognizedQuery] Input was empty after trimming. Aborting log.");
            return new ChatResponse(
                    "Please provide a specific query or location so I can assist you effectively.",
                    "NEUTRAL",
                    null
            );
        }

        // Prevent Duplicate Database Records via Index Checks to optimize the admin queue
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
