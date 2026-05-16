package com.taprobot.repository;

import com.taprobot.entity.KnowledgeBase;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Spring Data JPA repository interface facilitating native database operations for the KnowledgeBase entity.
 */
@Repository
public interface KnowledgeBaseRepository extends JpaRepository<KnowledgeBase, Integer> {

    /**
     * Finds knowledge base articles using a flexible, partial match on the intent keyword.
     * This query ignores a case, spaces, and underscores, allowing inputs like "visa cost" or "visa"
     * to match the intent keyword "visa_cost".
     *
     * @param intentKeyword The partial or fuzzy keyword to match against.
     * @return A list of matching KnowledgeBase entities.
     */
    @Query("SELECT k FROM KnowledgeBase k WHERE LOWER(REPLACE(k.intentKeyword, '_', '')) LIKE CONCAT('%', LOWER(REPLACE(REPLACE(?1, ' ', ''), '_', '')), '%')")
    List<KnowledgeBase> findByFuzzyIntentKeyword(String intentKeyword);

    /**
     * Pulls localized routing identifiers directly at the database layer.
     *
     * @return Distinct list of NLP intent keywords.
     */
    @Query("SELECT DISTINCT k.intentKeyword FROM KnowledgeBase k")
    List<String> findAllDistinctIntentKeywords();
}
