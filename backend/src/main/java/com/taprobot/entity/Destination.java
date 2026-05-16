package com.taprobot.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Core relational entity representing a primary geographic travel destination.
 * Acts as the parent node for One-To-Many relationships mapping localized travel packages and risk advisories.
 * * Architectural Layer: Persistence / ORM
 */
@Entity
@Table(name = "destinations")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@ToString(exclude = {"travelPackages", "travelAdvisories"}) // Prevent infinite recursion loops in logs
@EqualsAndHashCode(exclude = {"travelPackages", "travelAdvisories"})
public class Destination {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(nullable = false, unique = true)
    private String name;

    @Column(nullable = false)
    private String region;

    @Column(name = "best_season")
    private String bestSeason;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;

    // Relational mapping to Travel Packages
    @OneToMany(mappedBy = "destination", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<TravelPackage> travelPackages = new ArrayList<>();

    // Relational mapping to Travel Advisories
    @OneToMany(mappedBy = "destination", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<TravelAdvisory> travelAdvisories = new ArrayList<>();
}
