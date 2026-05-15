package com.taprobot.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * Compound Data Transfer Object used to serialize a localized travel graph.
 * Prevents infinite recursion (StackOverflowError) by cleanly mapping persistent Hibernate entities
 * into flat, safe nested objects for JSON conversion.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DestinationResponsePayload {

    private String destinationName;
    private String region;
    private String bestSeason;
    private List<TravelPackageDTO> packages;
    private List<TravelAdvisoryDTO> advisories;

    /**
     * Internal DTO for decoupling TravelPackage persistence models.
     */
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class TravelPackageDTO {
        private Integer id;
        private String title;
        private String description;
        private java.math.BigDecimal price;
        private Integer durationDays;
    }

    /**
     * Internal DTO for decoupling TravelAdvisory persistence models.
     */
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class TravelAdvisoryDTO {
        private Integer id;
        private String category;
        private String advisoryText;
        private String severityLevel;
    }
}
