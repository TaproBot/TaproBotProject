package com.example.demo.repository;

import com.example.demo.entity.TravelAdvisory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface TravelAdvisoryRepository extends JpaRepository<TravelAdvisory, Integer> {
}
