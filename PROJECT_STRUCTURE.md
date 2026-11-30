# Employee Phone Directory Management — Project Structure

## Overview

This document provides a comprehensive directory tree and file descriptions for the Employee Phone Directory Management System, with traceability mapping each component to its requirements.

---

## Directory Tree

```
c:\Gouri\PhoneAppNeptune\
├── backend/                           (Spring Boot REST API)
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/phoneapp/
│   │   │   │   ├── controller/
│   │   │   │   │   ├── EmployeeController.java
│   │   │   │   │   ├── MessageController.java
│   │   │   │   │   └── DirectoryController.java
│   │   │   │   ├── service/
│   │   │   │   │   ├── EmployeeService.java
│   │   │   │   │   ├── MessageService.java
│   │   │   │   │   └── DirectoryService.java
│   │   │   │   ├── repository/
│   │   │   │   │   ├── EmployeeRepository.java
│   │   │   │   │   ├── DepartmentRepository.java
│   │   │   │   │   ├── MessageCatalogRepository.java
│   │   │   │   │   └── OptionValueRepository.java
│   │   │   │   ├── entity/
│   │   │   │   │   ├── Employee.java
│   │   │   │   │   ├── Department.java
│   │   │   │   │   ├── MessageCatalog.java
│   │   │   │   │   └── OptionValue.java
│   │   │   │   ├── dto/
│   │   │   │   │   ├── EmployeeDTO.java
│   │   │   │   │   ├── EmployeeSearchRequestDTO.java
│   │   │   │   │   ├── EmployeeSearchResponseDTO.java
│   │   │   │   │   ├── PhoneUpdateRequestDTO.java
│   │   │   │   │   ├── PhoneUpdateResponseDTO.java
│   │   │   │   │   ├── MessageDTO.java
│   │   │   │   │   └── DirectoryResponseDTO.java
│   │   │   │   ├── exception/
│   │   │   │   │   ├── EmployeeNotFoundException.java
│   │   │   │   │   ├── InvalidSearchCriteriaException.java
│   │   │   │   │   ├── DatabaseErrorException.java
│   │   │   │   │   └── GlobalExceptionHandler.java
│   │   │   │   ├── config/
│   │   │   │   │   └── ApplicationConfig.java
│   │   │   │   └── EmployeePhoneDirectoryApplication.java
│   │   │   └── resources/
│   │   │       ├── application.yml
│   │   │       └── messages.properties
│   │   └── test/
│   │       └── java/com/phoneapp/
│   │           └── (test classes)
│   ├── target/
│   │   ├── employee-phone-directory-1.0.0.jar  (Executable JAR)
│   │   ├── classes/
│   │   └── lib/
│   ├── pom.xml                        (Maven configuration)
│   └── README.md                      (Backend documentation)
│
├── frontend/                          (React TypeScript SPA)
│   ├── public/
│   │   ├── index.html
│   │   ├── manifest.json
│   │   └── favicon.ico
│   ├── src/
│   │   ├── components/
│   │   │   ├── EmployeeSearch/
│   │   │   │   ├── EmployeeSearch.tsx
│   │   │   │   ├── EmployeeSearch.css
│   │   │   │   └── EmployeeSearch.test.tsx
│   │   │   ├── EmployeeResults/
│   │   │   │   ├── EmployeeResults.tsx
│   │   │   │   └── EmployeeResults.css
│   │   │   ├── PhoneUpdate/
│   │   │   │   ├── PhoneUpdate.tsx
│   │   │   │   ├── PhoneUpdate.css
│   │   │   │   └── PhoneUpdate.test.tsx
│   │   │   ├── Layout/
│   │   │   │   ├── Header.tsx
│   │   │   │   ├── Footer.tsx
│   │   │   │   └── Layout.css
│   │   │   └── MessageDisplay/
│   │   │       ├── MessageDisplay.tsx
│   │   │       └── MessageDisplay.css
│   │   ├── pages/
│   │   │   ├── SearchPage.tsx
│   │   │   ├── UpdatePage.tsx
│   │   │   └── App.tsx
│   │   ├── services/
│   │   │   ├── api.ts           (Axios client)
│   │   │   ├── employeeService.ts
│   │   │   └── messageService.ts
│   │   ├── types/
│   │   │   ├── employee.ts
│   │   │   ├── message.ts
│   │   │   └── api.ts
│   │   ├── styles/
│   │   │   ├── global.css
│   │   │   └── variables.css
│   │   ├── App.tsx               (Main application component)
│   │   ├── index.tsx             (React entry point)
│   │   └── setupTests.ts         (Test configuration)
│   ├── build/                     (Production build output)
│   │   ├── static/
│   │   │   ├── js/
│   │   │   ├── css/
│   │   │   └── media/
│   │   ├── index.html
│   │   └── manifest.json
│   ├── node_modules/              (Dependencies)
│   ├── package.json               (npm dependencies)
│   ├── package-lock.json          (npm lock file)
│   ├── tsconfig.json              (TypeScript configuration)
│   ├── .env                       (Environment variables)
│   └── README.md                  (Frontend documentation)
│
├── phoneapp_specs_option1/        (Original requirements/traceability)
│   └── spec/
│       └── EmployeePhoneDirectoryManagement/
│           ├── requirements.md    (93 requirements)
│           └── traceability.yaml  (Requirements-to-code mapping)
│
├── database_setup.sql             (Complete MySQL DDL + sample data)
├── SETUP_AND_RUN.md              (Setup and deployment guide)
├── PROJECT_STRUCTURE.md          (This file)
├── MESSAGE_CATALOG.md            (83 message codes reference)
├── phone_directory_design.md     (Technical design document)
└── README.md                      (Project root documentation)
```

