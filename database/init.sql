-- Disable Foreign Key checks temporarily to allow clean re-seeding
SET
    FOREIGN_KEY_CHECKS = 0;

-- Ensure Database Context
CREATE DATABASE IF NOT EXISTS taprobot_db CHARACTER
SET
    utf8mb4 COLLATE utf8mb4_unicode_ci;

USE taprobot_db;

-- ============================================================================
-- 1. DROP EXISTING SCHEMA TABLES (Clean Build)
-- ============================================================================
DROP TABLE IF EXISTS unrecognized_queries;

DROP TABLE IF EXISTS travel_packages;

DROP TABLE IF EXISTS travel_advisories;

DROP TABLE IF EXISTS destinations;

DROP TABLE IF EXISTS knowledge_base;

-- ============================================================================
-- 2. CREATE NORMALIZED RELATIONAL TABLES
-- ============================================================================
-- Destinations Table (Parent Entity)
CREATE TABLE
    destinations (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL UNIQUE,
        region VARCHAR(255) NOT NULL,
        best_season VARCHAR(255) DEFAULT 'Year-round',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE = InnoDB;

-- Travel Packages Table (Transactional Offerings mapped via Foreign Key)
CREATE TABLE
    travel_packages (
        id INT AUTO_INCREMENT PRIMARY KEY,
        destination_id INT NOT NULL,
        title VARCHAR(255) NOT NULL,
        description TEXT,
        price DECIMAL(10, 2) NOT NULL,
        duration_days INT DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_package_destination FOREIGN KEY (destination_id) REFERENCES destinations (id) ON DELETE CASCADE
    ) ENGINE = InnoDB;

-- Travel Advisories Table (Predictive Risk Framework mapped via Foreign Key)
CREATE TABLE
    travel_advisories (
        id INT AUTO_INCREMENT PRIMARY KEY,
        destination_id INT NOT NULL,
        category VARCHAR(50) NOT NULL, -- Enum validation: 'CULTURAL', 'SCAM', 'WEATHER', 'TRANSIT'
        advisory_text TEXT NOT NULL,
        severity_level VARCHAR(50) DEFAULT 'INFO', -- Enum validation: 'INFO', 'WARNING', 'CRITICAL'
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_advisory_destination FOREIGN KEY (destination_id) REFERENCES destinations (id) ON DELETE CASCADE
    ) ENGINE = InnoDB;

-- Knowledge Base Table (Deterministic Core Intent Processing)
CREATE TABLE
    knowledge_base (
        id INT AUTO_INCREMENT PRIMARY KEY,
        intent_keyword VARCHAR(255) NOT NULL UNIQUE,
        response_text TEXT NOT NULL,
        is_learned BOOLEAN DEFAULT FALSE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE = InnoDB;

-- Unrecognized Queries Table (Active Machine Learning Feedback Dashboard)
CREATE TABLE
    unrecognized_queries (
        id INT AUTO_INCREMENT PRIMARY KEY,
        raw_query TEXT NOT NULL,
        mapped_to_knowledge_id INT DEFAULT NULL,
        resolved BOOLEAN DEFAULT FALSE,
        resolved_at DATETIME DEFAULT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_unrecognized_mapping FOREIGN KEY (mapped_to_knowledge_id) REFERENCES knowledge_base (id) ON DELETE SET NULL
    ) ENGINE = InnoDB;

-- Re-enable Foreign Key constraints
SET
    FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 3. EXECUTE TARGETED DATA SEEDING
-- ============================================================================
-- Populate Core Destinations (Spanning Macro-Climatic Corridors)
INSERT INTO
    destinations (id, name, region, best_season)
VALUES
    (1, 'Sigiriya', 'Cultural Triangle', 'Year-round'),
    (
        2,
        'Kandy',
        'Central Highlands',
        'December to April'
    ),
    (
        3,
        'Nuwara Eliya',
        'Central Highlands',
        'February to April'
    ),
    (4, 'Ella', 'Uva Province', 'January to March'),
    (
        5,
        'Yala National Park',
        'Southern Coastal Corridor',
        'February to July'
    ),
    (
        6,
        'Galle Fort',
        'Southern Coastal Corridor',
        'November to April'
    ),
    (
        7,
        'Mirissa',
        'Southern Coastal Corridor',
        'December to March'
    ),
    (
        8,
        'Anuradhapura',
        'Cultural Triangle',
        'Year-round'
    ),
    (
        9,
        'Polonnaruwa',
        'Cultural Triangle',
        'Year-round'
    ),
    (10, 'Dambulla', 'Cultural Triangle', 'Year-round'),
    (
        11,
        'Udawalawe National Park',
        'Sabaragamuwa Province',
        'Year-round'
    ),
    (
        12,
        'Jaffna',
        'Northern Province',
        'May to September'
    ),
    (
        13,
        'Trincomalee',
        'Eastern Coast',
        'May to October'
    ),
    (
        14,
        'Arugam Bay',
        'Eastern Coast',
        'July to September'
    ),
    (
        15,
        'Bentota',
        'Southern Coastal Corridor',
        'January to April'
    ),
    (
        16,
        'Horton Plains National Park',
        'Central Highlands',
        'January to March'
    ),
    (
        17,
        'Colombo',
        'Western Province',
        'January to March'
    ),
    (
        18,
        'Negombo',
        'Western Province',
        'December to April'
    ),
    (
        19,
        'Minneriya National Park',
        'North Central Province',
        'July to October'
    ),
    (
        20,
        'Wilpattu National Park',
        'North Western Province',
        'February to October'
    ),
    (
        21,
        'Sinharaja Forest Reserve',
        'Sabaragamuwa Province',
        'December to April'
    ),
    (
        22,
        'Hikkaduwa',
        'Southern Coastal Corridor',
        'November to April'
    ),
    (
        23,
        'Pasikudah',
        'Eastern Coast',
        'May to September'
    ),
    (
        24,
        'Kalpitiya',
        'North Western Province',
        'November to April'
    ),
    (
        25,
        'Unawatuna',
        'Southern Coastal Corridor',
        'December to April'
    ),
    (
        26,
        'Tangalle',
        'Southern Coastal Corridor',
        'December to April'
    ),
    (
        27,
        'Weligama',
        'Southern Coastal Corridor',
        'December to April'
    ),
    (
        28,
        'Nilaveli',
        'Eastern Coast',
        'May to September'
    ),
    (
        29,
        'Adam''s Peak',
        'Central Highlands',
        'December to May'
    ),
    (
        30,
        'Kitulgala',
        'Sabaragamuwa Province',
        'December to March'
    ),
    (
        31,
        'Knuckles Mountain Range',
        'Central Highlands',
        'June to September'
    ),
    (
        32,
        'Pidurangala Rock',
        'Cultural Triangle',
        'Year-round'
    ),
    (
        33,
        'Matale',
        'Central Highlands',
        'January to March'
    ),
    (
        34,
        'Belihuloya',
        'Sabaragamuwa Province',
        'December to March'
    ),
    (
        35,
        'Habarana',
        'North Central Province',
        'July to October'
    ),
    (
        36,
        'Diyaluma Falls',
        'Uva Province',
        'December to March'
    ),
    (
        37,
        'Kudumbigala Monastery',
        'Eastern Coast',
        'May to September'
    ),
    (
        38,
        'Galkadawala',
        'North Central Province',
        'Year-round'
    ),
    (
        39,
        'Beruwala',
        'Western Province',
        'December to March'
    ),
    (
        40,
        'Nalanda Gedige',
        'Cultural Triangle',
        'Year-round'
    ),
    (
        41,
        'Tissamaharama',
        'Southern Coastal Corridor',
        'Year-round'
    ),
    (
        42,
        'Bundala National Park',
        'Southern Coastal Corridor',
        'September to March'
    ),
    (
        43,
        'Ratnapura',
        'Sabaragamuwa Province',
        'January to March'
    ),
    (
        44,
        'Ahangama',
        'Southern Coastal Corridor',
        'December to March'
    ),
    (
        45,
        'Dikwella',
        'Southern Coastal Corridor',
        'December to March'
    ),
    (
        46,
        'Hambantota',
        'Southern Coastal Corridor',
        'Year-round'
    ),
    (
        47,
        'Kalkudah',
        'Eastern Coast',
        'May to September'
    ),
    (
        48,
        'Mannar',
        'Northern Province',
        'May to September'
    ),
    (
        49,
        'Delft Island',
        'Northern Province',
        'May to September'
    ),
    (
        50,
        'Mihintale',
        'Cultural Triangle',
        'Year-round'
    );

-- Populate Localized Travel Packages (Explicitly bound to Primary Keys)
INSERT INTO
    travel_packages (
        destination_id,
        title,
        description,
        price,
        duration_days
    )
VALUES
    (
        1,
        'Sigiriya Rock Fortress Climb',
        'Guided early morning ascent to the UNESCO Lion Rock including fresco viewing and water gardens.',
        36.00,
        1
    ),
    (
        1,
        'Village Tour of Hiriwadunna',
        'Immersive cultural experience featuring a catamaran ride, traditional cooking demonstration, and bullock cart journey.',
        20.00,
        1
    ),
    (
        1,
        'Sigiriya Hot Air Ballooning',
        'Spectacular sunrise balloon flight over the Cultural Triangle and surrounding jungle canopy.',
        210.00,
        1
    ),
    (
        2,
        'Temple of the Tooth Relic Tour',
        'Detailed guided exploration of Sri Dalada Maligawa focusing on Kandyan architecture and Buddhist history.',
        15.00,
        1
    ),
    (
        2,
        'Peradeniya Botanical Gardens Walk',
        'Leisurely exploration of the 147-acre Royal Botanical Gardens featuring the giant Javan fig tree and orchid house.',
        10.00,
        1
    ),
    (
        2,
        'Kandyan Cultural Dance Show',
        'Evening performance showcasing traditional Sri Lankan drumming, fire walking, and vibrant costumes.',
        8.00,
        1
    ),
    (
        3,
        'Tea Estate and Factory Experience',
        'Comprehensive tour of a Nuwara Eliya tea plantation including plucking, processing, and tasting sessions.',
        18.00,
        1
    ),
    (
        3,
        'Hakgala Botanical Gardens Visit',
        'Exploration of high-altitude gardens established in 1861, famous for roses and mountain views.',
        12.00,
        1
    ),
    (
        3,
        'Horton Plains & World''s End Trek',
        'Early morning trek across the montane grasslands leading to a dramatic 880-meter escarpment drop.',
        45.00,
        1
    ),
    (
        4,
        'Nine Arch Bridge & Little Adam''s Peak',
        'Guided hiking tour covering Ella''s colonial-era railway bridge and a moderate climb for panoramic valley views.',
        15.00,
        1
    ),
    (
        4,
        'Ella Rock Sunrise Hike',
        'Challenging guided ascent through tea plantations and eucalyptus forests to Ella Rock summit.',
        25.00,
        1
    ),
    (
        4,
        'Diyaluma Falls Excursion',
        'Transport and guided hike to Sri Lanka''s second-highest waterfall, including swimming in natural rock pools.',
        30.00,
        1
    ),
    (
        5,
        'Yala Morning Leopard Safari',
        'Half-day private jeep safari focusing on apex predator tracking in Block 1 of the national park.',
        60.00,
        1
    ),
    (
        5,
        'Yala Full Day Wildlife Expedition',
        'Extensive 12-hour safari including deep park exploration, packed meals, and advanced tracking.',
        120.00,
        1
    ),
    (
        5,
        'Luxury Glamping & Safari Combo',
        'Overnight stay in a luxury tented camp bordering the park with multiple guided game drives included.',
        350.00,
        2
    ),
    (
        6,
        'Galle Fort Heritage Walk',
        'Historical walking tour of the 17th-century Dutch colonial fortress, lighthouse, and maritime museums.',
        20.00,
        1
    ),
    (
        6,
        'Traditional Gem & Jewellery Workshop',
        'Interactive session detailing traditional gemstone cutting, polishing, and setting techniques.',
        45.00,
        1
    ),
    (
        6,
        'Galle Coastal Cycling Tour',
        'Guided bicycle ride through local villages, paddy fields, and secluded coastal pathways.',
        35.00,
        1
    ),
    (
        7,
        'Mirissa Whale Watching Cruise',
        'Early morning boat expedition targeting blue whales, sperm whales, and dolphins in the deep Indian Ocean.',
        45.00,
        1
    ),
    (
        7,
        'Coconut Tree Hill Photography Tour',
        'Guided coastal walk securing optimal timing for photography at Mirissa''s iconic palm-covered dome.',
        10.00,
        1
    ),
    (
        7,
        'Snorkeling with Sea Turtles',
        'Guided aquatic excursion to offshore reefs heavily populated by green and loggerhead turtles.',
        30.00,
        1
    ),
    (
        8,
        'Anuradhapura Sacred City Cycling',
        'Bicycle rental and expert historical guidance through the vast ruins, stupas, and the Sri Maha Bodhi tree.',
        25.00,
        1
    ),
    (
        8,
        'Mihintale Sunset Pilgrimage',
        'Guided climb up 1,840 granite steps to the mountain peak considered the birthplace of Buddhism in Sri Lanka.',
        15.00,
        1
    ),
    (
        8,
        'Ancient Monastic Ruins Tour',
        'In-depth archaeological tour focusing on the Abhayagiri Vihara and Jetavanaramaya complexes.',
        30.00,
        1
    ),
    (
        9,
        'Polonnaruwa Archaeological Cycle Tour',
        'Exploration of medieval capital ruins including the Royal Palace and Gal Vihara rock sculptures.',
        25.00,
        1
    ),
    (
        9,
        'Parakrama Samudra Boat Ride',
        'Relaxing late afternoon boat tour on the massive ancient irrigation reservoir built by King Parakramabahu.',
        20.00,
        1
    ),
    (
        9,
        'Traditional Rice and Curry Masterclass',
        'Hands-on culinary experience utilizing locally sourced ingredients and traditional clay pot cooking.',
        35.00,
        1
    ),
    (
        10,
        'Dambulla Golden Cave Temple Ascent',
        'Exploration of the five historic caverns housing 150 Buddha statues and intricate ceiling murals.',
        15.00,
        1
    ),
    (
        10,
        'Popham''s Arboretum Night Walk',
        'Specialized nocturnal nature trail focusing on spotting the rare slender loris and indigenous owls.',
        22.00,
        1
    ),
    (
        10,
        'Ibbankatuwa Megalithic Tombs Visit',
        'Guided tour of the pre-historic burial site dating back to the Iron Age.',
        12.00,
        1
    ),
    (
        11,
        'Udawalawe Elephant Safari',
        'Half-day jeep safari renowned for guaranteed wild Asian elephant sightings in open grassland terrain.',
        45.00,
        1
    ),
    (
        11,
        'Elephant Transit Home Visit',
        'Guided educational tour observing the rehabilitation and feeding of orphaned elephant calves.',
        10.00,
        1
    ),
    (
        11,
        'Udawalawe Reservoir Bird Watching',
        'Specialized ornithological tour targeting raptors and waterbirds along the park''s central water source.',
        35.00,
        1
    ),
    (
        12,
        'Jaffna Fort & Library Heritage Tour',
        'Exploration of northern colonial architecture and the culturally significant Jaffna Public Library.',
        20.00,
        1
    ),
    (
        12,
        'Nallur Kandaswamy Kovil Experience',
        'Guided visit to the premier Hindu temple in the north, detailing Dravidian architecture and daily rituals.',
        15.00,
        1
    ),
    (
        12,
        'Delft Island Excursion',
        'Ferry trip to the remote island known for wild horses, baobab trees, and ancient coral-stone ruins.',
        40.00,
        1
    ),
    (
        13,
        'Pigeon Island Snorkeling Adventure',
        'Marine sanctuary excursion featuring shallow-water snorkeling alongside blacktip reef sharks and colorful coral.',
        50.00,
        1
    ),
    (
        13,
        'Koneswaram Temple & Fort Frederick',
        'Visit to the historic Hindu temple situated on Swami Rock offering dramatic oceanic vistas.',
        15.00,
        1
    ),
    (
        13,
        'Trincomalee Deep Sea Fishing',
        'Half-day charter boat fishing trip equipped with modern angling gear and local guides.',
        120.00,
        1
    ),
    (
        14,
        'Arugam Bay Surf Lesson for Beginners',
        'Two-hour professional surf coaching session including board rental on beginner-friendly point breaks.',
        30.00,
        1
    ),
    (
        14,
        'Kumana National Park Bird Safari',
        'Jeep excursion into the eastern wildlife sanctuary famous for dense migratory bird populations and leopards.',
        55.00,
        1
    ),
    (
        14,
        'Lagoon Kayaking & Mangrove Tour',
        'Peaceful guided kayak journey exploring coastal estuarine ecosystems and local wildlife.',
        25.00,
        1
    ),
    (
        15,
        'Bentota River Madu Ganga Safari',
        'Motorboat journey through dense mangrove tunnels targeting monitor lizards, crocodiles, and river birds.',
        25.00,
        1
    ),
    (
        15,
        'Brief Garden Landscape Tour',
        'Visit to the artistic and highly curated tropical gardens designed by Bevis Bawa.',
        15.00,
        1
    ),
    (
        15,
        'Bentota Water Sports Package',
        'Adrenaline package including jet skiing, windsurfing, and speed boat rides on the coastal lagoon.',
        65.00,
        1
    ),
    (
        16,
        'Horton Plains Ecology Walk',
        'Guided botanical and zoological trek through high-altitude cloud forests and grasslands.',
        40.00,
        1
    ),
    (
        16,
        'Baker''s Falls Photography Tour',
        'Focused trekking session geared towards landscape photography at the park''s major cascade.',
        35.00,
        1
    ),
    (
        16,
        'Sambar Deer Tracking Expedition',
        'Specialized early morning wildlife observation focusing on the park''s dense Sambar deer population.',
        45.00,
        1
    ),
    (
        17,
        'Colombo City Highlights Tuk-Tuk Tour',
        'Open-air transit covering the Red Mosque, Gangaramaya Temple, Independence Square, and Galle Face Green.',
        30.00,
        1
    ),
    (
        17,
        'Colombo Street Food Tasting Walk',
        'Evening culinary tour sampling kottu roti, hoppers, and isso vade safely through Pettah markets.',
        35.00,
        1
    ),
    (
        17,
        'National Museum Historical Tour',
        'Expert-led walkthrough of Sri Lanka''s largest museum housing royal regalia and ancient artifacts.',
        15.00,
        1
    ),
    (
        18,
        'Negombo Fish Market Early Morning Visit',
        'Vibrant cultural tour observing the massive daily seafood auction and traditional drying techniques.',
        15.00,
        1
    ),
    (
        18,
        'Muthurajawela Marsh Boat Tour',
        'Eco-tourism boat ride through the coastal peat bog highlighting avian diversity and marsh ecology.',
        30.00,
        1
    ),
    (
        18,
        'Dutch Canal Cycling Tour',
        'Leisurely bicycle route following the historic Hamilton Canal connecting coastal fishing villages.',
        25.00,
        1
    ),
    (
        19,
        'Minneriya Elephant Gathering Safari',
        'Afternoon jeep safari to witness the seasonal congregation of hundreds of wild elephants around the reservoir.',
        50.00,
        1
    ),
    (
        19,
        'Minneriya Primate Observation Walk',
        'Guided forest margin walk focusing on identifying purple-faced langurs and macaque troops.',
        30.00,
        1
    ),
    (
        19,
        'Minneriya Night Safari Expedition',
        'Special permit nocturnal drive utilizing infrared lighting to spot elusive civets and jungle cats.',
        85.00,
        1
    ),
    (
        20,
        'Wilpattu Leopard Tracking Safari',
        'Full-day specialized tracking expedition in Sri Lanka''s largest park, known for dense leopard populations around natural lakes.',
        110.00,
        1
    ),
    (
        20,
        'Wilpattu Sloth Bear Morning Drive',
        'Targeted early morning game drive focusing on spotting the highly elusive Sri Lankan sloth bear.',
        65.00,
        1
    ),
    (
        20,
        'Wilpattu Ancient Ruins Safari',
        'Combined wildlife and historical jeep tour exploring the remnants of early Sinhalese civilization within the park.',
        70.00,
        1
    ),
    (
        21,
        'Sinharaja Deep Rainforest Trek',
        'Immersive full-day hike into the UNESCO Biosphere Reserve focusing on endemic flora and avian species.',
        45.00,
        1
    ),
    (
        21,
        'Sinharaja Butterfly & Insect Trail',
        'Specialized entomological tour identifying rare butterflies and the unique ecology of the tropical canopy.',
        35.00,
        1
    ),
    (
        21,
        'Sinharaja Night Jungle Walk',
        'Guided nocturnal excursion to observe glowing fungi, tree frogs, and nocturnal reptiles safely.',
        30.00,
        1
    ),
    (
        22,
        'Hikkaduwa Coral Reef Glass Bottom Boat',
        'Family-friendly marine observation tour over the coastal coral sanctuary without requiring swimming skills.',
        20.00,
        1
    ),
    (
        22,
        'Hikkaduwa Surfing Masterclass',
        'Intensive half-day surfing instruction covering wave mechanics, board control, and ocean safety.',
        45.00,
        1
    ),
    (
        22,
        'Tsunami Photo Museum Visit',
        'Sobering educational tour detailing the 2004 disaster impact and regional recovery efforts.',
        10.00,
        1
    ),
    (
        23,
        'Pasikudah Bay Shallow Water Snorkeling',
        'Relaxed guided snorkeling in the exceptionally calm and shallow turquoise waters of the eastern bay.',
        25.00,
        1
    ),
    (
        23,
        'Pasikudah Catamaran Sailing',
        'Tranquil late afternoon sailing experience on a traditional twin-hulled vessel viewing the sunset.',
        40.00,
        1
    ),
    (
        23,
        'Batticaloa Lagoon Kayaking',
        'Guided paddle journey exploring the interconnected eastern estuarine system and local fishing practices.',
        30.00,
        1
    ),
    (
        24,
        'Kalpitiya Kite Surfing Introductory Course',
        'Professional wind and kite control instruction in one of Asia''s premier flat-water lagoons.',
        80.00,
        1
    ),
    (
        24,
        'Kalpitiya Dolphin Watching Expedition',
        'Offshore boat ride encountering massive super-pods of spinner dolphins in the Indian Ocean.',
        50.00,
        1
    ),
    (
        24,
        'Bar Reef Scuba Diving Excursion',
        'Certified diving trip to Sri Lanka''s largest coral reef system, known for manta rays and reef sharks.',
        95.00,
        1
    ),
    (
        25,
        'Unawatuna Jungle Beach Trek',
        'Short guided coastal hike leading to a secluded, crescent-shaped cove ideal for swimming.',
        15.00,
        1
    ),
    (
        25,
        'Unawatuna Scuba Diving Discovery',
        'PADI introductory dive course exploring coastal shipwrecks and vibrant marine ecosystems.',
        85.00,
        1
    ),
    (
        25,
        'Unawatuna Culinary Cooking Class',
        'Interactive lesson on preparing traditional southern Sri Lankan seafood curries.',
        35.00,
        1
    ),
    (
        26,
        'Tangalle Rekawa Turtle Watch',
        'Nighttime conservation tour observing marine turtles nesting on protected southern beaches.',
        25.00,
        1
    ),
    (
        26,
        'Mulkirigala Rock Temple Ascent',
        'Guided climb up a massive rock monolith featuring ancient cave murals and panoramic jungle views.',
        20.00,
        1
    ),
    (
        26,
        'Tangalle Silent Beach Relaxation Tour',
        'Arranged transport and setup at one of the south coast''s most pristine and isolated sandy stretches.',
        15.00,
        1
    ),
    (
        27,
        'Weligama Surf Camp Experience',
        'Multi-day intensive surfing program utilizing the gentle, rolling waves of the expansive bay.',
        150.00,
        3
    ),
    (
        27,
        'Weligama Snake Farm Conservation Visit',
        'Educational tour of an Ayurvedic facility housing and rehabilitating venomous Sri Lankan reptiles.',
        12.00,
        1
    ),
    (
        27,
        'Stilt Fisherman Photography Excursion',
        'Arranged optimal viewing and photography session of the iconic traditional anglers at sunset.',
        15.00,
        1
    ),
    (
        28,
        'Nilaveli Beach Resort Day Pass',
        'Full access to luxury coastal amenities, private beach loungers, and marine recreational equipment.',
        40.00,
        1
    ),
    (
        28,
        'Nilaveli Scuba Diving Certification',
        'Multi-day PADI open water certification course utilizing the clear eastern seaboard waters.',
        350.00,
        4
    ),
    (
        28,
        'Nilaveli Deep Sea Snorkeling',
        'Advanced guided snorkeling trip reaching deeper coral formations off the coast.',
        45.00,
        1
    ),
    (
        29,
        'Adam''s Peak Midnight Pilgrimage',
        'Strenuous nocturnal ascent alongside pilgrims to view the sacred footprint and spectacular dawn shadow.',
        25.00,
        1
    ),
    (
        29,
        'Maskeliya Tea Estate Trek',
        'Guided hike through the lush, high-altitude tea plantations surrounding the base of the sacred mountain.',
        20.00,
        1
    ),
    (
        29,
        'Peak Wilderness Sanctuary Ecology Tour',
        'Daytime biological survey identifying rare highland flora and endemic bird species.',
        35.00,
        1
    ),
    (
        30,
        'Kitulgala White Water Rafting',
        'Thrilling descent down the Kelani River navigating grade-three rapids through thick jungle canopy.',
        40.00,
        1
    ),
    (
        30,
        'Kitulgala Canyoning and Waterfall Abseiling',
        'High-adrenaline adventure involving rock sliding, plunge pool jumps, and rope descents.',
        55.00,
        1
    ),
    (
        30,
        'Belilena Cave Exploration',
        'Guided archaeological tour of a prehistoric cavern revealing early human skeletal remains.',
        18.00,
        1
    ),
    (
        31,
        'Knuckles Mountain Range Trekking',
        'Immersive full-day hike traversing cloud forests, terraced rice fields, and remote mountain villages.',
        50.00,
        1
    ),
    (
        31,
        'Corbett''s Gap Viewpoint Safari',
        'Jeep excursion to a dramatic wind-swept mountain pass offering sheer drops and panoramic vistas.',
        45.00,
        1
    ),
    (
        31,
        'Meemure Isolated Village Expedition',
        'Cultural overnight journey to one of Sri Lanka''s most remote and traditional mountain settlements.',
        120.00,
        2
    ),
    (
        32,
        'Pidurangala Rock Sunset Climb',
        'Guided ascent of the rocky monolith adjacent to Sigiriya, offering unmatched views of the Lion Rock.',
        20.00,
        1
    ),
    (
        32,
        'Pidurangala Ancient Cave Temple Tour',
        'Exploration of the reclining Buddha statue and monastic ruins located halfway up the rock face.',
        10.00,
        1
    ),
    (
        32,
        'Pidurangala Jungle Birding Walk',
        'Early morning ornithological walk circling the base of the rock through dense dry-zone forest.',
        25.00,
        1
    ),
    (
        33,
        'Matale Spice Garden Interactive Tour',
        'Educational botanical tour demonstrating the cultivation and medicinal applications of indigenous spices.',
        15.00,
        1
    ),
    (
        33,
        'Aluviharaya Rock Cave Temple Visit',
        'Historical tour of the site where Buddhist scriptures were first committed to writing on palm leaves.',
        18.00,
        1
    ),
    (
        33,
        'Muthumariamman Hindu Temple Exploration',
        'Guided architectural tour of the towering, vibrantly decorated Dravidian religious complex.',
        12.00,
        1
    ),
    (
        34,
        'Belihuloya River Bathing & Picnic',
        'Relaxing eco-tour featuring swimming in crystal clear mountain streams and a traditional local lunch.',
        30.00,
        1
    ),
    (
        34,
        'Bambarakanda Falls Trek',
        'Challenging hike to the base of Sri Lanka''s tallest waterfall, situated deep within pine forests.',
        35.00,
        1
    ),
    (
        34,
        'Samanalawewa Reservoir Cycling Tour',
        'Scenic mountain biking route circling the massive hydro-catchment lake surrounded by peaks.',
        40.00,
        1
    ),
    (
        35,
        'Habarana Elephant Back Safari',
        'Controversial but historically significant guided ride through local jungle pathways and rivers.',
        40.00,
        1
    ),
    (
        35,
        'Habarana Village Bullock Cart Ride',
        'Authentic traditional transport experience through rural farming communities and lotus-filled lakes.',
        20.00,
        1
    ),
    (
        35,
        'Hurulu Eco Park Jeep Safari',
        'Wildlife excursion targeting seasonal elephant migrations in a lesser-known biosphere reserve.',
        45.00,
        1
    ),
    (
        36,
        'Diyaluma Falls Upper Pools Hike',
        'Strenuous but rewarding climb to the summit of the waterfall, granting access to natural infinity pools.',
        35.00,
        1
    ),
    (
        36,
        'Koslanda Rubber Plantation Tour',
        'Educational walkthrough of the surrounding valleys detailing the rubber tapping and production process.',
        15.00,
        1
    ),
    (
        36,
        'Diyaluma Rappelling Adventure',
        'Extreme sports experience involving rope descent down the sheer rock face of the falls.',
        85.00,
        1
    ),
    (
        37,
        'Kudumbigala Ancient Monastery Trek',
        'Hike up to the remote 2,000-year-old forest hermitage featuring the only cylindrical stupa in Sri Lanka.',
        25.00,
        1
    ),
    (
        37,
        'Panama Village Coastal Walk',
        'Guided cultural stroll through a quiet eastern village known for traditional fishing and sand dunes.',
        15.00,
        1
    ),
    (
        37,
        'Kudumbigala Rock Bouldering',
        'Supervised climbing experience navigating the massive granite outcrops surrounding the monastery.',
        40.00,
        1
    ),
    (
        38,
        'Galkadawala Sustainable Living Tour',
        'Insightful visit to a community-run eco-village utilizing solar power, mud architecture, and organic farming.',
        30.00,
        1
    ),
    (
        38,
        'Galkadawala Forest Birding',
        'Specialized tracking of dry-zone avian species around the restored ancient irrigation tanks.',
        25.00,
        1
    ),
    (
        38,
        'Traditional Sri Lankan Pottery Class',
        'Hands-on artisan workshop teaching ancient clay molding techniques used in rural villages.',
        20.00,
        1
    ),
    (
        39,
        'Beruwala Lighthouse Boat Trip',
        'Scenic boat ride to Barberyn Island to explore the functioning historic lighthouse and coastal views.',
        25.00,
        1
    ),
    (
        39,
        'Ketchimalai Mosque Heritage Tour',
        'Visit to one of Sri Lanka''s oldest Islamic sites, featuring striking white Moorish architecture.',
        10.00,
        1
    ),
    (
        39,
        'Beruwala Deep Sea Fishing',
        'Chartered marine angling excursion targeting marlin, sailfish, and tuna off the western coast.',
        110.00,
        1
    ),
    (
        40,
        'Nalanda Gedige Architectural Tour',
        'Guided analysis of the unique 8th-century stone temple blending Hindu Pallava and Buddhist aesthetics.',
        15.00,
        1
    ),
    (
        40,
        'Bowatenna Reservoir Picnic',
        'Leisurely afternoon excursion to the nearby scenic dam surrounded by dense tropical foliage.',
        20.00,
        1
    ),
    (
        40,
        'Nalanda Spice and Herbal Walk',
        'Exploration of rural agro-forestry practices and traditional natural medicine cultivation.',
        18.00,
        1
    ),
    (
        41,
        'Tissamaharama Raja Maha Vihara Visit',
        'Guided pilgrimage to the massive white stupa housing sacred relics dating back to the 2nd century BC.',
        12.00,
        1
    ),
    (
        41,
        'Tissa Wewa Lake Sunset Cruise',
        'Tranquil boat ride on the ancient reservoir renowned for massive flocks of roosting waterbirds at dusk.',
        20.00,
        1
    ),
    (
        41,
        'Tissa Village Cycling Tour',
        'Pedal-powered exploration of the vast paddy fields and rural communities surrounding the town.',
        25.00,
        1
    ),
    (
        42,
        'Bundala Wetland Bird Safari',
        'Early morning jeep tour of the Ramsar wetland globally recognized for massive flocks of Greater Flamingos.',
        45.00,
        1
    ),
    (
        42,
        'Bundala Salt Pan Ecology Walk',
        'Guided educational tour detailing coastal salt extraction processes and the specialized local ecosystem.',
        20.00,
        1
    ),
    (
        42,
        'Bundala Marine Turtle Night Watch',
        'Responsible eco-tourism observation of endangered sea turtles nesting along the park''s isolated coastline.',
        35.00,
        1
    ),
    (
        43,
        'Ratnapura Gem Mine Descent',
        'Fascinating tour demonstrating traditional, manual vertical shaft mining techniques for sapphires and rubies.',
        30.00,
        1
    ),
    (
        43,
        'Maha Saman Devalaya Pilgrimage',
        'Visit to the major shrine dedicated to the guardian deity of Adam''s Peak, featuring intricate carvings.',
        15.00,
        1
    ),
    (
        43,
        'Bopath Ella Waterfall Trek',
        'Guided hike to a spectacular leaf-shaped waterfall hidden deep within the Sabaragamuwa forests.',
        25.00,
        1
    ),
    (
        44,
        'Ahangama Surf Guiding',
        'Intermediate-level surf coaching analyzing wave positioning and maneuver execution on reef breaks.',
        40.00,
        1
    ),
    (
        44,
        'Handunugoda Tea Estate Tour',
        'Visit to the unique low-elevation plantation famous for producing highly sought-after Virgin White Tea.',
        20.00,
        1
    ),
    (
        44,
        'Ahangama Yoga and Wellness Retreat',
        'Full-day holistic program including guided meditation, Vinyasa yoga, and Ayurvedic meals.',
        85.00,
        1
    ),
    (
        45,
        'Dikwella Blowhole Excursion',
        'Transport and guided viewing of the Hummanaya Blowhole, the second largest marine geyser in the world.',
        15.00,
        1
    ),
    (
        45,
        'Wewurukannala Vihara Temple Visit',
        'Exploration of the towering 160-foot seated Buddha statue and the intricate tunnel of horrors.',
        12.00,
        1
    ),
    (
        45,
        'Hiriketiya Horseshoe Bay Surfing',
        'Board rental and casual surfing in a highly popular, exceptionally scenic hidden jungle cove.',
        30.00,
        1
    ),
    (
        46,
        'Hambantota Dry Zone Botanical Gardens Walk',
        'Leisurely exploration of the expansive gardens showcasing arid climate flora from around the globe.',
        15.00,
        1
    ),
    (
        46,
        'Shangri-La Artisan Village Experience',
        'Interactive tour of a curated cultural village demonstrating local weaving, pottery, and mask making.',
        25.00,
        1
    ),
    (
        46,
        'Hambantota Coastal Fishing Experience',
        'Participatory excursion with local fishermen utilizing traditional net casting techniques in the surf.',
        35.00,
        1
    ),
    (
        47,
        'Kalkudah Shallow Bay Swimming',
        'Relaxed guided beach day taking advantage of the exceptionally calm, reef-protected eastern waters.',
        20.00,
        1
    ),
    (
        47,
        'Kalkudah Marine Ecosystem Snorkeling',
        'Boat-assisted excursion to near-shore coral patches featuring diverse tropical fish populations.',
        35.00,
        1
    ),
    (
        47,
        'Kalkudah Beach BBQ and Bonfire',
        'Evening culinary experience featuring freshly caught local seafood prepared over open beach flames.',
        45.00,
        1
    ),
    (
        48,
        'Mannar Baobab Tree & Fort Tour',
        'Exploration of the historic Portuguese fortress and the massive ancient African Baobab trees.',
        25.00,
        1
    ),
    (
        48,
        'Talaimannar Sand Dune 4x4 Drive',
        'Off-road vehicle adventure reaching the edge of Adam''s Bridge, a chain of shoals connecting to India.',
        50.00,
        1
    ),
    (
        48,
        'Mannar Bird Sanctuary Observation',
        'Specialized ornithological tour of the causeway shallows, home to immense flocks of migratory flamingos.',
        35.00,
        1
    ),
    (
        49,
        'Delft Island Wild Pony Jeep Tour',
        'Rugged transport traversing the coral-stone island to locate herds of feral horses left by the Dutch.',
        35.00,
        1
    ),
    (
        49,
        'Delft Island Dutch Hospital Ruins',
        'Historical walk analyzing the remnants of colonial-era medical architecture built from coral.',
        15.00,
        1
    ),
    (
        49,
        'Delft Growing Rock & Giant Footprint Visit',
        'Guided mystical tour of the island''s localized legends and peculiar geological formations.',
        18.00,
        1
    ),
    (
        50,
        'Mihintale Full Moon Poya Experience',
        'Intense cultural immersion participating in mass Buddhist chanting and lantern lighting ceremonies.',
        20.00,
        1
    ),
    (
        50,
        'Kantaka Cetiya Stupa Exploration',
        'Archaeological deep-dive into the massive ancient brick mound and its highly detailed stone carvings.',
        15.00,
        1
    ),
    (
        50,
        'Mihintale Hospital Monastic Ruins Walk',
        'Guided analysis of the world''s oldest recorded hospital complex, including stone medicinal baths.',
        18.00,
        1
    );

-- Populate Localized Travel Advisories (Predictive Logistical Problem Mitigation)
INSERT INTO
    travel_advisories (
        destination_id,
        category,
        advisory_text,
        severity_level
    )
VALUES
    (
        1,
        'CULTURAL',
        'Ascent to the summit requires modest clothing out of respect for ancient monastic ruins. Avoid displaying Buddha tattoos.',
        'WARNING'
    ),
    (
        1,
        'WEATHER',
        'Extreme heat and high humidity during midday climbs. Wasp swarms are occasionally active near the Lion Paw terrace.',
        'CRITICAL'
    ),
    (
        2,
        'TRANSIT',
        'Reserved seating train tickets from Kandy to Ella sell out 30+ days in advance. Last-minute boarding requires standing in 3rd class.',
        'CRITICAL'
    ),
    (
        2,
        'CULTURAL',
        'Strict knee and shoulder covering mandated at the Temple of the Tooth. Footwear must be deposited at the external counter.',
        'CRITICAL'
    ),
    (
        3,
        'WEATHER',
        'High-altitude microclimate results in uncharacteristically cold nighttime temperatures. Thermal layers are highly recommended.',
        'INFO'
    ),
    (
        3,
        'SCAM',
        'Aggressive touts near tea factories may apply hard-sell tactics for overpriced, non-authentic export teas.',
        'WARNING'
    ),
    (
        4,
        'TRANSIT',
        'Tuk-tuk operators heavily inflate prices for the short transit from the town center to the Nine Arch Bridge. Always negotiate prior.',
        'WARNING'
    ),
    (
        4,
        'WEATHER',
        'Trails to Ella Rock become severely degraded and slippery during sudden afternoon downpours. Trekking poles advised.',
        'WARNING'
    ),
    (
        5,
        'SCAM',
        'Unofficial jeep operators outside the park gate attempt to charge fake entrance fees. Only pay at the official wildlife counter.',
        'CRITICAL'
    ),
    (
        5,
        'WEATHER',
        'The park occasionally closes completely in September/October due to extreme drought conditions. Verify access before travel.',
        'CRITICAL'
    ),
    (
        6,
        'SCAM',
        'Gemstone vendors within the Fort may sell synthetic stones to uninformed tourists. Demand official gemological certification.',
        'WARNING'
    ),
    (
        6,
        'WEATHER',
        'The southwestern monsoon brings severe seasonal flooding from May to September, occasionally rendering coastal roads impassable.',
        'CRITICAL'
    ),
    (
        7,
        'SCAM',
        'Instances of drink spiking have been reported at late-night beach parties. Never leave beverages unattended.',
        'CRITICAL'
    ),
    (
        7,
        'WEATHER',
        'Ocean currents generate dangerous rip tides during the off-season. Heed red flag warnings on the beach.',
        'WARNING'
    ),
    (
        8,
        'CULTURAL',
        'Photography with your back turned to a Buddha statue is considered highly offensive and can result in police detention.',
        'CRITICAL'
    ),
    (
        8,
        'TRANSIT',
        'The archaeological zone is massive. Attempting to walk between sites in the midday sun leads to heat exhaustion; rent bicycles.',
        'INFO'
    ),
    (
        9,
        'SCAM',
        'Fake tour guides operate near the Gal Vihara. Ensure your guide possesses a valid Sri Lanka Tourism Development Authority badge.',
        'WARNING'
    ),
    (
        9,
        'CULTURAL',
        'Footwear must be removed on the sun-baked stone terraces of the stupas. Carry thick socks to prevent sole burns.',
        'INFO'
    ),
    (
        10,
        'CULTURAL',
        'Monkeys near the cave temple entrance are aggressive and will snatch food, water bottles, and sunglasses. Secure all loose items.',
        'WARNING'
    ),
    (
        10,
        'TRANSIT',
        'The climb consists of steep, uneven stairs. Not recommended for travelers with severe mobility impairments.',
        'INFO'
    ),
    (
        11,
        'SCAM',
        'Safari drivers may attempt to overcrowd jeeps to maximize profits. Confirm a private or limited-capacity vehicle in writing.',
        'WARNING'
    ),
    (
        11,
        'WEATHER',
        'Dust levels during the dry season require face coverings for respiratory protection during open-jeep safaris.',
        'INFO'
    ),
    (
        12,
        'WEATHER',
        'Extremely high temperatures peak between April and August. Hydration and UV protection are mandatory.',
        'WARNING'
    ),
    (
        12,
        'CULTURAL',
        'The northern province remains deeply conservative. Modest beachwear and respectful public behavior are highly advised.',
        'INFO'
    ),
    (
        13,
        'WEATHER',
        'Monsoonal shifts dictate the season. The eastern sea is dangerously rough from November to March; swimming is prohibited.',
        'CRITICAL'
    ),
    (
        13,
        'SCAM',
        'Operators may charge inflated prices for Pigeon Island boat transfers. Book through registered hotels or official diving centers.',
        'WARNING'
    ),
    (
        14,
        'TRANSIT',
        'Long-distance bus travel from Colombo to Arugam Bay is grueling and often features reckless driving. Consider private transit.',
        'WARNING'
    ),
    (
        14,
        'SCAM',
        'Board rentals on the main point can be arbitrarily overpriced for foreigners. Compare rates at multiple surf shacks.',
        'INFO'
    ),
    (
        15,
        'SCAM',
        'Spice gardens along the coastal road often operate on high-pressure sales commissions. Exercise extreme caution purchasing herbal cures.',
        'WARNING'
    ),
    (
        15,
        'WEATHER',
        'The Bentota river experiences tidal surges. Only utilize boat safaris equipped with standardized life jackets.',
        'WARNING'
    ),
    (
        16,
        'WEATHER',
        'Dense fog frequently obscures the World''s End viewpoint after 9:30 AM. Entrance before 7:00 AM is critical for visibility.',
        'CRITICAL'
    ),
    (
        16,
        'CULTURAL',
        'Plastic bags and disposable bottles are strictly prohibited and will be confiscated at the national park entrance gate.',
        'INFO'
    ),
    (
        17,
        'SCAM',
        'Colombo tuk-tuk drivers frequently claim meters are broken. Insist on the meter or utilize ride-hailing apps like PickMe.',
        'CRITICAL'
    ),
    (
        17,
        'TRANSIT',
        'Severe gridlock traffic paralyzes the city center during weekday rush hours (16:00-19:00). Plan airport transits accordingly.',
        'WARNING'
    ),
    (
        18,
        'SCAM',
        'Beach touts offering unsolicited city tours are often funneling tourists to commission-based gem or souvenir shops.',
        'WARNING'
    ),
    (
        18,
        'CULTURAL',
        'While highly westernized, public consumption of alcohol outside of licensed premises remains strictly prohibited.',
        'INFO'
    ),
    (
        19,
        'WEATHER',
        'Elephant gatherings are highly dependent on reservoir water levels, which fluctuate drastically based on annual rainfall.',
        'INFO'
    ),
    (
        19,
        'TRANSIT',
        'Jeep congestion during the peak "Gathering" season can be intense, causing significant dust and traffic jams inside the park.',
        'WARNING'
    ),
    (
        20,
        'TRANSIT',
        'Wilpattu encompasses dense, rugged jungle. Jeeps without 4x4 capabilities frequently get bogged down in mud during rains.',
        'WARNING'
    ),
    (
        20,
        'WEATHER',
        'Deep forest canopy limits cellular reception to zero. Prepare for total disconnection during the safari.',
        'INFO'
    ),
    (
        21,
        'WEATHER',
        'Leeches are ubiquitous in the rainforest undergrowth. Leech socks and heavy insect repellent are absolutely mandatory.',
        'CRITICAL'
    ),
    (
        21,
        'TRANSIT',
        'Access roads to the reserve entrances are unpaved and severely degraded. Standard sedans cannot make the journey.',
        'WARNING'
    ),
    (
        22,
        'SCAM',
        'Sea turtle hatcheries sometimes operate unethically as tourist traps rather than conservation efforts. Research before visiting.',
        'WARNING'
    ),
    (
        22,
        'CULTURAL',
        'The beachfront nightlife is vibrant, but narcotics are strictly illegal in Sri Lanka and carry severe prison sentences.',
        'CRITICAL'
    ),
    (
        23,
        'WEATHER',
        'While the bay is shallow, sudden drop-offs exist near the reef edges. Non-swimmers should remain close to shore.',
        'WARNING'
    ),
    (
        23,
        'CULTURAL',
        'The eastern coast is recovering economically. Refrain from photographing military installations or checkpoints.',
        'CRITICAL'
    ),
    (
        24,
        'WEATHER',
        'High-velocity winds make conditions perfect for kite surfing but challenging for standard beach relaxation and sunbathing.',
        'INFO'
    ),
    (
        24,
        'SCAM',
        'Unlicensed boat operators offer dolphin watching tours without radar or safety gear. Verify maritime licenses before boarding.',
        'WARNING'
    ),
    (
        25,
        'TRANSIT',
        'The main coastal highway intersecting the town is extremely hazardous for pedestrians crossing to the beach.',
        'WARNING'
    ),
    (
        25,
        'WEATHER',
        'Erosion has severely reduced the beach width in certain areas, limiting space during high tide.',
        'INFO'
    ),
    (
        26,
        'WEATHER',
        'Strong undertows characterize the beaches around Tangalle. Swimming is dangerous; utilize hotel pools instead.',
        'CRITICAL'
    ),
    (
        26,
        'CULTURAL',
        'Flash photography is strictly prohibited during nighttime turtle watching excursions as it disorients the nesting females.',
        'WARNING'
    ),
    (
        27,
        'SCAM',
        'Stilt fishermen frequently demand exorbitant cash payments from tourists wishing to photograph them.',
        'WARNING'
    ),
    (
        27,
        'TRANSIT',
        'The bay is heavily congested with novice surfers. Collisions are frequent; maintain spatial awareness in the water.',
        'WARNING'
    ),
    (
        28,
        'WEATHER',
        'Sun exposure on Pigeon Island is intense and there is zero shade. Reef-safe sunscreen and rash guards are essential.',
        'WARNING'
    ),
    (
        28,
        'SCAM',
        'Snorkel gear rented on the beach is often defective or unsterilized. Inspect masks and breathing tubes carefully.',
        'INFO'
    ),
    (
        29,
        'WEATHER',
        'The climb involves over 5,000 steps. Inclement weather creates dangerously slick conditions on the upper stone staircases.',
        'CRITICAL'
    ),
    (
        29,
        'CULTURAL',
        'The mountain is a deeply sacred pilgrimage site. Silence and respectful behavior are mandated on the upper trails.',
        'CRITICAL'
    ),
    (
        30,
        'WEATHER',
        'Sudden upstream monsoonal rains can cause flash flooding and dangerous rapid swells in the Kelani River.',
        'CRITICAL'
    ),
    (
        30,
        'SCAM',
        'Some rafting operators utilize degraded equipment. Ensure helmets and life vests are modern and structurally sound.',
        'WARNING'
    ),
    (
        31,
        'WEATHER',
        'Dense mist and rapidly changing weather systems make disorientation a high risk. Never hike without a local guide.',
        'CRITICAL'
    ),
    (
        31,
        'TRANSIT',
        'There are no medical facilities or supply shops in the deep mountain villages. Carry extensive first aid and provisions.',
        'WARNING'
    ),
    (
        32,
        'CULTURAL',
        'The initial ascent passes through a working Buddhist monastery. Shoulders and knees must be covered at the base.',
        'WARNING'
    ),
    (
        32,
        'TRANSIT',
        'The final 50 meters of the climb require legitimate rock bouldering and scrambling. Not suitable for young children.',
        'WARNING'
    ),
    (
        33,
        'SCAM',
        'Spice gardens in Matale often trap tourists into purchasing heavily marked-up Ayurvedic treatments with dubious efficacy.',
        'CRITICAL'
    ),
    (
        33,
        'TRANSIT',
        'Traffic along the main Kandy-Dambulla road running through Matale is notoriously congested with heavy freight trucks.',
        'INFO'
    ),
    (
        34,
        'WEATHER',
        'River currents in the Belihuloya region are deceptively strong and feature hidden underwater rock entrapments.',
        'WARNING'
    ),
    (
        34,
        'TRANSIT',
        'Mountain roads feature sheer drops without guardrails. Ensure your driver is experienced with high-altitude navigation.',
        'WARNING'
    ),
    (
        35,
        'CULTURAL',
        'Elephant back riding is highly controversial and often involves animal cruelty. Eco-conscious travelers should avoid this activity.',
        'WARNING'
    ),
    (
        35,
        'TRANSIT',
        'Habarana is a major crossroads. Intercity buses passing through rarely come to a complete stop for boarding passengers.',
        'WARNING'
    ),
    (
        36,
        'WEATHER',
        'Rock pools at the summit of Diyaluma are perilous during the rainy season. Flash floods can sweep swimmers over the edge.',
        'CRITICAL'
    ),
    (
        36,
        'TRANSIT',
        'The hike to the upper falls lacks official signage and traverses private rubber estates. Hire a village guide to navigate.',
        'INFO'
    ),
    (
        37,
        'CULTURAL',
        'The monastery is an active, secluded meditation center. Loud noises, drones, and disruptive behavior are forbidden.',
        'CRITICAL'
    ),
    (
        37,
        'WEATHER',
        'The surrounding jungle is extremely arid and supports wild leopard and bear populations. Do not wander off the stone paths.',
        'WARNING'
    ),
    (
        38,
        'WEATHER',
        'Stagnant water in the ancient irrigation tanks breeds dense mosquito populations. High risk of Dengue fever; use repellent.',
        'CRITICAL'
    ),
    (
        38,
        'CULTURAL',
        'Rural village homestays require conservative behavior and strict adherence to the host family''s customs and schedules.',
        'INFO'
    ),
    (
        39,
        'SCAM',
        'Unlicensed beach massage vendors may offer services that quickly escalate into demands for massive tips.',
        'WARNING'
    ),
    (
        39,
        'TRANSIT',
        'The western coastal rail line runs directly parallel to the beach. Pedestrians crossing the tracks face extreme risk of high-speed trains.',
        'CRITICAL'
    ),
    (
        40,
        'CULTURAL',
        'Nalanda Gedige features tantric carvings not found elsewhere in Sri Lanka. It holds high archaeological significance; do not touch the stone.',
        'INFO'
    ),
    (
        40,
        'TRANSIT',
        'The site is located down a rural side road and is poorly marked. GPS navigation is required to locate the entrance.',
        'INFO'
    ),
    (
        41,
        'SCAM',
        'Hotels often aggressively push their own overpriced jeep safaris to Yala and refuse to let outside operators onto the property.',
        'WARNING'
    ),
    (
        41,
        'WEATHER',
        'The town becomes a severe heat sink during the dry season. Midday outdoor activities should be minimized.',
        'INFO'
    ),
    (
        42,
        'WEATHER',
        'The salt pans generate intense glare. Polarized sunglasses are required to prevent ocular damage during bird watching.',
        'INFO'
    ),
    (
        42,
        'TRANSIT',
        'The park is significantly less crowded than Yala, but the terrain is rougher. Soft-roader SUVs will struggle on the tracks.',
        'WARNING'
    ),
    (
        43,
        'SCAM',
        'Street vendors selling raw gems near the mines are universally running scams. Never purchase stones outside of certified urban jewelers.',
        'CRITICAL'
    ),
    (
        43,
        'WEATHER',
        'Ratnapura translates to City of Gems, but it is also one of the wettest cities. Severe flooding is common in the valley.',
        'WARNING'
    ),
    (
        44,
        'TRANSIT',
        'The surf breaks feature shallow, razor-sharp coral reefs. Booties and extensive surfing experience are highly recommended.',
        'WARNING'
    ),
    (
        44,
        'SCAM',
        'Rental scooters often have hidden mechanical flaws. Document all scratches and engine issues on video before handing over your passport.',
        'WARNING'
    ),
    (
        45,
        'TRANSIT',
        'The walk to the blowhole involves a steep uphill climb surrounded by vendors demanding money for passage.',
        'WARNING'
    ),
    (
        45,
        'WEATHER',
        'The blowhole is only active during the high-swell monsoon season. It is completely dormant and disappointing during the dry season.',
        'INFO'
    ),
    (
        46,
        'SCAM',
        'Certain luxury resorts impose massive hidden service charges on food and beverages. Scrutinize the menu fine print.',
        'WARNING'
    ),
    (
        46,
        'TRANSIT',
        'The international airport in Hambantota is largely non-operational for passenger flights. Do not book transit through Mattala.',
        'CRITICAL'
    ),
    (
        47,
        'WEATHER',
        'The intense eastern sun requires constant hydration. Medical facilities for heat stroke are severely limited in the region.',
        'WARNING'
    ),
    (
        47,
        'CULTURAL',
        'Public infrastructure is rudimentary. Expect frequent power outages and carry backup battery banks.',
        'INFO'
    ),
    (
        48,
        'WEATHER',
        'Mannar is swept by powerful, arid winds carrying fine sand. Camera equipment and optics are highly susceptible to damage.',
        'WARNING'
    ),
    (
        48,
        'TRANSIT',
        'The causeway connecting the island to the mainland is subject to military checkpoints. Passports must be readily accessible.',
        'CRITICAL'
    ),
    (
        49,
        'TRANSIT',
        'Ferry service to Delft Island is operated by the Navy, utilizes rudimentary wooden vessels, and is frequently canceled due to swells.',
        'CRITICAL'
    ),
    (
        49,
        'WEATHER',
        'There is virtually no fresh water on the island. Visitors must transport all hydration required for the duration of their stay.',
        'WARNING'
    ),
    (
        50,
        'CULTURAL',
        'Mihintale is crowded with thousands of devout pilgrims on Poya (Full Moon) days. Intimate, quiet exploration is impossible on these dates.',
        'INFO'
    ),
    (
        50,
        'WEATHER',
        'The granite rock steps absorb intense thermal energy. Attempting the barefoot climb after 10:00 AM will result in severe foot burns.',
        'WARNING'
    );

-- Populate Location-Independent Knowledge Base (Core Natural Language Inference Targets)
INSERT INTO
    knowledge_base (intent_keyword, response_text)
VALUES
    (
        'greeting_base',
        'Ayubowan! Welcome to Sri Lanka. I am your Virtual Travel Assistant. How can I help you plan your journey today?'
    ),
    (
        'greeting_informal',
        'Hello! Ready to explore the Pearl of the Indian Ocean? Ask me about visas, trains, weather, or safaris.'
    ),
    (
        'greeting_farewell',
        'Safe travels! Remember to use PickMe for rides and always drink bottled water. Istuti! (Thank you!)'
    ),
    (
        'visa_requirements',
        'All foreign nationals require an ETA (Electronic Travel Authorization) to enter Sri Lanka. You can apply online at eta.gov.lk prior to your flight.'
    ),
    (
        'visa_extension',
        'Tourist visas are initially valid for 30 days. They can be extended up to 270 days online via the Department of Immigration portal or in person in Colombo.'
    ),
    (
        'visa_cost',
        'The ETA fee is generally $50 USD for most international tourists, though SAARC countries receive a discounted rate of $20 USD. Always check eta.gov.lk for current fees.'
    ),
    (
        'eta_official_link',
        'Beware of third-party scam sites charging massive premiums. The ONLY official government portal for visas is https://eta.gov.lk.'
    ),
    (
        'passport_validity',
        'Your passport must be valid for a minimum of 6 months from your date of arrival in Sri Lanka, and must contain at least one blank page for the entry stamp.'
    ),
    (
        'customs_alcohol_allowance',
        'Foreign visitors are allowed to bring in 1.5 liters of liquor and 2 bottles of wine duty-free into Sri Lanka.'
    ),
    (
        'customs_gift_allowance',
        'You may bring personal belongings, cosmetics, and gifts up to a value of $250 USD without incurring customs duties.'
    ),
    (
        'customs_currency_limit',
        'You must declare foreign currency exceeding $15,000 USD upon entry. If you intend to leave with more than $5,000 USD, it must be declared upon arrival.'
    ),
    (
        'prohibited_items',
        'Narcotics, pornographic material, and anti-religious literature are strictly prohibited. Possessing illegal drugs carries severe penalties, including life imprisonment.'
    ),
    (
        'drone_laws',
        'Flying a drone requires prior registration and approval from the Civil Aviation Authority of Sri Lanka (CAASL) and clearance from the Ministry of Defense.'
    ),
    (
        'emergency_police',
        'For immediate police assistance anywhere in Sri Lanka, dial 119 or 118 from any local phone.'
    ),
    (
        'emergency_ambulance',
        'For emergency medical services and the Suwa Seriya free ambulance service, dial 1990.'
    ),
    (
        'emergency_tourist_police',
        'If you experience harassment, theft, or scams, contact the dedicated Tourist Police hotline at 011-2421052 or 1912.'
    ),
    (
        'emergency_fire',
        'For fire and rescue emergencies, dial 110.'
    ),
    (
        'disaster_management',
        'In the event of severe weather, flooding, or landslides, the Disaster Management Centre hotline is 117.'
    ),
    (
        'vaccination_yellow_fever',
        'There is no yellow fever risk in Sri Lanka, but a vaccination certificate is required if you are arriving from a country where the disease is endemic.'
    ),
    (
        'vaccination_general',
        'It is recommended to be up to date on Hepatitis A, Typhoid, Tetanus, and standard routine vaccines. Check with your travel doctor prior to departure.'
    ),
    (
        'disease_dengue',
        'Dengue fever is present year-round. It is transmitted by day-biting mosquitoes. Use DEET repellent and wear long sleeves during sunrise and sunset.'
    ),
    (
        'disease_malaria',
        'Sri Lanka was officially certified malaria-free by the WHO in 2016. Malaria prophylactics are generally not required.'
    ),
    (
        'water_safety',
        'Do not drink tap water in Sri Lanka. Always consume sealed, bottled water, and avoid ice in drinks at street-side stalls.'
    ),
    (
        'food_safety',
        'Street food is delicious but approach with caution. Ensure hot food is cooked to order. "Kottu Roti" and "Hoppers" are safe staples at busy stalls.'
    ),
    (
        'currency_local',
        'The official currency is the Sri Lankan Rupee (LKR). $1 USD fluctuates around 300-330 LKR. It is a closed currency, meaning you cannot obtain it outside the country.'
    ),
    (
        'currency_exchange',
        'Exchange currency at the airport or official banks. Avoid street money changers to prevent receiving counterfeit notes or poor rates.'
    ),
    (
        'atm_availability',
        'ATMs are widely available in cities and towns. Commercial Bank, BOC, and HNB accept most international Visa and Mastercard debit/credit cards.'
    ),
    (
        'card_payments',
        'Mid-to-high-end hotels and restaurants accept credit cards, but cash is king. You will need LKR for tuk-tuks, local buses, and rural homestays.'
    ),
    (
        'transport_train_booking',
        'Reserved train tickets can be booked online officially via seatreservation.railway.gov.lk up to 30 days in advance. They sell out rapidly.'
    ),
    (
        'transport_train_kandy_ella',
        'The Kandy to Ella train is considered one of the most scenic in the world. If reserved seats are sold out, you can buy unreserved 2nd or 3rd class tickets on the day of travel.'
    ),
    (
        'transport_buses_public',
        'Red CTB buses are government-run, while private buses are blue/white. They are cheap but highly crowded and known for erratic, aggressive driving.'
    ),
    (
        'transport_buses_ac',
        'For longer routes (e.g., Colombo to Galle or Matara), look for the smaller, air-conditioned mini-buses. They are slightly more expensive but significantly more comfortable.'
    ),
    (
        'transport_tuk_tuk_meter',
        'In Colombo, always insist the tuk-tuk driver turns on the meter. Outside Colombo, meters are rare, so you must negotiate the fare BEFORE getting in.'
    ),
    (
        'transport_ride_hailing',
        'Download the "PickMe" or "Uber" apps. They work excellently in Colombo, Kandy, and Galle for securing fair-priced tuk-tuks and cars.'
    ),
    (
        'transport_airport_taxi',
        'Official airport taxis are available 24/7 at the arrival terminal. You can prepay at the counter to avoid negotiation hassles.'
    ),
    (
        'driving_laws',
        'Traffic drives on the left. To rent a car or scooter, you need an International Driving Permit (IDP) AND a validation stamp from the Automobile Association of Ceylon (AAC) in Colombo.'
    ),
    (
        'scam_spice_gardens',
        'Be wary of "free" spice garden tours near Kandy or Matale. They often conclude with aggressive pressure to buy vastly overpriced herbal products.'
    ),
    (
        'scam_gem_stones',
        'Never buy gems from touts on the street or tuk-tuk drivers. Only purchase from licensed jewelers who provide an official gemological certificate.'
    ),
    (
        'scam_stilt_fishermen',
        'In the south (Koggala/Weligama), "traditional" stilt fishermen often demand extortionate fees from tourists for taking their photograph. Agree on a price first.'
    ),
    (
        'scam_fake_guides',
        'At major historical sites, unauthorized locals may offer to guide you. Ensure you only hire guides wearing an official Sri Lanka Tourist Board ID badge.'
    ),
    (
        'scam_temple_donations',
        'While donations at temples are appreciated, you are never required to hand over massive sums of cash to individuals claiming it is mandatory.'
    ),
    (
        'scam_train_tickets',
        'Do not buy train tickets from individuals hovering around stations. Purchase them only from the official ticketing counter.'
    ),
    (
        'culture_dress_code_temples',
        'When entering any Buddhist or Hindu temple, your shoulders and knees MUST be covered. You must also remove your shoes and hats.'
    ),
    (
        'culture_buddha_tattoos',
        'Displaying tattoos of Lord Buddha is considered highly offensive and illegal. Foreigners have been deported for exposing Buddha tattoos. Keep them covered.'
    ),
    (
        'culture_photography_buddha',
        'Never pose for a photograph with your back turned to a statue of Buddha. This is a severe sign of disrespect and can lead to arrest.'
    ),
    (
        'culture_public_affection',
        'Sri Lanka is a conservative society. Public displays of affection (kissing, heavy embracing) are frowned upon and can draw negative attention.'
    ),
    (
        'culture_greeting',
        'The traditional greeting is placing your palms together at chest level and saying "Ayubowan" (May you live a long life).'
    ),
    (
        'culture_right_hand',
        'Always use your right hand for eating, shaking hands, and handing over money. The left hand is traditionally considered unclean.'
    ),
    (
        'weather_monsoon_south_west',
        'The Yala monsoon brings heavy rain to the south and west coasts, and the hill country, from May to September. Expect rough seas.'
    ),
    (
        'weather_monsoon_north_east',
        'The Maha monsoon hits the north and east coasts from December to February. This is the off-season for surfing in Arugam Bay.'
    ),
    (
        'weather_best_time_south',
        'The best time to visit the southern beaches (Galle, Mirissa) and the west coast is between December and March, characterized by dry, sunny days.'
    ),
    (
        'weather_best_time_east',
        'The best time to visit the eastern beaches (Trincomalee, Arugam Bay) is from May to September when the waters are calm and clear.'
    ),
    (
        'weather_hill_country',
        'Nuwara Eliya and Ella are much cooler than the coast. Nighttime temperatures can drop to 10°C (50°F). Pack warm layers.'
    ),
    (
        'sim_card_airport',
        'You can buy a tourist SIM card (Dialog or Mobitel) directly in the airport arrival hall 24/7. You will need your passport for registration.'
    ),
    (
        'sim_card_data',
        'Data is exceptionally cheap and 4G coverage is excellent across 90% of the island. Dialog generally has the most robust national coverage.'
    ),
    (
        'internet_wifi',
        'Wi-Fi is available in almost all hotels, guesthouses, and tourist cafes, though speeds in remote areas like Ella may be slow or intermittent.'
    ),
    (
        'wildlife_elephant_safari',
        'For the best chance to see massive herds of elephants, visit Minneriya (July-October) or Udawalawe National Park (Year-round).'
    ),
    (
        'wildlife_leopard_safari',
        'Yala National Park and Wilpattu National Park offer the best odds of spotting the elusive Sri Lankan Leopard. Early morning safaris are best.'
    ),
    (
        'wildlife_whale_watching',
        'Mirissa is the premier hub for Blue Whale watching from December to March. Trincomalee is best from May to October.'
    ),
    (
        'wildlife_turtle_hatcheries',
        'Visit the Kosgoda or Rekawa turtle conservation projects to see nesting grounds. Avoid unverified hatcheries that keep turtles in concrete tanks for profit.'
    ),
    (
        'wildlife_stray_dogs',
        'Sri Lanka has many stray dogs. Most are harmless, but avoid petting them to mitigate the risk of rabies. If bitten, seek medical help immediately.'
    ),
    (
        'accommodation_types',
        'Options range from $10/night backpacker hostels and local homestays to $500/night luxury colonial boutique hotels and eco-lodges.'
    ),
    (
        'accommodation_booking',
        'Booking.com and Agoda are the most heavily utilized platforms for securing accommodations in Sri Lanka. Airbnb is also active.'
    ),
    (
        'food_vegan_vegetarian',
        'Sri Lanka is a paradise for vegans and vegetarians. The traditional "Rice and Curry" consists of multiple plant-based dhal and vegetable dishes.'
    ),
    (
        'food_kottu_roti',
        'Kottu Roti is the ultimate Sri Lankan street food: chopped flatbread stir-fried on a griddle with vegetables, egg, meat, and heavy spices.'
    ),
    (
        'food_hoppers',
        'Hoppers (Appa) are bowl-shaped pancakes made from fermented rice flour and coconut milk. Try an egg hopper with spicy sambol for breakfast.'
    ),
    (
        'food_spiciness',
        'Sri Lankan food is traditionally very spicy, utilizing heavy amounts of chili. You can request "less spicy" or "no spice," but it may still carry a kick.'
    ),
    (
        'alcohol_laws',
        'Alcohol is widely available but cannot be purchased on "Poya" (Full Moon) days, which are sacred Buddhist public holidays.'
    ),
    (
        'shopping_tea',
        'Ceylon tea is the ultimate souvenir. Buy it directly from factory estates in Nuwara Eliya or specialized tea boutiques in Colombo.'
    ),
    (
        'shopping_bargaining',
        'Bargaining is expected in local markets, Pettah, and when buying souvenirs from street vendors. It is not done in supermarkets, pharmacies, or malls.'
    ),
    (
        'lgbqt_travel',
        'Homosexuality is technically illegal under colonial-era laws, though rarely enforced. However, LGBTQ+ travelers should exercise discretion and avoid public affection.'
    ),
    (
        'female_solo_travel',
        'Sri Lanka is generally safe for solo women. However, staring and unwanted conversation can occur. Dress modestly and avoid isolated areas at night.'
    ),
    (
        'family_travel_kids',
        'Sri Lanka is incredibly child-friendly. Locals adore children. However, bring your own baby food, diapers, and a child car seat, as these are hard to source.'
    ),
    (
        'power_plugs',
        'Sri Lanka uses 230V. Plugs are typically Type D (round 3-pin) or Type G (square 3-pin UK style). Bring a universal travel adapter.'
    ),
    (
        'tipping_culture',
        'A 10% service charge is often added to restaurant bills. If not, leaving a 10% tip is standard. Tipping drivers ($5-10/day) and bag handlers is appreciated.'
    ),
    (
        'laundry_services',
        'Laundromats are rare outside major cities. Most guesthouses and hotels offer affordable overnight laundry services.'
    ),
    (
        'packing_essentials',
        'Pack light, breathable cotton/linen clothing, a raincoat or umbrella, high-SPF sunscreen, DEET mosquito repellent, and a universal adapter.'
    ),
    (
        'surf_season_west',
        'The southwest coast (Hikkaduwa, Midigama, Weligama) sees the best surfing conditions from November to April.'
    ),
    (
        'surf_season_east',
        'Arugam Bay on the east coast is globally famous for its point break, operating at its peak from May to September.'
    ),
    (
        'hiking_adams_peak',
        'The pilgrimage season for climbing Adam''s Peak runs from the Unduvap Poya (December) to the Vesak Poya (May). The path is illuminated at night.'
    ),
    (
        'hiking_knuckles',
        'The Knuckles Mountain range requires a licensed guide to enter. It offers rugged, off-the-beaten-path trekking through cloud forests.'
    ),
    (
        'scuba_diving_locations',
        'Top dive sites include the HMS Hermes wreck in Trincomalee, the coral reefs of Pigeon Island, and the Gorgonian Gardens off Colombo.'
    ),
    (
        'yoga_and_ayurveda',
        'Sri Lanka is a hub for holistic wellness. Specialized Ayurveda retreats and yoga camps are heavily concentrated in the southern coastal towns.'
    ),
    (
        'language_sinhala_basics',
        'Sinhala is the majority language. "Ayubowan" = Hello, "Istuti" = Thank you, "Karunakara" = Please, "Ow" = Yes, "Naa" = No.'
    ),
    (
        'language_tamil_basics',
        'Tamil is widely spoken in the north and east. "Vanakkam" = Hello, "Nandri" = Thank you.'
    ),
    (
        'post_office_mail',
        'The postal system is slow but reliable. Sending a postcard from the historic Nuwara Eliya post office is a popular tourist activity.'
    ),
    (
        'health_hospitals',
        'Colombo has excellent private hospitals (Nawaloka, Asiri, Lanka Hospitals). Rural areas rely on basic government clinics. Always have comprehensive travel insurance.'
    ),
    (
        'photography_drones',
        'Never fly a drone near military bases, government buildings, or religious monuments. Drones have been shot down and operators detained for violations.'
    ),
    (
        'photography_locals',
        'Sri Lankans are generally happy to be photographed, but it is basic courtesy to ask first, especially regarding tea pluckers or fishermen.'
    ),
    (
        'local_events_perahera',
        'The Esala Perahera in Kandy (July/August) is a spectacular 10-day Buddhist festival featuring fire-dancers and adorned elephants. Book hotels months in advance.'
    ),
    (
        'local_events_poya',
        'Every full moon is a Poya day, a public holiday. Banks, government offices, and many shops close, and alcohol/meat sales are prohibited.'
    ),
    (
        'local_events_new_year',
        'The Sinhala and Tamil New Year falls in mid-April. Travel is chaotic as locals return to their villages, and many businesses close for a week.'
    ),
    (
        'budget_backpacker',
        'Backpackers can comfortably travel Sri Lanka on $30-$40 USD per day, utilizing hostels, public buses, and local rice and curry shops.'
    ),
    (
        'budget_mid_range',
        'A mid-range budget of $70-$120 USD per day covers private air-conditioned rooms, occasional ride-hailing, national park entry fees, and tourist restaurants.'
    ),
    (
        'budget_luxury',
        'Luxury travel starts at $200+ USD per day, allowing for colonial boutique hotels, private chauffeur-driven vehicles, and bespoke culinary experiences.'
    ),
    (
        'app_recommendations',
        'Download PickMe for transport, WhatsApp for communicating with drivers/hotels, and Maps.me for offline navigation in rural areas.'
    ),
    (
        'smoking_laws',
        'Smoking in enclosed public places and public transport is illegal. Vaping regulations are strict, and e-cigarettes are technically banned from import.'
    ),
    (
        'clothing_shoes',
        'Slip-on sandals are highly recommended, as you will be taking them off constantly to enter temples, guesthouses, and some shops.'
    ),
    (
        'clothing_beachwear',
        'Bikinis and boardshorts are perfectly acceptable on the beach, but walking through towns or villages in swimwear is considered highly disrespectful.'
    ),
    (
        'taxis_airport_transfer',
        'The expressway connects the airport to Colombo in 45 minutes. A standard taxi or PickMe will cost approximately $15-$20 USD.'
    ),
    (
        'travel_distance_times',
        'Do not rely on Google Maps ETAs outside of expressways. Two-lane roads are shared with buses, tuk-tuks, dogs, and pedestrians; 100km can take 3 hours.'
    ),
    (
        'train_first_class',
        '1st class train carriages are air-conditioned with sealed windows. For photography, 2nd or 3rd class is better as the windows and doors can be opened.'
    ),
    (
        'train_observation_car',
        'Some trains feature an observation car at the rear with large windows, offering spectacular panoramic views of the hill country.'
    ),
    (
        'bicycles_rentals',
        'Renting bicycles is the most efficient way to explore the sprawling flat ancient ruins of Anuradhapura and Polonnaruwa.'
    ),
    (
        'motorcycle_rentals',
        'Scooters cost around $5-$10 USD per day. Wear a helmet at all times, as police frequently target foreign riders for traffic fines.'
    ),
    (
        'history_ceylon',
        'Sri Lanka was known as Ceylon under British colonial rule until 1972. This is why the country''s famous tea is still branded as "Ceylon Tea."'
    ),
    (
        'history_civil_war',
        'The 26-year civil war ended in 2009. The northern and eastern provinces are entirely safe for tourism, but military checkpoints still exist.'
    ),
    (
        'sri_lankan_airlines',
        'SriLankan Airlines is the national carrier, operating out of Bandaranaike International Airport (CMB) with direct flights to Europe, Asia, and the Middle East.'
    ),
    (
        'gem_shopping_ratnapura',
        'Ratnapura is the gem capital of the island. You can organize tours to see traditional, manual shaft-mining techniques for sapphires.'
    ),
    (
        'ayurveda_treatments',
        'Ayurvedic treatments involve herbal oil massages, steam baths, and holistic diagnostics. Ensure you visit a certified clinic rather than a basic beach spa.'
    ),
    (
        'visa_on_arrival',
        'While Visa on Arrival was traditionally available, the government strongly mandates applying for the ETA online beforehand to avoid massive airport queues and system downtimes.'
    ),
    (
        'tourist_police_locations',
        'Dedicated Tourist Police stations are located in major hubs including Colombo, Kandy, Galle, Sigiriya, and Negombo to assist foreigners.'
    ),
    (
        'wildlife_snakes',
        'Sri Lanka is home to venomous snakes like cobras and vipers, mostly in rural paddy fields and jungles. Stick to paths and carry a flashlight at night.'
    ),
    (
        'customs_antiques',
        'Exporting antiques (items over 50 years old) without authorization from the Director General of Antiquities is strictly prohibited and carries heavy fines.'
    ),
    (
        'beach_dogs',
        'You will see hundreds of beach dogs. Many are cared for by local NGOs (like Animal SOS). Feeding them is fine, but avoid provoking territorial packs at night.'
    );

-- Populate Unsupervised Edge Cases (Seeding the Active Machine Learning HITL Dashboard)
INSERT INTO
    unrecognized_queries (raw_query, resolved)
VALUES
    (
        'PickMe app says 800 rupees but tuk tuk driver is screaming at me for 3000 in front of the train station help',
        FALSE
    ),
    (
        'I booked a 1st class ticket on the 12:30 to Ella but the board says cancelled is there a bus from Kandy?',
        FALSE
    ),
    (
        'My atm card got swallowed by the HNB machine in Mirissa and the bank is closed for poya day what do I do',
        FALSE
    ),
    (
        'I have a small Buddha tattoo on my ankle, if I wear long socks at the airport will immigration stop me?',
        FALSE
    ),
    (
        'Booked a safari in Yala and the driver didn''t show up at 5am, hotel says they don''t know him',
        FALSE
    ),
    (
        'Can I wear knee-length shorts to the Dambulla cave temple or do they have to be down to the ankles',
        FALSE
    ),
    (
        'Is it safe to walk from Unawatuna to Jungle beach at night as a solo female traveler?',
        FALSE
    ),
    (
        'My ETA visa is expiring in 2 days and the website to extend it keeps crashing giving a 500 error',
        FALSE
    ),
    (
        'I got bitten by a stray dog on the beach in Dikwella, where is the nearest clinic with rabies shots?!',
        FALSE
    ),
    (
        'The spice garden guy in Matale is pressuring me to buy 200 dollars of hair removal cream how do I leave',
        FALSE
    ),
    (
        'Train site says fully booked for April 14th, can I just show up and stand in the aisle all the way to Nuwara Eliya?',
        FALSE
    ),
    (
        'We are stuck in traffic in Colombo and our flight is in 2 hours, is there a faster way to the airport?',
        FALSE
    ),
    (
        'Guest house owner says I have to pay in cash but I only have euros, can I pay in euros?',
        FALSE
    ),
    (
        'Are there leeches in Horton Plains? I only brought running shoes and shorts.',
        FALSE
    ),
    (
        'Tuk tuk driver took us to the wrong gem shop and now they locked the door until we buy something',
        FALSE
    ),
    (
        'It''s pouring rain in Galle, will the whale watching boats in Mirissa still go out tomorrow morning?',
        FALSE
    ),
    (
        'Can I bring my drone? I didn''t register it online because the CAASL website was down.',
        FALSE
    ),
    (
        'Is the Arugam Bay surf season over? Arriving in November, wondering if I should go south instead.',
        FALSE
    ),
    (
        'Lost my passport on the bus from Polonnaruwa to Trincomalee, where is my embassy?',
        FALSE
    ),
    (
        'Are the stilt fishermen real? The guy is demanding 5000 rupees because I took a photo with my phone.',
        FALSE
    ),
    (
        'I booked a turtle hatchery tour but it looks like a concrete tank scam, how do I report them?',
        FALSE
    ),
    (
        'Dialog sim card stopped working in the middle of the Knuckles mountain range, no signal.',
        FALSE
    ),
    (
        'My hotel in Sigiriya has no power and the AC is off, is there a national power cut today?',
        FALSE
    ),
    (
        'Got bad food poisoning from a kottu shop in Pettah, need a doctor who speaks English.',
        FALSE
    ),
    (
        'Tuk tuk driver won''t give me my luggage from the back until I pay double what we agreed on.',
        FALSE
    ),
    (
        'Is Adam''s Peak open in August? I want to climb it but I heard there are no lights.',
        FALSE
    ),
    (
        'Brought 3 bottles of wine in my suitcase, will customs confiscate the third one at the airport?',
        FALSE
    ),
    (
        'I am trans, is it safe to share a double bed with my partner in rural homestays in Sri Lanka?',
        FALSE
    ),
    (
        'I want to take the bus from Colombo to Jaffna, how long does it actually take, not what google maps says?',
        FALSE
    ),
    (
        'Hotel charged my card in USD instead of LKR and the conversion rate is a total rip off.',
        FALSE
    ),
    (
        'Are there crocodiles in the Bentota river? I want to do the kayak tour but I am scared.',
        FALSE
    ),
    (
        'Where can I buy tampons in Ella? The local pharmacy only has pads.',
        FALSE
    ),
    (
        'Is the water safe to brush my teeth with or do I need to use bottled water for that too?',
        FALSE
    ),
    (
        'Our driver is driving like a maniac passing buses on blind corners, how do I tell him to slow down politely?',
        FALSE
    ),
    (
        'I dropped my phone in the ocean at Hikkaduwa, where is the nearest apple repair shop?',
        FALSE
    ),
    (
        'Is there an Uber equivalent that works in Trincomalee? PickMe says no cars available.',
        FALSE
    ),
    (
        'They are saying my $100 bill is too crumpled to exchange at the bank, where else can I change it?',
        FALSE
    ),
    (
        'I am allergic to peanuts, how do I say "no peanuts" in Sinhala so the restaurant understands?',
        FALSE
    ),
    (
        'Can I take my surfboard on the train from Colombo to Weligama or is it too big?',
        FALSE
    ),
    (
        'Are there any ATMs inside Yala National park? I didn''t bring enough cash to tip the driver.',
        FALSE
    ),
    (
        'The guest house has no mosquito nets and there are bugs everywhere, is dengue common here?',
        FALSE
    ),
    (
        'Can I leave my bags at the Colombo Fort railway station cloakroom while I walk around?',
        FALSE
    ),
    (
        'I brought an e-cigarette, customs seized it, can I get it back when I leave the country?',
        FALSE
    ),
    (
        'The monkeys at Sigiriya stole my backpack with my wallet inside, who do I call?',
        FALSE
    ),
    (
        'We arrived on a Poya day and everything is closed, where can we get food in Anuradhapura?',
        FALSE
    ),
    (
        'Is it safe to swim in Tangalle? The waves look huge and there are no lifeguards.',
        FALSE
    ),
    (
        'My partner broke their ankle surfing in Midigama, do we need to go to Colombo for an x-ray?',
        FALSE
    ),
    (
        'How much should I tip the driver who has been with us for 7 days? He is asking for $100.',
        FALSE
    ),
    (
        'Can I buy contact lenses in Arugam Bay or should I bring them from Colombo?',
        FALSE
    ),
    (
        'The ferry to Delft island got cancelled because of wind, are there private boats we can hire?',
        FALSE
    ),
    (
        'Is the highway from Kandy to Dambulla finished yet or is it still a giant traffic jam?',
        FALSE
    ),
    (
        'I forgot my international driving permit, can I still rent a scooter in Unawatuna?',
        FALSE
    ),
    (
        'The elephant orphanage looks cruel, they are chained up, where can I see them wild instead?',
        FALSE
    ),
    (
        'Tuk tuk driver says the temple of the tooth is closed for a Buddhist holiday and wants to take me to a spice garden.',
        FALSE
    ),
    (
        'I stepped on a sea urchin in Pasikudah, how do I treat it locally?',
        FALSE
    ),
    (
        'Is there a train from Galle back to the airport or do I have to take a taxi?',
        FALSE
    ),
    (
        'My visa got rejected online with no explanation, who do I contact?',
        FALSE
    ),
    (
        'We want to buy Ceylon tea to take home, but the supermarket is 10x cheaper than the factory, is it the same tea?',
        FALSE
    ),
    (
        'Can I wear a bikini on the beach in Nilaveli or is the east coast too conservative?',
        FALSE
    ),
    (
        'Is it normal for the hotel to keep my passport at the reception overnight?',
        FALSE
    ),
    (
        'I bought a sapphire in Ratnapura and I think it''s glass, where can I get it tested in Colombo?',
        FALSE
    ),
    (
        'How do I get from the airport to Negombo at 3 AM?',
        FALSE
    ),
    (
        'Our AC bus broke down on the side of the road, the driver took off, what do we do?',
        FALSE
    ),
    (
        'Is there a direct bus from Ella to Arugam Bay or do I have to go through Monaragala?',
        FALSE
    ),
    (
        'The ATM gave me a 5000 rupee note and no tuk tuk driver will accept it because they don''t have change.',
        FALSE
    ),
    (
        'I am heavily pregnant, is the jeep safari in Minneriya too bumpy?',
        FALSE
    ),
    (
        'Can I bring my dog to Sri Lanka from the UK for a 3 month holiday?',
        FALSE
    ),
    (
        'The hotel in Nuwara Eliya has no heating and it''s freezing, is this normal?',
        FALSE
    ),
    (
        'I want to hike Pidurangala for sunrise, what time do I need to leave my hotel in Sigiriya?',
        FALSE
    ),
    (
        'Are there lockers at the Dambulla cave temple to leave our luggage while we climb?',
        FALSE
    ),
    (
        'Is the train to Jaffna running today? I heard the tracks were flooded.',
        FALSE
    ),
    (
        'I accidentally drank tap water with my pills, what are the odds I get sick?',
        FALSE
    ),
    (
        'How do you negotiate a tuk tuk price without being rude?',
        FALSE
    ),
    (
        'Is it illegal to fly a drone over the nine arch bridge? The police yelled at me.',
        FALSE
    ),
    (
        'We are vegetarian but every "veg" curry we order tastes like it has dried fish in it.',
        FALSE
    ),
    (
        'The monkeys at the temple are blocking the stairs and hissing, how do we get past?',
        FALSE
    ),
    (
        'I lost my arrival card, will they stop me from leaving at the airport?',
        FALSE
    ),
    (
        'Can I pay for my hotel with a credit card if they quote the price in USD?',
        FALSE
    ),
    (
        'Where can I buy a reliable universal adapter in Kandy?',
        FALSE
    ),
    (
        'The taxi driver is falling asleep at the wheel on the highway, what do I do?',
        FALSE
    ),
    (
        'Are the Ayurvedic massages legit or just a tourist trap?',
        FALSE
    ),
    (
        'I have a severe gluten allergy, is gluten common in Sri Lankan cooking?',
        FALSE
    ),
    (
        'Can I drink the king coconuts sold on the side of the road safely?',
        FALSE
    ),
    (
        'Is it safe to walk around Colombo Fort area at 10 PM?',
        FALSE
    ),
    (
        'The train is so crowded we can''t even get on, what is the alternative to Nuwara Eliya?',
        FALSE
    ),
    (
        'I accidentally walked into a temple with my shoes on and locals are furious, how do I apologize?',
        FALSE
    ),
    (
        'Can I get a refund on my train ticket if the train is 4 hours delayed?',
        FALSE
    ),
    (
        'Is there anywhere to do laundry in Ella that doesn''t charge per piece?',
        FALSE
    ),
    (
        'I bought a wooden mask, does it need to be treated for bugs before taking it to Australia?',
        FALSE
    ),
    (
        'Are the current protests in Colombo dangerous for tourists?',
        FALSE
    ),
    (
        'I need asthma medication, do pharmacies here accept foreign prescriptions?',
        FALSE
    ),
    (
        'The hotel wifi is blocking my banking app, is there a VPN that works well here?',
        FALSE
    ),
    (
        'Can I hike the Knuckles range without a guide? I have a GPS.',
        FALSE
    ),
    (
        'Tuk tuk driver is demanding I pay for his gas before he takes me to the hotel.',
        FALSE
    ),
    (
        'Is the whale watching ethical in Mirissa or do they chase the whales?',
        FALSE
    ),
    (
        'I got sunburned very badly, where can I buy pure aloe vera?',
        FALSE
    ),
    (
        'The electricity went out mid-shower and hasn''t come back on, who do I call?',
        FALSE
    ),
    (
        'Can I take a baby stroller on a safari jeep?',
        FALSE
    ),
    (
        'I want to mail a package home from Galle, is the post office reliable?',
        FALSE
    ),
    (
        'Is the A9 road to Jaffna safe to drive at night?',
        FALSE
    );