-- Database creation
CREATE DATABASE IF NOT EXISTS aiwanderbot_db;
USE aiwanderbot_db;

-- 1. Knowledge Base Table
-- Stores static facts, general greetings, and reinforced learned responses.
CREATE TABLE IF NOT EXISTS knowledge_base (
    id INT AUTO_INCREMENT PRIMARY KEY,
    intent_keyword VARCHAR(255) NOT NULL,
    response_text TEXT NOT NULL,
    is_learned BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Travel Packages Table
-- Stores the dynamic data that will be populated from your NotebookLM research.
CREATE TABLE IF NOT EXISTS travel_packages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    destination VARCHAR(255) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2),
    duration_days INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Unrecognized Queries Table
-- Stores queries the bot fails to answer so the Machine Learning active loop can prompt users to map them later.
CREATE TABLE IF NOT EXISTS unrecognized_queries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    raw_query TEXT NOT NULL,
    mapped_to_knowledge_id INT DEFAULT NULL,
    resolved BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (mapped_to_knowledge_id) REFERENCES knowledge_base(id) ON DELETE SET NULL
);

-- Note: We will add the INSERT statements here once your NotebookLM data is ready!
