package com.taprobot.repository;

import com.taprobot.entity.TravelPackage;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/**
 * Spring Data JPA repository interface facilitating CRUD operations for transactional TravelPackages.
 */
@Repository
public interface TravelPackageRepository extends JpaRepository<TravelPackage, Integer> {
}
