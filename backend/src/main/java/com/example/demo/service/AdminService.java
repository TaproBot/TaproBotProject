package com.example.demo.service;

import com.example.demo.entity.UnrecognizedQuery;
import com.example.demo.repository.DestinationRepository;
import com.example.demo.repository.KnowledgeBaseRepository;
import com.example.demo.repository.UnrecognizedQueryRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.FileWriter;
import java.io.IOException;
import java.io.PrintWriter;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
public class AdminService {

    private final UnrecognizedQueryRepository unrecognizedRepo;
    private final KnowledgeBaseRepository knowledgeRepo;
    private final DestinationRepository destinationRepo;
    private final OpenNlpIntentService nlpService;

    // File path configured to maintain synchronized alignment with OpenNLP inputs
    private static final String TRAINING_FILE_PATH = "src/main/resources/intents.train";

    @Transactional(readOnly = true)
    public List<UnrecognizedQuery> getPendingQueries() {
        return unrecognizedRepo.findAllByOrderByCreatedAtDesc().stream()
                .filter(q -> !q.getResolved())
                .toList();
    }

    @Transactional(readOnly = true)
    public List<String> getAllAvailableIntents() {
        List<String> availableIntents = new ArrayList<>();

        // 1. Fetch static base FAQs directly from the indexing layer
        availableIntents.addAll(knowledgeRepo.findAllDistinctIntentKeywords());

        // 2. Fetch active relational location routing targets natively
        availableIntents.addAll(destinationRepo.findAllDistinctDestinationNames());

        // Ensure sanitized, distinct casing formatting for UI selection interfaces
        return availableIntents.stream()
                .map(intent -> intent.trim().toLowerCase())
                .distinct()
                .sorted()
                .toList();
    }

    @Transactional
    public void deleteQuery(Integer id) {
        unrecognizedRepo.deleteById(id);
        log.info("Discarded unresolvable user sequence -> Query ID: [{}]", id);
    }

    @Transactional
    public void trainModel(Integer queryId, String intentKeyword) {
        UnrecognizedQuery query = unrecognizedRepo.findById(queryId)
                .orElseThrow(() -> new RuntimeException("Target tracking sequence not found for ID: " + queryId));

        // 1. Sanitize text streams to defend PlainTextByLineStream compilation bounds
        String cleanIntent = intentKeyword.trim().toLowerCase().replaceAll("\\s+", "");
        String cleanQueryText = query.getRawQuery().trim().toLowerCase().replaceAll("[\\r\\n]+", " ");

        // Guard Check: Defend against exact phrase duplicate reinforcement mapping
        try {
            List<String> existingRecords = Files.readAllLines(Paths.get(TRAINING_FILE_PATH));
            String targetLineEnding = " " + cleanQueryText;

            boolean isDuplicate = existingRecords.stream()
                    .anyMatch(line -> line.trim().toLowerCase().endsWith(targetLineEnding));

            if (isDuplicate) {
                log.warn("Rejected Duplicate Mapping Entry -> Context: [{}]", cleanQueryText);
                throw new RuntimeException("DUPLICATE_ERROR: The classifier matrix already incorporates this exact lexical sequence.");
            }
        } catch (IOException e) {
            log.error("Unable to execute verification parse against underlying physical file assets.", e);
        }

        // 2. Perform synchronized file modification operations
        try (FileWriter fw = new FileWriter(TRAINING_FILE_PATH, true);
             PrintWriter pw = new PrintWriter(fw)) {

            // Strict stream payload execution -> format requires: [intentToken sequenceTokens]
            pw.println(cleanIntent + " " + cleanQueryText);
            log.debug("Appended new training line entry -> Mapping: [{}] -> [{}]", cleanIntent, cleanQueryText);

        } catch (IOException e) {
            log.error("Failed to append sequence to physical text storage engine.", e);
            throw new RuntimeException("Persistence integration fault preventing training matrix compilation.", e);
        }

        // 3. Mark resolution tracking metrics within the MySQL persistence context
        query.setResolved(true);
        query.setResolvedAt(LocalDateTime.now());
        unrecognizedRepo.save(query);
        log.info("Successfully updated Unrecognized Query state -> ID: [{}] resolved to Key: [{}]", queryId, cleanIntent);

        // 4. Hot-Reload execution: force runtime NLP categorizer re-compilation in memory
        nlpService.initializeIntentModel();
    }
}
