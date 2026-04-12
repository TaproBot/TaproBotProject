package com.example.demo.repository;

import com.example.demo.entity.UnrecognizedQuery;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface UnrecognizedQueryRepository extends JpaRepository<UnrecognizedQuery, Integer> {

    // Checks if the exact same phrase is already waiting in the admin dashboard
    boolean existsByRawQueryIgnoreCaseAndResolvedFalse(String rawQuery);
}
