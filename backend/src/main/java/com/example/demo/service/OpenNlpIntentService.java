package com.example.demo.service;

import com.example.demo.dto.IntentResult;
import lombok.extern.slf4j.Slf4j;
import opennlp.tools.doccat.*;
import opennlp.tools.tokenize.WhitespaceTokenizer;
import opennlp.tools.util.*;
import org.springframework.stereotype.Service;

import jakarta.annotation.PostConstruct; // Note: javax changed to jakarta in newer Spring Boot

import java.io.*;
import java.nio.charset.StandardCharsets;

@Service
@Slf4j
public class OpenNlpIntentService {

    private DoccatModel model;

    @PostConstruct
    public void initializeIntentModel() {
        try {
            // Load the training file from the resources folder
            InputStreamFactory dataIn = new MarkableFileInputStreamFactory(
                    new File("src/main/resources/intents.train"));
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
        if (model == null) return new IntentResult("UNKNOWN", 0.0);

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