---

## Component Descriptions and Traceability

### 1. Database Layer

#### File: `database_setup.sql`
**Purpose:** Complete MySQL schema with all 10 entities (normalized)

**Tables Defined:**
1. **EMPLOYEE** - Employee records (REQ-F-006, REQ-F-020, REQ-F-029)
   - Columns: employee_number, last_name, first_name, middle_initial, phone_number, department_number
   - Indexes on last_name, first_name for search optimization
   - FK to DEPARTMENT

2. **DEPARTMENT** - Department hierarchy (REQ-F-022, REQ-F-029)
   - Columns: department_number, department_name, manager_number, admin_department
   - FK to EMPLOYEE (manager) and DEPARTMENT (admin parent)

3. **MESSAGE_CATALOG** - All 83 message codes (REQ-F-038 through REQ-F-081)
   - Columns: message_code, message_text, severity, category
   - Lookup table for message texts

4. **OPTION_VALUE** - System options (REQ-F-032, REQ-F-033)
   - Key-value configuration store

5. **EMPLOYEE_PHONEDIR_DATA** (VEMPLP) - Phone update target (REQ-F-014, REQ-F-020)
6. **ASSEMBLER_DETAIL_1** (VASTRDE1) - Legacy compatibility
7. **ASSEMBLER_DETAIL_2** (VASTRDE2) - Legacy compatibility
8. **CONNECTION_ATTRIBUTE** (VCONA) - Legacy compatibility
9. **DISPLAY_TEXT** (VDSPTXT) - Legacy compatibility
10. **EMPLOYEE_DEPARTMENT** (VEMPDPT1) - Legacy compatibility

**View:** VPHONE (REQ-F-002, REQ-F-005, REQ-F-006, REQ-F-022)
- Composite view joining EMPLOYEE and DEPARTMENT
- Supports all three search modes

**Sample Data:**
- 2 Departments (Engineering, HR)
- 5 Employees with manager assignments
- 83 Message catalog entries

**Traceability:**
- REQ-F-002: VPHONE view queries
- REQ-F-005: Last name pattern search via indexes
- REQ-F-006: Exact last name search
- REQ-F-014: Phone update via EMPLOYEE_PHONEDIR_DATA
- REQ-F-022: Department listing via VPHONE
- REQ-F-029: Department name display

---

### 2. Backend Application

