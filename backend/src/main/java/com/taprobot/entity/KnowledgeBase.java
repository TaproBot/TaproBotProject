package com.taprobot.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Persistence entity housing location-independent static FAQs, regulatory rules, and core conversational elements.
 * Targeted directly by OpenNLP categorization keywords.
 */
@Entity
@Table(name = "knowledge_base")
@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class KnowledgeBase {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "intent_keyword", nullable = false, unique = true)
    private String intentKeyword;

    @Column(name = "response_text", nullable = false, columnDefinition = "TEXT")
    private String responseText;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;
}
