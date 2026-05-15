package com.taprobot;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Root execution node for the TaproBot Backend.
 * Leverages the @SpringBootApplication meta-annotation to bootstrap Component Scanning,
 * Auto-Configuration heuristics, and dependency injection across the nested Java namespace.
 * * Architectural Layer: Framework Bootstrapper (Tier 2)
 */
@SpringBootApplication
public class BackendApplication {

    /**
     * Primary entry point delegating execution to the SpringApplication orchestrator,
     * triggering internal Tomcat deployment and OpenNLP lifecycle hooks.
     *
     * @param args Standard command-line string arguments.
     */
    public static void main(String[] args) {
        SpringApplication.run(BackendApplication.class, args);
    }

}