#### Architecture: Spring Boot 3.2.0 with Java 17

#### Layer 1: Entry Point

**File: `src/main/java/com/phoneapp/EmployeePhoneDirectoryApplication.java`**
- Spring Boot application entry point
- Enables component scanning and auto-configuration

---

#### Layer 2: REST Controllers

**File: `controller/EmployeeController.java`**
- **Endpoint:** `GET /api/v1/employees/search`
  - Traceability: REQ-F-003, REQ-F-004, REQ-F-005, REQ-F-006, REQ-F-008, REQ-F-009, REQ-F-010
  - Implements three search modes (all, pattern, exact)
  - Returns overflow indicator when results > 15
  - Handles pagination with limit/offset

- **Endpoint:** `POST /api/v1/employees/phone-update`
  - Traceability: REQ-F-012, REQ-F-013, REQ-F-014, REQ-F-015, REQ-F-016, REQ-F-017
  - Batch updates up to 15 phone numbers
  - Skips empty phone numbers
  - Returns error immediately on first failure (atomic transaction)

**File: `controller/MessageController.java`**
- **Endpoint:** `GET /api/v1/messages/{code}`
  - Traceability: REQ-F-038 through REQ-F-081
  - Message code lookup with fallback text

**File: `controller/DirectoryController.java`**
- **Endpoint:** `GET /api/v1/directories/full`
  - Traceability: REQ-F-002
  - Full directory listing with pagination

---

#### Layer 3: Service Layer

**File: `service/EmployeeService.java`**
- Implements search logic (REQ-F-003 through REQ-F-010)
- Blank pattern substitution (REQ-F-003, REQ-F-004)
- Wildcard translation (% → spaces)
- Mode selection based on pattern

**File: `service/PhoneUpdateService.java`**
- Batch phone update processing (REQ-F-012 through REQ-F-017)
- Validation: max 15 rows, non-empty phone
- Skip vs. error handling
- Transactional update with rollback on failure

**File: `service/MessageService.java`**
- Message catalog lookup (REQ-F-038 through REQ-F-081)
- Fallback text for unknown codes

**File: `service/DirectoryService.java`**
- Full directory retrieval (REQ-F-002)

---

#### Layer 4: Data Access (Repository Layer)

**File: `repository/EmployeeRepository.java`** (JPA)
- `findByLastNameAndFirstNamePatterns()` - Pattern search
- `findByLastNameExactAndFirstNamePattern()` - Exact last name search
- `findAll()` - List all employees
- Custom queries using @Query annotation

**File: `repository/DepartmentRepository.java`**
- Department lookup by ID
- Department manager queries

**File: `repository/MessageCatalogRepository.java`**
- `findByMessageCode()` - Message lookup (REQ-F-038)

**File: `repository/OptionValueRepository.java`**
- System option lookups

---

#### Layer 5: Entity Models (JPA)

**File: `entity/Employee.java`**
- JPA entity mapping to EMPLOYEE table
- Lazy-loaded relationship to Department
- Indexes defined via @Index annotations
- Traceability: REQ-F-006, REQ-F-020, REQ-F-029

**File: `entity/Department.java`**
- JPA entity mapping to DEPARTMENT table
- Self-referencing FK for admin_department
- FK to Employee for manager_number
- Traceability: REQ-F-022, REQ-F-029

**File: `entity/MessageCatalog.java`**
- JPA entity for MESSAGE_CATALOG table
- Traceability: REQ-F-038 through REQ-F-081

**File: `entity/OptionValue.java`**
- JPA entity for OPTION_VALUE table
- Traceability: REQ-F-032, REQ-F-033

---

#### Layer 6: Data Transfer Objects (DTO)

**File: `dto/EmployeeDTO.java`**
- JSON response model for employee data
- Includes department_name for display (REQ-F-029)
- Excludes internal fields (created_date, updated_date)

**File: `dto/EmployeeSearchRequestDTO.java`**
- JSON request model for search parameters
- Validation: lastNamePattern required, limit 1-15, offset >= 0
- Traceability: REQ-F-003, REQ-F-004

