package com.example.demo.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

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

    // Internal mapping classes to prevent infinite recursion over persistent entity graphs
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
