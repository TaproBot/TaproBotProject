package com.taprobot.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Persistence entity detailing predictive problem mitigation rules and safety warnings.
 * Relies on a Many-To-One Foreign Key relationship pointing back to the core Destination.
 */
@Entity
@Table(name = "travel_advisories")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TravelAdvisory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // Relational mapping pointing back to the parent Destination
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "destination_id", nullable = false)
    private Destination destination;

    @Column(nullable = false, length = 50)
    private String category; // 'CULTURAL', 'SCAM', 'WEATHER', 'TRANSIT'

    @Column(name = "advisory_text", nullable = false, columnDefinition = "TEXT")
    private String advisoryText;

    @Column(name = "severity_level", length = 50)
    private String severityLevel; // 'INFO', 'WARNING', 'CRITICAL'

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;
}
