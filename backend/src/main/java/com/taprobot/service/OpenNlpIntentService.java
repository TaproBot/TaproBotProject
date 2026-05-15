package com.taprobot.service;

import com.taprobot.dto.IntentResult;
import jakarta.annotation.PostConstruct;
import lombok.extern.slf4j.Slf4j;
import opennlp.tools.doccat.*;
import opennlp.tools.tokenize.WhitespaceTokenizer;
import opennlp.tools.util.*;
import org.springframework.stereotype.Service;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * Initializes and executes the Apache OpenNLP Maximum Entropy classifier.
 * Handles self-healing deployment of embedded text streams to physical execution directories
 * and compiles the predictive routing matrix in-memory.
 */
@Service
@Slf4j
public class OpenNlpIntentService {

    private DoccatModel model;

    // Configured to target the application's root execution working directory to bypass JAR read-only constraints
    private static final String EXTERNAL_FILE_PATH = "intents.train";

    /**
     * Lifecycle hook executed during Spring container initialization.
     * Validates local file presence, extracts fallback datasets if missing, and trains the active NLP model.
     */
    @PostConstruct
    public void initializeIntentModel() {
        log.debug("EVENT: [OpenNlpIntentService.initializeIntentModel] Initialization sequence started.");
        try {
            Path targetPath = Paths.get(EXTERNAL_FILE_PATH);

            // AUTOMATED PRODUCTION EXTRACTION: Check if external matrix is missing from disk
            if (!Files.exists(targetPath)) {
                log.info("External training asset missing. Deploying baseline matrix from internal JAR root...");

                // Read base default stream packaged internally at the root of the executable archive
                try (InputStream resourceStream = getClass().getResourceAsStream("/intents.train")) {
                    if (resourceStream == null) {
                        throw new FileNotFoundException(
                                "Internal resource payload '/intents.train' absent from package root.");
                    }
                    Files.copy(resourceStream, targetPath);
                    log.info("Successfully provisioned physical baseline training matrix to execution directory.");
                }
            }

            // Execute compilation parsing strictly against the fully accessible working file
            InputStreamFactory dataIn = new MarkableFileInputStreamFactory(targetPath.toFile());
            ObjectStream<String> lineStream = new PlainTextByLineStream(dataIn, StandardCharsets.UTF_8);
            ObjectStream<DocumentSample> sampleStream = new DocumentSampleStream(lineStream);

            // Set up training parameters
            TrainingParameters params = new TrainingParameters();
            params.put(TrainingParameters.ITERATIONS_PARAM, 100);
            params.put(TrainingParameters.CUTOFF_PARAM, 1); // Minimum times a feature must appear for statistical relevance

            // Train the classification model in-memory
            log.debug("EVENT: [OpenNlpIntentService.initializeIntentModel] Compiling model...");
            DoccatFactory factory = new DoccatFactory();
            this.model = DocumentCategorizerME.train("en", sampleStream, params, factory);

            log.info("OpenNLP Model Trained Successfully!");
        } catch (IOException e) {
            log.error("Failed to train OpenNLP model. Check intents.train file. Error: {}", e.getMessage());
        } catch (Exception e) {
            log.error("Failed to train OpenNLP model. Error: {}", e.getMessage());
        }
    }

    /**
     * Tokenizes incoming natural language and applies mathematical probability algorithms to classify intent.
     *
     * @param userInput The unparsed user utterance.
     * @return IntentResult record encapsulating the highest-scoring category name and its decimal confidence value.
     */
    public IntentResult detectIntent(String userInput) {
        log.debug("EVENT: [OpenNlpIntentService.detectIntent] Evaluating string: [{}]", userInput);

        // Failsafe mechanism in case disk extraction failed during application boot
        if (model == null) {
            log.warn("NLP Matrix offline -> Forcing standard fallback logging sequence.");
            return new IntentResult("UNKNOWN", 0.0);
        }

        DocumentCategorizerME categorizer = new DocumentCategorizerME(model);

        // Tokenize the input string using whitespace delimiters to generate evaluating features
        String[] tokens = WhitespaceTokenizer.INSTANCE.tokenize(userInput.toLowerCase());

        // Evaluate tokens to find the mathematical probabilities of each established category
        double[] outcomes = categorizer.categorize(tokens);

        // Map the highest probability array index to its corresponding String label
        String bestCategory = categorizer.getBestCategory(outcomes);
        double confidence = outcomes[categorizer.getIndex(bestCategory)];

        log.debug("EVENT: [OpenNlpIntentService.detectIntent] Evaluation complete -> Best: {}, Confidence: {}",
                bestCategory, confidence);
        return new IntentResult(bestCategory, confidence);
    }
}
