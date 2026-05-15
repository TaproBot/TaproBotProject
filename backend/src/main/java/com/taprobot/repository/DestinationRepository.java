package com.taprobot.repository;

import com.taprobot.entity.Destination;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Spring Data JPA repository interface facilitating native database operations for the Destination entity.
 */
@Repository
public interface DestinationRepository extends JpaRepository<Destination, Integer> {

    /**
     * Finds destinations by a fuzzy name match that allows for partial matches while ignoring case and spaces.
     * This enables flexible matching for inputs like "galle" or "gallefort" against a destination named "Galle Fort".
     *
     * @param name The partial or fuzzy name of the destination.
     * @return A list of matching destinations.
     */
    @Query("SELECT d FROM Destination d WHERE LOWER(REPLACE(d.name, ' ', '')) LIKE CONCAT('%', LOWER(REPLACE(?1, ' ', '')), '%')")
    List<Destination> findByFuzzyName(String name);

    /**
     * Extracts normalized mapping strings efficiently for admin selection.
     *
     * @return Distinct list of destination names natively queried from the DB.
     */
    @Query("SELECT DISTINCT d.name FROM Destination d")
    List<String> findAllDistinctDestinationNames();
}
