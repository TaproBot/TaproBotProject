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
INSERT INTO aiwanderbot_db.knowledge_base (intent_keyword, response_text, is_learned) VALUES
('greeting', 'Ayubowan! Welcome to Sri Lanka. How can I assist with your travel plans today?', FALSE),

('visa_requirements', 'Visa procedures periodically shift, causing airport delays. Please obtain the mandatory Electronic Travel Authorization (ETA) online prior to arrival to bypass extensive queues.', FALSE),

('best_time_to_visit', 'Sri Lanka experiences dual monsoon seasons resulting in severe rainfall. It is highly recommended to pivot to the East Coast during July and August to avoid the torrential South Coast rain.', FALSE),

('tuktuk_advice', 'Overcharging and meter refusal by three-wheeler drivers remain persistent issues. Always agree on a price beforehand or use local ride-hailing applications like PickMe or Uber for transparent, metered fares.', FALSE),

('train_availability', 'The scenic Kandy-Ella railway journey is massively oversubscribed, and tourists often fail to secure reserved seating. Book 1st or 2nd class advance tickets via online portals like 12Go Asia instead of relying on unreserved 3rd class tickets bought on the day.', FALSE),

('temple_rules', 'It is illegal to mistreat Buddhist images, and tourists have been detained for posing improperly. You must strictly cover any tattoos and wear knee-covering clothing before visiting sites in the Cultural Triangle.', FALSE),

('health_dengue', 'The region experiences high rates of mosquito-borne illnesses, particularly dengue fever. Use high-DEET repellents and ensure you hold comprehensive travel insurance with medical evacuation provisions.', FALSE),

('power_cuts', 'Infrastructure issues within the electrical grid frequently cause power surges and short outages. While national blackouts have ended, it is advised to book accommodations equipped with backup diesel generators as a precaution.', FALSE),

('scam_spice_garden', 'Tuk-tuk drivers frequently detour tourists to high-pressure spice garden sales environments to secure personal commissions. Firmly decline unsolicited stops and stick to authorized botanical gardens.', FALSE),

('safari_booking', 'Tourists are frequently overcharged by street touts offering opaque package safari rates for Yala. Isolate the official national park entrance fees from the private jeep hiring costs to prevent financial exploitation.', FALSE),

('transport_status', 'The economic crisis and national fuel rationing have ended, meaning you can now travel freely without fuel tracking. However, be aware that rural transport constraints and recent cyclone damage may still affect mobility.', FALSE),

('unrecognized_query_fallback', 'I am sorry, I do not quite understand that specific request. Could you rephrase your question, or select from one of our popular topics?', FALSE),

('cultural_triangle_info', 'The Cultural Triangle focuses strictly on historical site information, ticketing logistics, and religious dress codes for locations like Sigiriya and Dambulla.', FALSE),

('hill_country_info', 'The Hill Country region is restricted to railway logistics, specifically the Colombo-Kandy-Ella line, and beautiful tea estate tours.', FALSE),

('southern_coast_info', 'The Southern Coast focuses heavily on beach itineraries, surf locations, and dynamic monsoon seasonality routing.', FALSE);

-- Travel Packages
INSERT INTO aiwanderbot_db.travel_packages (destination, title, description, price, duration_days) VALUES 
('Sigiriya', 'Sigiriya Rock Fortress Admission', 'Explore this iconic historical site in the Cultural Triangle. Please ensure your knees and shoulders are covered to respect strict local religious laws.', 30.00, 1),
('Dambulla', 'Dambulla Cave Temple Tour', 'Discover ancient Buddhist images inside the Cultural Triangle. Remember to strictly hide any Buddha tattoos prior to entry to avoid detainment.', 15.00, 1),
('Kandy', 'Temple of the Tooth Entry', 'Visit the sacred Temple of the Tooth. Strict dress codes apply, so please dress modestly to align with cultural laws before arriving.', 10.00, 1),
('Hill Country', 'Kandy-Ella Scenic Railway', 'Secure a 1st or 2nd class advance reserved seat on this massively oversubscribed train journey instead of relying on unreserved 3rd class day tickets.', 25.00, 1),
('Hill Country', 'Guided Tea Estate Tour', 'Wander through the lush tea estates of the Hill Country to learn about Sri Lanka''s famous tea production and history.', 20.00, 1),
('Galle', 'Southern Coast Beach Resort', 'Relax on the beautiful beaches of Galle. Please be aware that July and August experience heavy monsoon rains on this coast.', 150.00, 3),
('Trincomalee', 'East Coast Monsoon Pivot', 'Avoid the torrential South Coast rain during the dual monsoon seasons by dynamically pivoting your beach itinerary to the East Coast.', 120.00, 3),
('Yala National Park', 'Transparent Yala Safari', 'Experience wildlife safely. This package explicitly separates official national park entrance fees from private jeep costs to prevent financial exploitation by street touts.', 85.00, 1),
('Southern Coast', 'Coastal Surf Excursion', 'Hit the waves at top surf locations along the Southern Coast, dynamically routed to ensure optimal weather conditions.', 40.00, 2),
('Colombo', 'Safe Airport Transit', 'Avoid tuk-tuk meter refusal and overcharging with a transparent, metered transfer from the airport to your accommodation using recommended ride-hailing apps.', 15.00, 1);
