package com.taprobot.repository;

import com.taprobot.entity.TravelAdvisory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/**
 * Spring Data JPA repository interface facilitating CRUD operations for TravelAdvisory risk frameworks.
 */
@Repository
public interface TravelAdvisoryRepository extends JpaRepository<TravelAdvisory, Integer> {
}
