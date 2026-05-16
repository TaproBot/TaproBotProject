package com.taprobot.service;

import com.taprobot.exception.DuplicateEntryException;
import com.taprobot.dto.UnrecognizedQueryResponse;
import com.taprobot.exception.ResourceNotFoundException;
import com.taprobot.exception.TrainingException;
import com.taprobot.entity.UnrecognizedQuery;
import com.taprobot.repository.DestinationRepository;
import com.taprobot.repository.KnowledgeBaseRepository;
import com.taprobot.repository.UnrecognizedQueryRepository;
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

/**
 * Dedicated administrative service managing the Human-In-The-Loop compilation workflow.
 * Responsible for synchronizing external file streams (`intents.train`) with MySQL state tracking
 * and triggering zero-downtime hot-reloads of the underlying OpenNLP engine.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class AdminService {

    private final UnrecognizedQueryRepository unrecognizedRepo;
    private final KnowledgeBaseRepository knowledgeRepo;
    private final DestinationRepository destinationRepo;
    private final OpenNlpIntentService nlpService;

    // Ensures physical updates route exclusively to the local root execution file
    private static final String TRAINING_FILE_PATH = "intents.train";

    /**
     * Retrieves all ambiguous queries flagged for administrative review, ordered chronologically.
     *
     * @return List of unresolved UnrecognizedQueryResponse DTOs.
     */
    @Transactional(readOnly = true)
    public List<UnrecognizedQueryResponse> getPendingQueries() {
        log.debug("EVENT: [AdminService.getPendingQueries] Querying DB for unresolved sequences.");
        return unrecognizedRepo.findAllByOrderByCreatedAtDesc().stream()
                .filter(q -> !q.getResolved())
                .map(query -> new UnrecognizedQueryResponse(
                        query.getId(), query.getRawQuery(), false,
                        query.getResolvedAt(), query.getCreatedAt()
                ))
                .toList();
    }

    /**
     * Executes native derived queries to construct a dynamic, deduplicated catalog of all valid system routing endpoints.
     *
     * @return Alphabetized list of lowercase operational keys.
     */
    @Transactional(readOnly = true)
    public List<String> getAllAvailableIntents() {
        log.debug("EVENT: [AdminService.getAllAvailableIntents] Aggregating multi-table intent mappings.");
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

    /**
     * Removes irrelevant or noisy input strings from the database entirely.
     *
     * @param id The UnrecognizedQuery identifier.
     */
    @Transactional
    public void deleteQuery(Integer id) {
        log.debug("EVENT: [AdminService.deleteQuery] Executing hard purge on ID: {}", id);
        unrecognizedRepo.deleteById(id);
        log.info("Discarded unresolvable user sequence -> Query ID: [{}]", id);
    }

    /**
     * Centralized compilation orchestrator. Validates data integrity, appends physical disk streams,
     * tracks resolution states within MySQL, and commands the NLP Service to rebuild its active matrix.
     *
     * @param queryId       The relational identifier of the source string.
     * @param intentKeyword The target domain destination chosen by the administrator.
     * @throws DuplicateEntryException   if the exact query-intent mapping already exists.
     * @throws TrainingException         if there is an I/O fault during the training process.
     * @throws ResourceNotFoundException if the queryId does not correspond to an existing query.
     */
    @Transactional
    public void trainModel(Integer queryId, String intentKeyword)
            throws DuplicateEntryException, TrainingException, ResourceNotFoundException {
        log.debug("EVENT: [AdminService.trainModel] Beginning integration procedure for Query ID: {}", queryId);

        UnrecognizedQuery query = unrecognizedRepo.findById(queryId)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Target tracking sequence not found for ID: " + queryId));

        // 1. Sanitize text streams to defend PlainTextByLineStream compilation bounds from malicious formatting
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
                throw new DuplicateEntryException(
                        "The classifier matrix already incorporates this exact lexical sequence.");
            }
        } catch (IOException e) {
            log.error("Unable to execute verification parse against underlying physical file assets.", e);
            throw new TrainingException("Unable to read training file for verification.", e);
        }

        log.debug("EVENT: [AdminService.trainModel] Data hygiene verified. Proceeding to disk IO phase.");

        // 2. Perform synchronized file modification operations
        try (FileWriter fw = new FileWriter(TRAINING_FILE_PATH, true);
             PrintWriter pw = new PrintWriter(fw)) {

            // Strict stream payload execution -> format requires: [intentToken sequenceTokens]
            pw.println(cleanIntent + " " + cleanQueryText);
            log.debug("Appended new training line entry -> Mapping: [{}] -> [{}]", cleanIntent, cleanQueryText);

        } catch (IOException e) {
            log.error("Failed to append sequence to physical text storage engine.", e);
            throw new TrainingException("Persistence integration fault preventing training matrix compilation.", e);
        }

        // 3. Mark resolution tracking metrics within the MySQL persistence context
        query.setResolved(true);
        query.setResolvedAt(LocalDateTime.now());
        unrecognizedRepo.save(query);
        log.info("Successfully updated Unrecognized Query state -> ID: [{}] resolved to Key: [{}]",
                queryId, cleanIntent);

        // 4. Hot-Reload execution: force runtime NLP categorizer re-compilation in memory
        log.debug("EVENT: [AdminService.trainModel] DB states synchronized. Dispatching rebuild command to NLP Engine.");
        nlpService.initializeIntentModel();
    }
}
