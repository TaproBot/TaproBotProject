package com.taprobot.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Persistence entity dedicated to the Active Machine Learning Feedback Loop.
 * Stores unclassified utterances that dropped below the OpenNLP execution threshold for administrative review.
 */
@Entity
@Table(name = "unrecognized_queries")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UnrecognizedQuery {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "raw_query", nullable = false, columnDefinition = "TEXT")
    private String rawQuery;

    @Builder.Default
    @Column(nullable = false)
    private Boolean resolved = false;

    @Column(name = "resolved_at")
    private LocalDateTime resolvedAt;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;
}
