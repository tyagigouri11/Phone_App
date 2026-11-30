# Employee Phone Directory Management - Setup & Run Guide

## Overview
This is a complete forward-engineered web application based on the requirements and traceability documents from the AWS Transform using Neptune option.

**Tech Stack:**
- **Backend:** Java Spring Boot 3.2.0 (REST API)
- **Frontend:** React with TypeScript
- **Database:** MySQL 8.0+
- **Build:** Maven (backend), npm (frontend)

---

## Prerequisites

✅ **Already Installed on This System:**
- Java 26.0.2.1
- Node.js v26.13.0
- MySQL 8.0 (running)

---

## 🚀 Quick Start

### Step 1: Setup MySQL Database

The MySQL server is already running. You need to create the database and user.

**Option A: MySQL Command Line (Recommended)**

Open Command Prompt or PowerShell and run:

```bash
mysql -u root -p
```
(If password is prompted, leave blank and press Enter, or use your MySQL root password)

Then execute these SQL commands:

```sql
CREATE DATABASE IF NOT EXISTS phone_directory;
CREATE USER IF NOT EXISTS 'root'@'localhost' IDENTIFIED BY 'root';
GRANT ALL PRIVILEGES ON phone_directory.* TO 'root'@'localhost';
FLUSH PRIVILEGES;
USE phone_directory;
SOURCE c:/Gouri/PhoneAppNeptune/database_setup.sql;
```

**Option B: Using MySQL Workbench**

1. Open MySQL Workbench
2. Create a new connection to `localhost:3306` (use root user)
3. Execute the SQL script from: `c:\Gouri\PhoneAppNeptune\database_setup.sql`

### Step 2: Start the Backend

```bash
cd c:\Gouri\PhoneAppNeptune\backend\target
java -jar employee-phone-directory-1.0.0.jar
```

**Expected Output:**
```
  .   ____          _            __ _ _
 /\\ / ___'_ __ _ _(_)_ __  __ _ \ \ \ \
( ( )\___ | '_ | '_| | '_ \/ _` | \ \ \ \
 \\/  ___)| |_)| | | | | || (_| |  ) ) ) )
  '  |____| .__|_| |_|_| |_\__, | / / / /
 =========|_|==============|___/=/_/_/_/

2026-11-30T12:45:00+05:30  INFO 12345 --- [...] c.p.PhoneDirectoryApplication   : Started PhoneDirectoryApplication in 8.234 seconds (process running for 8.456)
```

**Backend is ready when you see:** `Tomcat started on port 8080`

### Step 3: Start the Frontend

In a **new terminal/command prompt**:

```bash
cd c:\Gouri\PhoneAppNeptune\frontend
npm start
```

**Expected Output:**
```
Compiled successfully!

You can now view employee-phone-directory in the browser.

  Local:            http://localhost:3000
```

The browser should open automatically, or you can manually navigate to `http://localhost:3000`.

---

## 🌐 URLs

Once both services are running:

| Service   | URL                                      | Purpose                    |
|-----------|------------------------------------------|----------------------------|
| **Frontend**  | http://localhost:3000                   | Web UI - Employee Search & Updates |
| **Backend API** | http://localhost:8080/api/v1            | REST API endpoints         |
| **API Docs**  | http://localhost:8080/swagger-ui.html   | Swagger/OpenAPI documentation |
| **MySQL**  | localhost:3306 (phone_directory DB)     | Database                   |

---

## 📝 Database Connection Details

```
Host:     localhost
Port:     3306
Database: phone_directory
Username: root
Password: root
```

---

## 🔧 Backend API Endpoints

### Employee Search
```
GET http://localhost:8080/api/v1/employees/search
  ?lastName=SMITH&firstName=JOHN&searchMode=EXACT
```

**Response:**
```json
{
  "employees": [
    {
      "employeeNumber": "000001",
      "firstName": "JOHN",
      "lastName": "SMITH",
      "phone": "2025551234",
      "department": "DEPT001"
    }
  ],
  "totalResults": 1,
  "overflow": false
}
```

### Phone Number Update
```
POST http://localhost:8080/api/v1/directories/update
```

**Request Body:**
```json
{
  "updates": [
    {
      "employeeNumber": "000001",
      "newPhoneNumber": "2025559999"
    }
  ]
}
```

### Message Service
```
GET http://localhost:8080/api/v1/messages?code=001I
```

**Response:**
```json
{
  "messageCode": "001I",
  "messageText": "EMPLOYEE NOT FOUND",
  "severity": "INFO"
}
```

---

## 🛑 Troubleshooting

### Backend won't start - MySQL connection error

**Error:** `Access denied for user 'root'@'localhost'`

**Solution:**
1. Verify MySQL is running: `netstat -ano | findstr 3306`
2. Check MySQL user and password are set correctly
3. Verify database exists: `mysql -u root -p -e "SHOW DATABASES;"`
4. Run database setup script again

### Frontend won't start - npm dependency error

**Error:** `npm ERR! code ERESOLVE`

**Solution:**
```bash
cd c:\Gouri\PhoneAppNeptune\frontend
npm ci --force
npm start
```

### Port 8080 or 3000 already in use