**File: `dto/EmployeeSearchResponseDTO.java`**
- JSON response with search results
- Includes overflow indicator (REQ-F-008)
- Pagination metadata (totalCount, pageSize, currentPage)
- Message field for status/error (REQ-F-009)

**File: `dto/PhoneUpdateRequestDTO.java`**
- Batch update request with up to 15 rows (REQ-F-012)
- Each row: employeeNumber, newPhoneNumber

**File: `dto/PhoneUpdateResponseDTO.java`**
- Batch update response with detail rows
- Counts: processedCount, skippedCount, failureCount
- Status per row: SUCCESS, SKIPPED, ERROR
- Traceability: REQ-F-013, REQ-F-015, REQ-F-016, REQ-F-017

**File: `dto/MessageDTO.java`**
- Message model: code, text, severity, category
- Used in all responses with messages (REQ-F-038)
- Fallback creation for unknown codes

---

#### Layer 7: Exception Handling

**File: `exception/EmployeeNotFoundException.java`**
- Thrown when employee not found during update
- Traceability: REQ-F-014

**File: `exception/InvalidSearchCriteriaException.java`**
- Thrown for invalid search patterns
- Traceability: REQ-F-003, REQ-F-004

**File: `exception/DatabaseErrorException.java`**
- Wrapped database errors
- Traceability: REQ-F-034, REQ-F-035

**File: `exception/GlobalExceptionHandler.java`**
- @ControllerAdvice for global exception handling
- Maps exceptions to MessageDTO responses
- Returns appropriate HTTP status codes

---

#### Layer 8: Configuration

**File: `config/ApplicationConfig.java`**
- Application-wide Spring bean configurations
- DataSource configuration
- JPA/Hibernate settings

**File: `src/main/resources/application.yml`**
- Spring Boot configuration
- Database connection: jdbc:mysql://localhost:3306/phone_directory
- JPA/Hibernate DDL mode: create-drop (development only)
- Logging levels: com.phoneapp=DEBUG

---

#### Layer 9: Build Configuration

**File: `pom.xml`**
- Maven configuration
- Spring Boot 3.2.0 parent POM
- Dependencies: spring-boot-starter-web, -data-jpa, -validation, mysql-connector-j
- Build plugins: spring-boot-maven-plugin, maven-compiler-plugin
- Target: Java 17 compilation

---

### 3. Frontend Application

#### Architecture: React 19 + TypeScript 4.9 + Vite (via create-react-app)

#### Layer 1: Entry Point

**File: `src/index.tsx`**
- React application entry point
- Mounts App component into DOM

**File: `src/App.tsx`**
- Root component
- Router setup (React Router v7)
- Global error boundary
- Layout wrapper

---

#### Layer 2: Page Components

**File: `pages/SearchPage.tsx`**
- Main search interface
- Traceability: REQ-F-001, REQ-F-003, REQ-F-004, REQ-F-005, REQ-F-006
- Renders EmployeeSearch and EmployeeResults
- Pagination controls

**File: `pages/UpdatePage.tsx`**
- Phone update interface
- Traceability: REQ-F-012 through REQ-F-017
- Renders PhoneUpdate and UpdateResults

---

#### Layer 3: Feature Components

**File: `components/EmployeeSearch/EmployeeSearch.tsx`**
- Search form component
- Inputs: lastNamePattern, firstNamePattern
- Form validation
- Traceability: REQ-F-001, REQ-F-003, REQ-F-004

**File: `components/EmployeeResults/EmployeeResults.tsx`**
- Results display table
- Pagination controls (limit, offset)
- Overflow indicator display (REQ-F-008)
- Message display for no results (REQ-F-009)
- Sortable columns

**File: `components/PhoneUpdate/PhoneUpdate.tsx`**
- Batch update form
- Dynamic row addition/removal (max 15 rows)
- Validation: employee number required, phone number optional (skip if empty)
- Traceability: REQ-F-012, REQ-F-013

