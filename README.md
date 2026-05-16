# TaproBot — Virtual Travel Assistant 🌴🤖

**TaproBot** is an enterprise-grade, machine learning-powered Virtual Travel Assistant engineered specifically to streamline Sri Lankan tourism logistics, provide predictive localized problem mitigation, and route static administrative FAQs.

Built using a strict **3-Tier Full-Stack Architecture**, TaproBot processes conversational natural language queries to return dynamic travel packages tightly coupled with proactive safety and cultural advisories.

---

## 🏗️ System Architecture Overview

TaproBot isolates application logic across three dedicated layers to guarantee enterprise scalability, transactional safety, and optimal performance:

1. **Presentation Layer (Frontend UI):** A highly responsive, accessible single-page application built with **React** and **Vite**. It features dynamic state execution, customizable visual themes mapping bot emotion states, and an administrative control interface.
2. **Application Logic Layer (Spring Boot Backend):** Built atop **Java 17** and **Spring Boot**, this layer orchestrates RESTful communication, handles Lazy Fetch optimizations, enforces transaction lifecycles (`@Transactional`), and hosts the embedded **Apache OpenNLP** Natural Language Inference Engine.
3. **Data Persistence Layer (MySQL Relational Storage):** A fully normalized relational database (`taprobot_db`) executing derived entity graph searches. It enforces referential integrity across parent `destinations` keys mapping transactional `travel_packages` and risk framework `travel_advisories`.

---

## ✨ Key Capabilities

- **🧠 Embedded OpenNLP Maximum Entropy Engine:** Compiles custom statistical matrices over text tokens in memory (`detectIntent()`) to categorize complex conversational queries above a strict `0.65` confidence boundary.
- **🛡️ Predictive Logistical Problem Mitigation:** Utilizes compound Data Transfer Objects (DTOs) to deliver seamless travel itineraries alongside automated, contextual risk warnings (e.g., heat exhaustion alerts, unmetered tuk-tuk exploitation notices, sacred site dress code laws).
- **🔄 Active Machine Learning Feedback Loop:** Implements an unclassified utterance tracking system. Out-of-scope strings falling below operational confidence limits are securely persisted to MySQL, automatically updating the React Administrative Dashboard for **Human-In-The-Loop (HITL)** reinforcement mapping.
- **⚡ Hot-Reloading Classifier Matrices:** Incorporates self-healing disk extraction protocols. Administrators can instantly map isolated noise strings to valid database keys and recompile categorizer weights into runtime memory without forcing JVM execution restarts.

---

## 🗂️ Monorepo Repository Structure

This repository is structured as a full-stack **monorepo**, containing the complete source code, configuration assets, and data persistence initialization files for **TaproBot**.

By maintaining all three operational tiers within a single version-controlled repository, the project guarantees absolute synchronization between frontend payload interfaces, backend parsing models, and underlying database schemata.

```text
taprobot-ai/
├── frontend/                 # Tier 1: Presentation Layer
│   ├── src/
│   │   ├── components/       # UI Chat Bubbles, Bot Avatar states, Admin HITL modal
│   │   ├── App.jsx           # Core messaging loop and dynamic state management
│   │   └── main.jsx
│   ├── package.json          # React + Vite dependencies and build scripts
│   └── tailwind.config.js    # Custom emotion styling matrices
│
├── backend/                  # Tier 2: Application Logic & AI Layer
│   ├── src/main/java/.../
│   │   ├── controller/       # API endpoints (/api/chat, /api/admin/*)
│   │   ├── service/          # Transactional processing and OpenNLP Categorizer engine
│   │   ├── entity/           # Fully mapped JPA entities with lazy fetch optimizations
│   │   ├── repository/       # Indexed native JPA querying boundaries
│   │   └── dto/              # Unified compound transfer payloads
│   │   └── exception/        # Global error handling and custom API exceptions
│   ├── src/main/resources/
│   │   ├── application.properties # Database routing and ORM boundaries
│   │   └── intents.train     # Baseline token corpus for OpenNLP compilation
│   └── pom.xml               # Maven framework dependencies
│
└── database/                 # Tier 3: Data Persistence Layer
    └── init.sql              # Normalized schema generation and seed script

```

---

## 🚀 Local Development Setup

### 1. Prerequisites

- **Node.js** (v18.0+ recommended)
- **Java Development Kit (JDK)** 17
- **MySQL Server** (v8.0+)
- **Maven**

### 2. Frontend Installation (React + Vite)

Navigate to the root frontend directory, install dependencies, and spin up the local development server utilizing fast Hot Module Replacement (HMR):

```bash
# Install core frontend packages
npm install

# Create a .env file in the root and copy the .env.example variables to it and update with your correct values.
VITE_ADMIN_PASSCODE=1234
VITE_BACKEND_BASE_URL=http://localhost:8080/api

# Execute local Vite development server
npm run dev
```

### 3. Database Initialization (MySQL)

TaproBot relies on a pre-configured relational schema and an initial base matrix of travel logistics to operationalize the Natural Language inference engine.

1. Connect to your local MySQL instance using your preferred client (e.g., MySQL Workbench, DBeaver, or CLI).
2. Execute the complete **`init.sql`** script located in the database directory. This execution autonomously:
   - Purges legacy schemas and provisions the clean `taprobot_db` database.
   - Compiles the 5 primary normalized tables (`destinations`, `travel_packages`, `travel_advisories`, `knowledge_base`, and `unrecognized_queries`).
   - Seeds all core baseline training strings, activity matrices, and predictive logistical mitigation notices.

### 4. Backend Setup (Spring Boot)

1. Navigate to the `.env.example` sample environment variables asset located in `src/main/resources/`.
2. Create a new `.env` file in the `src/main/resources/` and add the `.env.example` environment variables and update it with your correct values.

```.env.example
# Database
DATASOURCE_URL=jdbc:mysql://localhost:3306/taprobot_db
DATASOURCE_USERNAME=root
DATASOURCE_PASSWORD=123456
```

3. Create a running configuration in IntelliJ IDEA and configure the .env file, JDK, and other configurations.
4. Now you can run the related configuration. Its start the backend server immediately.
