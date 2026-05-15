package com.taprobot.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Data Transfer Object used by the Administrative interface to map an unrecognized query
 * to a verified static intent during Human-In-The-Loop training.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class TrainRequest {

    private Integer queryId;
    private String intentKeyword;
}
