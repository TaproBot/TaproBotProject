# AIWanderBot - Environment Setup Guide

Welcome to the AIWanderBot project! Follow these steps to get your local environment up and running.

---

## Prerequisites

Before you begin, ensure you have the following installed on your machine:

- **Git** (to clone the repo)
- **Node.js & npm** (for the React frontend)
- **Java Development Kit (JDK) 21** (for the Spring Boot backend)
- **MySQL Community Server** (the database engine)
- **MySQL Workbench** (GUI for managing the database)
- **IDE** (VS Code, IntelliJ, Eclipse, etc.)

---

## Step 1: Clone the Repository

Clone the project to your local machine and navigate into the folder:

```bash
git clone <repository-url>
cd AIWanderBot
```

---

## Step 2: Database Setup

The backend requires a MySQL database to store knowledge base data, travel packages, and session data.

1. Open **MySQL Workbench**.
2. Connect to your local MySQL server.
3. Open the file `database/init.sql` from this repository inside MySQL Workbench.
4. Execute the script (click the lightning bolt icon ⚡️). 
   - *This will automatically create the `aiwanderbot_db` database and all required tables.*

**Important Data Configuration:**
The `backend/src/main/resources/application.properties` file is configured with the following defaults:
- **Port:** `3306`
- **Username:** `root`
- **Password:** `<blank>` (no password)

> **Note:** If your local MySQL `root` user has a password, you must add it to the `spring.datasource.password` property in your `application.properties` file locally. **Do not commit your personal password to the repository.**

---

## Step 3: Backend Setup (Spring Boot)

The backend is a Java Spring Boot application that provides RESTful APIs for the frontend.

1. Open the `backend/` folder in your preferred Java IDE (like IntelliJ or VS Code).
2. Allow Maven to resolve and download the dependencies.
3. Run the main application file: `AiWanderBotApplication.java`.
   - *Alternatively, from the terminal, navigate to the `backend` folder and run `./mvnw spring-boot:run` (Mac/Linux) or `mvnw.cmd spring-boot:run` (Windows).*
4. The backend should now be running on `http://localhost:8080`.

---

## Step 4: Frontend Setup (React)

The frontend is a React application built using Vite.

1. Open a terminal and navigate to the `frontend/` directory:
   ```bash
   cd frontend
   ```
2. Install the necessary Node.js packages:
   ```bash
   npm install
   ```
3. Start the Vite development server:
   ```bash
   npm run dev
   ```
   *(Or `npm start` depending on the script).*
4. The frontend should now be running and accessible via your browser (usually at `http://localhost:5173` or `http://localhost:3000`).

---

## Troubleshooting

- **"Failed to Connect to MySQL at 127.0.0.1:3306"**: Make sure your MySQL Community Server is actually running.
  - **On Mac**: Check System Settings > MySQL, or run `brew services start mysql`.
  - **On Windows**: Open the "Services" app from the Start menu, look for "MySQL80" (or similar), right-click and select "Start".
- **Frontend dependency errors**: Delete your `node_modules` folder and run `npm install` again.

Happy coding! 🎉
