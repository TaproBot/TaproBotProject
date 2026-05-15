package com.taprobot.repository;

import com.taprobot.entity.UnrecognizedQuery;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Spring Data JPA repository interface powering the Human-In-The-Loop active training queue.
 */
@Repository
public interface UnrecognizedQueryRepository extends JpaRepository<UnrecognizedQuery, Integer> {

    /**
     * Evaluates the database to check if an exact phrase sequence already exists in the active admin queue.
     * * @param rawQuery The unclassified text string submitted by the user.
     *
     * @return True if a matching unresolved duplicate is found, False otherwise.
     */
    boolean existsByRawQueryIgnoreCaseAndResolvedFalse(String rawQuery);

    /**
     * Retrieves all unrecognized queries, chronologically ordered to present the most recent issues first.
     * * @return Sorted list of UnrecognizedQuery entities.
     */
    List<UnrecognizedQuery> findAllByOrderByCreatedAtDesc();
}
