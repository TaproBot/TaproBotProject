package com.example.demo.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(name = "unrecognized_queries")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class UnrecognizedQuery {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "raw_query", nullable = false, columnDefinition = "TEXT")
    private String rawQuery;

    @ManyToOne
    @JoinColumn(name = "mapped_to_knowledge_id")
    private KnowledgeBase mappedToKnowledge;

    private Boolean resolved = false;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;
}
