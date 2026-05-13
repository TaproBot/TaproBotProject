package com.example.demo.repository;

import com.example.demo.entity.KnowledgeBase;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface KnowledgeBaseRepository extends JpaRepository<KnowledgeBase, Integer> {

    /**
     * Finds knowledge base articles using a flexible, partial match on the intent keyword.
     * This query ignores case, spaces, and underscores, allowing inputs like "visa cost" or "visa"
     * to match the intent keyword "visa_cost".
     *
     * @param intentKeyword The partial or fuzzy keyword to match against.
     * @return A list of matching KnowledgeBase entities.
     */
    @Query("SELECT k FROM KnowledgeBase k WHERE LOWER(REPLACE(k.intentKeyword, '_', '')) LIKE CONCAT('%', LOWER(REPLACE(REPLACE(?1, ' ', ''), '_', '')), '%')")
    List<KnowledgeBase> findByFuzzyIntentKeyword(String intentKeyword);

    // Pulls localized routing identifiers directly at the database layer
    @Query("SELECT DISTINCT k.intentKeyword FROM KnowledgeBase k")
    List<String> findAllDistinctIntentKeywords();
}
