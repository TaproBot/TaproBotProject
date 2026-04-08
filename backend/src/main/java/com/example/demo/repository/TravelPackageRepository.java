package com.example.demo.repository;

import com.example.demo.entity.TravelPackage;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TravelPackageRepository extends JpaRepository<TravelPackage, Integer> {

    List<TravelPackage> findByDestinationContainingIgnoreCase(String destination);
}