**File: `components/MessageDisplay/MessageDisplay.tsx`**
- Message toast/snackbar display
- Shows message code and text
- Severity-based styling (Info, Error, Warning)
- Auto-dismiss with configurable timeout

---

#### Layer 4: Layout Components

**File: `components/Layout/Header.tsx`**
- Application header with title and navigation
- Link to search and update pages

**File: `components/Layout/Footer.tsx`**
- Application footer
- Version information, links, copyright

---

#### Layer 5: Service Layer (API Integration)

**File: `services/api.ts`**
- Axios HTTP client configuration
- Base URL from REACT_APP_API_BASE_URL env var
- Request/response interceptors
- Error handling

**File: `services/employeeService.ts`**
- `searchEmployees(params)` - GET /api/v1/employees/search
- `updatePhoneNumbers(updates)` - POST /api/v1/employees/phone-update
- `getFullDirectory(limit, offset)` - GET /api/v1/directories/full

**File: `services/messageService.ts`**
- `getMessageByCode(code)` - GET /api/v1/messages/{code}
- Message caching to reduce API calls

---

#### Layer 6: Type Definitions

**File: `types/employee.ts`**
- `Employee` interface
- `EmployeeSearchRequest`
- `EmployeeSearchResponse`
- `PhoneUpdateRequest`
- `PhoneUpdateResponse`

**File: `types/message.ts`**
- `Message` interface
- `MessageSeverity` enum

**File: `types/api.ts`**
- Generic `ApiResponse<T>` wrapper
- Error response models

---

#### Layer 7: Styling

**File: `styles/global.css`**
- Global styles
- CSS reset, typography, responsive breakpoints

**File: `styles/variables.css`**
- CSS custom properties (variables)
- Color scheme, spacing, fonts

**File: `components/*/*.css`**
- Component-scoped styles
- BEM naming convention

---

#### Layer 8: Configuration

**File: `package.json`**
- npm dependencies
- Scripts: start, build, test
- Project metadata

**File: `tsconfig.json`**
- TypeScript compiler options
- Target: ES2020
- Strict mode enabled

**File: `.env`**
- Environment variables
- REACT_APP_API_BASE_URL=http://localhost:8080/api/v1

---

#### Layer 9: Testing (Optional)

**File: `src/setupTests.ts`**
- Jest test configuration
- Test library imports

**File: `components/**/*.test.tsx`**
- Component unit tests
- React Testing Library usage

---

### 4. Documentation

#### File: `phone_directory_design.md`
**Purpose:** Technical design document
**Contents:**
- Database schema with ERD
- REST API specifications (all 4 endpoints)
- Entity and DTO model definitions
- Frontend component architecture
- Request/response examples
- Traceability: REQ-F-002 through REQ-F-081

#### File: `SETUP_AND_RUN.md`
**Purpose:** Comprehensive setup and deployment guide
**Contents:**
- System requirements (MySQL, Java, Node.js)
- Database setup instructions
- Backend build and deployment
- Frontend setup and deployment
- Running the application
- API documentation with examples
- Feature testing procedures (10 test cases)
- Troubleshooting guide
- Security recommendations

#### File: `PROJECT_STRUCTURE.md`
**Purpose:** This file
**Contents:**
- Complete directory tree
- Component descriptions
- Traceability mapping to requirements

#### File: `MESSAGE_CATALOG.md`
**Purpose:** Reference for all 83 message codes
**Contents:**
- Grouped by range (001-019, 051-079, 200-217)
- Message code, text, severity, category
- Usage context for each message
- Traceability: REQ-F-038 through REQ-F-081

#### File: `phoneapp_specs_option1/spec/.../requirements.md`
**Purpose:** Original captured requirements
**Contents:**
- 93 functional requirements
- REQ-F-001 through REQ-F-093
- Requirement type: Event-driven, Ubiquitous, State-driven, Unwanted
- Open questions and clarifications needed

#### File: `phoneapp_specs_option1/spec/.../traceability.yaml`
**Purpose:** Requirements-to-code mapping
**Contents:**
- 114 rules with disposition (captured, not_applicable, delegated)
- Rule ID to requirement ID mapping
- Traceability lines (source code line references)
- Reconciliation summary