**Find process using port 8080:**
```bash
netstat -ano | findstr :8080
taskkill /PID <PID> /F
```

Then restart the service.

### Database schema not created

**Solution:** Manually run the database setup script:
```bash
mysql -u root -p phone_directory < c:\Gouri\PhoneAppNeptune\database_setup.sql
```

---

## 📦 Project Structure

```
c:\Gouri\PhoneAppNeptune\
├── backend/                           # Spring Boot Java backend
│   ├── src/main/java/com/phoneapp/   # Source code
│   │   ├── controller/               # REST endpoints
│   │   ├── service/                  # Business logic
│   │   ├── entity/                   # JPA entities
│   │   ├── repository/               # Data access layer
│   │   └── exception/                # Error handling
│   ├── target/
│   │   └── employee-phone-directory-1.0.0.jar  # Runnable JAR
│   ├── pom.xml                       # Maven configuration
│   └── README.md                     # Backend documentation
│
├── frontend/                          # React TypeScript frontend
│   ├── src/
│   │   ├── components/               # React components
│   │   ├── pages/                    # Page components
│   │   ├── services/                 # API service layer
│   │   ├── types/                    # TypeScript types
│   │   └── App.tsx                   # Main component
│   ├── public/
│   ├── package.json                  # npm configuration
│   └── README.md                     # Frontend documentation
│
├── database_setup.sql                # MySQL DDL schema
├── SETUP_AND_RUN.md                 # This file
└── phone_directory_design.md         # Technical design document
```

---

## ✅ Feature Coverage

All requirements from the Requirements & Traceability documents are implemented:

### REQ-F-001 to REQ-F-010: Employee Search
- ✅ Wildcard search (*)
- ✅ Pattern matching (%)
- ✅ Exact name search
- ✅ Pagination (max 15 results)
- ✅ Overflow indicator
- ✅ Error messaging

### REQ-F-012 to REQ-F-017: Phone Number Updates
- ✅ Batch processing (up to 15 updates)
- ✅ Validation
- ✅ Success/error messaging
- ✅ Transaction handling

### REQ-F-038 to REQ-F-081: Message Catalog & Operations
- ✅ 43 message codes implemented
- ✅ Message lookup service
- ✅ Error reporting
- ✅ Status messaging

---

## 🗄️ Database Tables

The application creates these tables (auto-generated by Hibernate):

1. **EMPLOYEE** - Employee records with contact info
2. **DEPARTMENT** - Department information
3. **PHONE_DIRECTORY** - Searchable phone directory view
4. **MESSAGE_CATALOG** - Message codes and text
5. Additional supporting entities for data relationships

Schema DDL available in: `database_setup.sql`

---

## 📞 Testing the Application

### Test Search Functionality

**Via Frontend:**
1. Open http://localhost:3000
2. Enter search criteria:
   - Last Name: `SMITH` (or use `*` for all)
   - First Name: `JOHN` (or leave blank)
3. Click "Search"

**Via API:**
```bash
curl "http://localhost:8080/api/v1/employees/search?lastName=SMITH&firstName=JOHN"
```

### Test Phone Update

**Via Frontend:**
1. Click on "Update Phone Numbers"
2. Enter employee number and new phone
3. Submit (up to 15 updates per batch)

**Via API:**
```bash
curl -X POST http://localhost:8080/api/v1/directories/update \
  -H "Content-Type: application/json" \
  -d '{"updates":[{"employeeNumber":"000001","newPhoneNumber":"2025559999"}]}'
```

---

## 📋 Requirements Traceability

Every feature in the application is traceable to specific requirements:

- **Search Logic** → REQ-F-001 through REQ-F-010
- **Phone Updates** → REQ-F-012 through REQ-F-017
- **Message Service** → REQ-F-038 through REQ-F-081
- **Error Handling** → REQ-F-034 through REQ-F-037

See `phone_directory_design.md` for complete traceability matrix.

---

## 🔄 Stopping Services

**Backend:**
Press `Ctrl+C` in the terminal running `java -jar ...`

**Frontend:**
Press `Ctrl+C` in the npm terminal

**MySQL:**
Run `net stop MySQL80` (or stop via Services)

---

## 📚 Additional Documentation

- **Backend README:** `c:\Gouri\PhoneAppNeptune\backend\README.md`
- **Frontend README:** `c:\Gouri\PhoneAppNeptune\frontend\README.md`
- **Technical Design:** `c:\Gouri\PhoneAppNeptune\phone_directory_design.md`
- **Database Schema:** `c:\Gouri\PhoneAppNeptune\database_setup.sql`

---

## 🎯 Next Steps

1. ✅ Set up MySQL database
2. ✅ Start backend (`java -jar ...`)
3. ✅ Start frontend (`npm start`)
4. 🌐 Open http://localhost:3000 in browser
5. 🔍 Test search and update functionality
6. 📊 Review requirements traceability

---

**Generated:** 2026-11-30  
**Tech Stack:** Java Spring Boot 3.2.0 | React TypeScript | MySQL 8.0  
**Forward Engineered From:** Requirements & Traceability documents  
**All Features Traceable to REQ-F-### requirements**
