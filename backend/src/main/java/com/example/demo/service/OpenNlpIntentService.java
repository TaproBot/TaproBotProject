package com.example.demo.service;

import com.example.demo.dto.IntentResult;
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

@Service
@Slf4j
public class OpenNlpIntentService {

    private DoccatModel model;

    // Configured to target the application's root execution working directory
    private static final String EXTERNAL_FILE_PATH = "intents.train";

    @PostConstruct
    public void initializeIntentModel() {
        try {
            Path targetPath = Paths.get(EXTERNAL_FILE_PATH);

            // AUTOMATED PRODUCTION EXTRACTION: Check if external matrix is missing from disk
            if (!Files.exists(targetPath)) {
                log.info("External training asset missing. Deploying baseline matrix from internal JAR root...");

                // Read base default stream packaged internally at the root of the executable archive
                try (InputStream resourceStream = getClass().getResourceAsStream("/intents.train")) {
                    if (resourceStream == null) {
                        throw new FileNotFoundException("Internal resource payload '/intents.train' absent from package root.");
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
            params.put(TrainingParameters.CUTOFF_PARAM, 1); // Minimum times a feature must appear

            // Train the model in-memory
            DoccatFactory factory = new DoccatFactory();
            this.model = DocumentCategorizerME.train("en", sampleStream, params, factory);

            log.info("OpenNLP Model Trained Successfully!");
        } catch (IOException e) {
            log.error("Failed to train OpenNLP model. Check intents.train file. Error: {}", e.getMessage());
        } catch (Exception e) {
            log.error("Failed to train OpenNLP model. Error: {}", e.getMessage());
        }
    }

    public IntentResult detectIntent(String userInput) {
        if (model == null) {
            log.warn("NLP Matrix offline -> Forcing standard fallback logging sequence.");
            return new IntentResult("UNKNOWN", 0.0);
        }

        DocumentCategorizerME categorizer = new DocumentCategorizerME(model);

        // Tokenize the input string
        String[] tokens = WhitespaceTokenizer.INSTANCE.tokenize(userInput.toLowerCase());

        // Evaluate tokens to find the probabilities of each category
        double[] outcomes = categorizer.categorize(tokens);

        // Get the best category and its confidence score
        String bestCategory = categorizer.getBestCategory(outcomes);
        double confidence = outcomes[categorizer.getIndex(bestCategory)];

        return new IntentResult(bestCategory, confidence);
    }
}
