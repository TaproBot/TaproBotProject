package com.taprobot.repository;

import com.taprobot.entity.TravelAdvisory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface TravelAdvisoryRepository extends JpaRepository<TravelAdvisory, Integer> {
}
