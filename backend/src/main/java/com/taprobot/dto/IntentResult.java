package com.taprobot.dto;

/**
 * A lightweight record class utilized by the OpenNLP inference engine.
 * Encapsulates the categorized intent classification and its calculated mathematical probability.
 *
 * @param intent     The highest-scoring string category evaluated by the NLP model.
 * @param confidence The decimal probability score indicating classification certainty.
 */
public record IntentResult(String intent, double confidence) {
}