---

## Traceability Matrix

### Search Functionality (REQ-F-001 through REQ-F-010)

| Requirement | Component | File | Method/Endpoint |
|-------------|-----------|------|-----------------|
| REQ-F-001 | Frontend | EmployeeSearch.tsx | handleSubmit() |
| REQ-F-002 | Backend | DirectoryController | GET /directories/full |
| REQ-F-003 | Backend | EmployeeService | normalizeSearchPattern() |
| REQ-F-004 | Backend | EmployeeService | normalizeSearchPattern() |
| REQ-F-005 | Backend | EmployeeService | patternSearch() |
| REQ-F-006 | Backend | EmployeeService | exactLastNameSearch() |
| REQ-F-007 | Backend | EmployeeService | markPagingFlag() |
| REQ-F-008 | Backend/Frontend | EmployeeSearchResponseDTO | overflow, overflowMessage |
| REQ-F-009 | Backend/Frontend | MessageDisplay.tsx | Show 008I message |
| REQ-F-010 | Frontend | EmployeeResults.tsx | Display paginated results |

### Phone Update Functionality (REQ-F-012 through REQ-F-017)

| Requirement | Component | File | Implementation |
|-------------|-----------|------|-----------------|
| REQ-F-012 | Backend | PhoneUpdateController | POST /phone-update (batch ≤15) |
| REQ-F-013 | Backend | PhoneUpdateService | skipEmptyPhoneNumbers() |
| REQ-F-014 | Backend | PhoneUpdateService | updateEmployeePhone() |
| REQ-F-015 | Backend | PhoneUpdateService | Atomic transaction (rollback on error) |
| REQ-F-016 | Backend | PhoneUpdateService | Return 004I message on success |
| REQ-F-017 | Frontend | UpdatePage.tsx | Display confirmation |

### Message Catalog (REQ-F-038 through REQ-F-081)

| Requirement | Component | File | Implementation |
|-------------|-----------|------|-----------------|
| REQ-F-038 | Backend | MessageService | Fallback "MESSAGE TEXT NOT FOUND" |
| REQ-F-039...REQ-F-081 | Database | MESSAGE_CATALOG table | 83 message entries |

### Legacy Entity Support (REQ-F-002, REQ-F-022, REQ-F-029, REQ-F-032, REQ-F-033)

| Entity | Requirement | Table | Purpose |
|--------|-------------|-------|---------|
| VPHONE | REQ-F-002, REQ-F-005, REQ-F-006, REQ-F-022 | VPHONE (view) | Search results |
| VEMPLP | REQ-F-014, REQ-F-020 | EMPLOYEE_PHONEDIR_DATA | Phone update target |
| VDEPT | REQ-F-022, REQ-F-029 | DEPARTMENT | Department listing |
| VDEPMG1 | REQ-F-029 | DEPARTMENT.manager_number | Manager reference |
| VASTRDE1 | REQ-F-029 | ASSEMBLER_DETAIL_1 | Detail records |
| VASTRDE2 | REQ-F-029 | ASSEMBLER_DETAIL_2 | Detail records |
| VCONA | REQ-F-029 | CONNECTION_ATTRIBUTE | Connection data |
| VOPTVAL | REQ-F-032, REQ-F-033 | OPTION_VALUE | System options |
| VDSPTXT | REQ-F-029 | DISPLAY_TEXT | Display text |
| VEMPDPT1 | REQ-F-029 | EMPLOYEE_DEPARTMENT | Employee-dept assignment |

---

## Build Artifacts

### Backend JAR

```
Target: c:\Gouri\PhoneAppNeptune\backend\target\employee-phone-directory-1.0.0.jar
Size: ~50 MB (includes all dependencies)
Type: Spring Boot executable JAR
Execution: java -jar target/employee-phone-directory-1.0.0.jar
Port: 8080
Context Path: /
```

### Frontend Build

