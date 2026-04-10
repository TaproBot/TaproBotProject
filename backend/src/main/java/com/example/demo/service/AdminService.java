package com.example.demo.service;

import com.example.demo.entity.UnrecognizedQuery;
import com.example.demo.repository.KnowledgeBaseRepository;
import com.example.demo.repository.TravelPackageRepository;
import com.example.demo.repository.UnrecognizedQueryRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.io.FileWriter;
import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
@Slf4j
public class AdminService {

    private final UnrecognizedQueryRepository unrecognizedRepo;
    private final OpenNlpIntentService nlpService;
    private final KnowledgeBaseRepository knowledgeRepo;
    private final TravelPackageRepository packageRepo;

    public List<UnrecognizedQuery> getPendingQueries() {
        return unrecognizedRepo.findAll().stream()
                .filter(q -> !q.getResolved())
                .toList();
    }

    public List<String> getAllAvailableIntents() {
        List<String> intents = new ArrayList<>();

        // Add static FAQs
        knowledgeRepo.findAll().forEach(kb -> intents.add(kb.getIntentKeyword().toLowerCase()));

        // Add dynamic destinations
        packageRepo.findAll().forEach(tp -> intents.add(tp.getDestination().toLowerCase()));

        List<String> list = new ArrayList<>();
        Set<String> uniqueValues = new HashSet<>();
        for (String intent : intents) {
            if (uniqueValues.add(intent)) {
                list.add(intent);
            }
        }
        return list;
    }

    public void deleteQuery(Integer id) {
        unrecognizedRepo.deleteById(id);
    }

    public void trainModel(Integer queryId, String intentKeyword) {
        UnrecognizedQuery query = unrecognizedRepo.findById(queryId)
                .orElseThrow(() -> new RuntimeException("Query not found"));

        // 1. Append the new training data to the file
        try (FileWriter fw = new FileWriter("src/main/resources/intents.train", true);
             PrintWriter pw = new PrintWriter(fw)) {

            // This writes the text and automatically drops to a new line for the next one
            pw.println(intentKeyword + " " + query.getRawQuery().toLowerCase());

        } catch (IOException e) {
            throw new RuntimeException("Failed to write to training file", e);
        }

        // 2. Mark the query as resolved in the MySQL database
        query.setResolved(true);
        query.setResolvedAt(LocalDateTime.now());
        unrecognizedRepo.save(query);

        // 3. THE HOT-RELOAD: Force OpenNLP to retrain instantly without restarting the server
        nlpService.initializeIntentModel();
    }
}