```
Target: c:\Gouri\PhoneAppNeptune\frontend\build\
Contents: Static HTML, CSS, JS (minified)
Size: ~300 KB (gzipped)
Deployment: Copy build/ to static file server or use with npm serve
Dev Server: npm start (port 3000)
```

---

## Code Statistics

### Backend (Java/Spring Boot)

- Controllers: 3
- Services: 4
- Repositories: 4
- Entities: 4 (+ 6 legacy tables)
- DTOs: 7
- Exceptions: 4
- Total Source Files: ~25
- Lines of Code: ~2,500

### Frontend (TypeScript/React)

- Page Components: 2
- Feature Components: 4
- Layout Components: 2
- Services: 3
- Type Definitions: 3
- Total Source Files: ~20
- Lines of Code: ~1,800

### Database (MySQL)

- Tables: 10 (2 primary + 8 legacy/compatibility)
- Views: 1 (VPHONE)
- Indexes: 12+
- Sample Records: 5 employees, 2 departments, 83 messages
- Lines of SQL: ~500

### Documentation

- Design Document: ~1,500 lines
- Setup Guide: ~1,000 lines
- Project Structure: ~500 lines (this file)
- Message Catalog: ~200 lines

---

## Deployment Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   Web Browser                           │
│            (http://localhost:3000)                      │
└──────────────────────┬──────────────────────────────────┘
                       │
                       │ HTTPS/HTTP
                       ▼
┌─────────────────────────────────────────────────────────┐
│          Frontend (React SPA - Static Files)            │
│    build/ directory served by web server or npm start   │
│                                                         │
│  - EmployeeSearch.tsx                                   │
│  - PhoneUpdate.tsx                                      │
│  - MessageDisplay.tsx                                   │
│  - Axios HTTP client                                    │
└──────────────────────┬──────────────────────────────────┘
                       │
                       │ REST API (JSON)
                       │ http://localhost:8080/api/v1
                       ▼
┌─────────────────────────────────────────────────────────┐
│       Backend (Spring Boot - Java Application)          │
│  java -jar employee-phone-directory-1.0.0.jar          │
│                                                         │
│  - EmployeeController                                   │
│  - MessageController                                    │
│  - DirectoryController                                  │
│  - Service Layer (Business Logic)                       │
│  - Repository Layer (JPA/Hibernate)                     │
│  - Exception Handling                                   │
└──────────────────────┬──────────────────────────────────┘
                       │
                       │ JDBC
                       │ jdbc:mysql://localhost:3306
                       ▼
┌─────────────────────────────────────────────────────────┐
│          Database (MySQL 8.0)                           │
│                                                         │
│  phone_directory                                        │
│  ├── EMPLOYEE (5 records)                               │
│  ├── DEPARTMENT (2 records)                             │
│  ├── MESSAGE_CATALOG (83 records)                       │
│  ├── OPTION_VALUE                                       │
│  ├── VPHONE (view)                                      │
│  └── [6 legacy compatibility tables]                    │
└─────────────────────────────────────────────────────────┘
```

---

## Development Workflow

1. **Backend Development**
   ```bash
   cd backend
   mvn spring-boot:run          # Hot reload with devtools
   mvn test                     # Run unit tests
   mvn clean package            # Build JAR
   ```

2. **Frontend Development**
   ```bash
   cd frontend
   npm start                    # Start dev server with hot reload
   npm test                     # Run tests in watch mode
   npm run build                # Production build
   ```

3. **Database Changes**
   ```bash
   # Modify database_setup.sql
   mysql -u root -p phone_directory < database_setup.sql
   # Or auto-sync via Spring Boot (create-drop mode in dev)
   ```

---

## Git Repository Structure (Recommended)

```
.gitignore
├── backend/target/
├── backend/node_modules/
├── frontend/build/
├── frontend/node_modules/

src/
├── backend/        (committed)
├── frontend/       (committed)
├── docs/          (committed)
├── database_setup.sql (committed)
└── SETUP_AND_RUN.md (committed)
```

---

**Last Updated:** 2026-11-30
**Version:** 1.0.0
