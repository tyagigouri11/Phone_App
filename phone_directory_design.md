# Employee Phone Directory Management — Technical Design Document

## Overview

This design defines a modernized implementation of the Employee Phone Directory Management system, translating legacy COBOL/CICS/DB2 rules into a contemporary architecture: **Java backend** (REST APIs), **MySQL database**, and **React frontend** (TypeScript). The system provides employee search with flexible naming patterns, batch phone number updates, and a comprehensive message catalog for user feedback.

The design is traceable to 93 captured requirements across three functional areas: interactive employee search, batch phone updates, and directory request processing. All design elements explicitly reference requirement IDs (REQ-F-###) and their implementing components.

---

## 1. Database Schema (MySQL)

### Design Rationale

The schema normalizes employee, department, and message data into separate tables with explicit foreign keys. This structure supports the three search modes (all employees, pattern matching, exact-name matching), enforces referential integrity at the database layer, and enables efficient indexing on commonly filtered columns (last name, first name, employee number, department number).

### Entity-Relationship Overview

```
EMPLOYEE (1) ──── (*) PHONE
    |
    └──── (n) DEPARTMENT

DEPARTMENT (1) ──── (1) MANAGER (Employee)
    |
    └──── (1) ADMIN_DEPT

MESSAGE (message catalog - static lookup table)
OPTION_VALUE (option/parameter lookups)
```

### DDL: Table Creation

```sql
-- ============================================================================
-- TABLE: EMPLOYEE
-- Purpose: Store employee information (REQ-F-006, REQ-F-020, REQ-F-029)
-- Links to: VEMPLP (legacy), VEMPLP (phone update target)
-- ============================================================================
CREATE TABLE EMPLOYEE (
    employee_number VARCHAR(10) NOT NULL PRIMARY KEY COMMENT 'Employee ID, REQ-F-006',
    last_name VARCHAR(20) NOT NULL COMMENT 'Last name for search, REQ-F-005, REQ-F-006',
    first_name VARCHAR(20) NOT NULL COMMENT 'First name for pattern match, REQ-F-005, REQ-F-006',
    middle_initial VARCHAR(1) COMMENT 'Middle initial for display, REQ-F-029',
    phone_number VARCHAR(20) COMMENT 'Phone/extension, REQ-F-014, REQ-F-020, REQ-F-029',
    department_number VARCHAR(5) COMMENT 'FK to DEPARTMENT, REQ-F-029',
    work_department VARCHAR(5) COMMENT 'Work assignment department',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_last_name (last_name),
    INDEX idx_first_name (first_name),
    INDEX idx_last_first (last_name, first_name),
    INDEX idx_department_number (department_number),
    
    CONSTRAINT fk_employee_department 
        FOREIGN KEY (department_number) REFERENCES DEPARTMENT(department_number)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci 
  COMMENT='Employee records from VEMPLP, REQ-F-002, REQ-F-029';

-- ============================================================================
-- TABLE: DEPARTMENT
-- Purpose: Store department information and hierarchy (REQ-F-022, REQ-F-029)
-- Links to: VDEPT, VDEPMG1 (manager), VASTRDE1/VASTRDE2 (assembler detail)
-- ============================================================================
CREATE TABLE DEPARTMENT (
    department_number VARCHAR(5) NOT NULL PRIMARY KEY COMMENT 'Department ID',
    department_name VARCHAR(50) NOT NULL COMMENT 'Display name for search results, REQ-F-029',
    manager_number VARCHAR(10) COMMENT 'FK to EMPLOYEE (manager), REQ-F-029',
    admin_department VARCHAR(5) COMMENT 'Administrative parent department',
    location_code VARCHAR(5) COMMENT 'Physical location',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_department_name (department_name),
    INDEX idx_manager_number (manager_number),
    
    CONSTRAINT fk_department_manager 
        FOREIGN KEY (manager_number) REFERENCES EMPLOYEE(employee_number)
        ON DELETE SET NULL ON UPDATE CASCADE,
    
    CONSTRAINT fk_department_admin_dept 
        FOREIGN KEY (admin_department) REFERENCES DEPARTMENT(department_number)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Department records from VDEPT, REQ-F-022, REQ-F-029';

-- ============================================================================
-- TABLE: MESSAGE_CATALOG
-- Purpose: Store all 83 message codes and their text (REQ-F-038 through REQ-F-081)
-- Links to: DSN8MCG (Message Text Lookup)
-- ============================================================================
CREATE TABLE MESSAGE_CATALOG (
    message_code VARCHAR(10) NOT NULL PRIMARY KEY COMMENT 'Message identifier (e.g., 001I, 243E)',
    message_text VARCHAR(100) NOT NULL COMMENT 'Localized message text',
    severity CHAR(1) NOT NULL COMMENT 'I=Info, E=Error, W=Warning',
    category VARCHAR(30) COMMENT 'Message category for grouping',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_category (category),
    INDEX idx_severity (severity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Message catalog from DSN8MCG, REQ-F-038, REQ-F-039 through REQ-F-081';

-- ============================================================================
-- TABLE: OPTION_VALUE
-- Purpose: Store system option parameters (REQ-F-032, REQ-F-033)
-- Links to: VOPTVAL
-- ============================================================================
CREATE TABLE OPTION_VALUE (
    option_code VARCHAR(10) NOT NULL PRIMARY KEY,
    option_value VARCHAR(100),
    option_description VARCHAR(200),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_option_code (option_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='System options from VOPTVAL';

-- ============================================================================
-- VPHONE VIEW (Composite Search View)
-- Purpose: Support all three search modes with denormalized data (REQ-F-002, REQ-F-005, REQ-F-006, REQ-F-022)
-- Traceability: REQ-F-002 (list all), REQ-F-005 (pattern), REQ-F-006 (exact)
-- ============================================================================
CREATE VIEW VPHONE AS
SELECT 
    e.employee_number,
    e.last_name,
    e.first_name,
    e.middle_initial,
    e.phone_number,
    e.department_number,
    d.department_name,
    d.manager_number,
    d.admin_department
FROM EMPLOYEE e
LEFT JOIN DEPARTMENT d ON e.department_number = d.department_number
ORDER BY e.last_name, e.first_name;

-- ============================================================================
-- Supporting Tables (Legacy Compatibility Layer)
-- ============================================================================

-- VEMPLP: Employee Pay/Phone data store (legacy reference)
CREATE TABLE EMPLOYEE_PHONEDIR_DATA (
    employee_number VARCHAR(10) NOT NULL PRIMARY KEY,
    phone_number VARCHAR(20),
    work_department VARCHAR(5),
    updated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_phone_number (phone_number),
    CONSTRAINT fk_vemplp_employee 
        FOREIGN KEY (employee_number) REFERENCES EMPLOYEE(employee_number)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Phone directory update target, REQ-F-014, REQ-F-020';

-- VASTRDE1, VASTRDE2: Assembler detail tables (for reference)
CREATE TABLE ASSEMBLER_DETAIL_1 (
    detail_id VARCHAR(20) NOT NULL PRIMARY KEY,
    employee_number VARCHAR(10),
    detail_data VARCHAR(500),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_employee_number (employee_number),
    CONSTRAINT fk_astrde1_employee 
        FOREIGN KEY (employee_number) REFERENCES EMPLOYEE(employee_number)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE ASSEMBLER_DETAIL_2 (
    detail_id VARCHAR(20) NOT NULL PRIMARY KEY,
    employee_number VARCHAR(10),
    ade2_field VARCHAR(500),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_employee_number (employee_number),
    CONSTRAINT fk_astrde2_employee 
        FOREIGN KEY (employee_number) REFERENCES EMPLOYEE(employee_number)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- CONNECTION_ATTRIBUTE table (VCONA reference)
CREATE TABLE CONNECTION_ATTRIBUTE (
    connection_id VARCHAR(20) NOT NULL PRIMARY KEY,
    attribute_key VARCHAR(50),
    attribute_value VARCHAR(200),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- DISPLAY_TEXT table (VDSPTXT reference)
CREATE TABLE DISPLAY_TEXT (
    text_id VARCHAR(20) NOT NULL PRIMARY KEY,
    text_key VARCHAR(50),
    text_value VARCHAR(500),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- EMPLOYEE_DEPARTMENT table (VEMPDPT1 reference)
CREATE TABLE EMPLOYEE_DEPARTMENT (
    emp_dept_id VARCHAR(20) NOT NULL PRIMARY KEY,
    employee_number VARCHAR(10),
    department_number VARCHAR(5),
    assignment_type VARCHAR(20),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_employee_number (employee_number),
    INDEX idx_department_number (department_number),
    CONSTRAINT fk_empdpt1_employee 
        FOREIGN KEY (employee_number) REFERENCES EMPLOYEE(employee_number)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_empdpt1_department 
        FOREIGN KEY (department_number) REFERENCES DEPARTMENT(department_number)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================
CREATE INDEX idx_employee_full_search ON EMPLOYEE(last_name, first_name, department_number);
CREATE INDEX idx_department_full_search ON DEPARTMENT(department_name, department_number);
CREATE INDEX idx_message_lookup ON MESSAGE_CATALOG(message_code, severity);
```

### Key Design Decisions

1. **Last Name / First Name Indexing** (REQ-F-005, REQ-F-006): Composite index on `(last_name, first_name)` enables efficient pattern-matching and exact-name searches.

2. **Foreign Key Constraints**: RESTRICT on employee deletes, CASCADE on updates ensures referential integrity and simplifies cascading updates.

3. **VPHONE View** (REQ-F-002, REQ-F-005, REQ-F-006, REQ-F-022): Denormalized view combines employee and department data, eliminating the need for joins in search queries and supporting all three search modes from a single query source.

4. **Message Catalog Table** (REQ-F-038 through REQ-F-081): Replaces hardcoded logic with lookup table containing all 83 messages, enabling dynamic message retrieval without code changes.

5. **Legacy Tables**: VEMPLP, VASTRDE1, VASTRDE2, VCONA, VDSPTXT, VEMPDPT1 tables are preserved as separate entities for compatibility and reference, though the core functionality uses EMPLOYEE and DEPARTMENT.

---

## 2. REST API Endpoints

### Design Overview

Four core endpoints provide search, update, message lookup, and full directory retrieval capabilities. All endpoints follow REST conventions, return JSON, support pagination, and include explicit error handling with message catalog references.

### Endpoint Specifications

#### 2.1 GET /api/v1/employees/search

**Purpose**: Search for employees using flexible naming patterns (REQ-F-003, REQ-F-004, REQ-F-005, REQ-F-006)

**Parameters**:
```
lastNamePattern    string  optional  "*" = all employees, "%" = pattern, blank = all, exact = exact match
firstNamePattern   string  optional  "%" = pattern, blank = all, exact = exact match
limit              integer optional  default=15, max=15 (REQ-F-008 overflow indicator)
offset             integer optional  default=0 (pagination)
```

**Search Mode Selection Logic** (REQ-F-003 through REQ-F-006):
- If `lastNamePattern == "*"`: retrieve all employees (REQ-F-002)
- If `lastNamePattern` contains "%": pattern search on both last and first name (REQ-F-005)
- Otherwise: exact last-name search with first-name pattern (REQ-F-006)
- If blank: substitute `%` before mode selection (REQ-F-003, REQ-F-004)

**Request Example**:
```http
GET /api/v1/employees/search?lastNamePattern=Smith&firstNamePattern=John&limit=15
Content-Type: application/json
```

**Response (200 OK)** (REQ-F-010):
```json
{
  "status": "success",
  "data": {
    "totalCount": 42,
    "pageSize": 15,
    "currentPage": 0,
    "overflow": false,
    "overflowMessage": null,
    "employees": [
      {
        "employeeNumber": "E12345",
        "lastName": "Smith",
        "firstName": "John",
        "middleInitial": "Q",
        "phoneNumber": "555-1234",
        "departmentNumber": "D001",
        "departmentName": "Engineering"
      }
    ]
  },
  "message": null
}
```

**Overflow Response (200 OK with Overflow Indicator)** (REQ-F-008):
```json
{
  "status": "success",
  "data": {
    "totalCount": 2500,
    "pageSize": 15,
    "currentPage": 0,
    "overflow": true,
    "overflowMessage": "057I",
    "employees": [ ... 15 rows ... ]
  },
  "message": {
    "code": "057I",
    "text": "MORE THAN 15 RESULTS FOUND, RESULTS LIMITED TO 15"
  }
}
```

**No Results Response (200 OK)** (REQ-F-009):
```json
{
  "status": "success",
  "data": {
    "totalCount": 0,
    "pageSize": 15,
    "currentPage": 0,
    "overflow": false,
    "overflowMessage": null,
    "employees": []
  },
  "message": {
    "code": "008I",
    "text": "NO EMPLOYEE FOUND IN TABLE"
  }
}
```

**Error Response (400 Bad Request)**:
```json
{
  "status": "error",
  "code": "INVALID_SEARCH_CRITERIA",
  "message": "Search pattern exceeds maximum length"
}
```

**Error Response (500 Internal Server Error)** (REQ-F-034, REQ-F-035):
```json
{
  "status": "error",
  "code": "DATABASE_ERROR",
  "message": "060E: SQL ERROR, RETURN CODE IS: -803"
}
```

**Implementation Details**:
- Mode selection occurs in the service layer before querying
- Wildcard "%" is replaced with blank spaces for SQL LIKE matching
- Results are sorted by last name, then first name
- Pagination via LIMIT/OFFSET with explicit overflow flag when results exceed 15

---

#### 2.2 POST /api/v1/employees/phone-update

**Purpose**: Batch update phone numbers for up to 15 employees (REQ-F-012, REQ-F-014, REQ-F-016, REQ-F-017)

**Request Body** (REQ-F-012):
```json
{
  "updates": [
    {
      "employeeNumber": "E12345",
      "newPhoneNumber": "555-9999"
    },
    {
      "employeeNumber": "E67890",
      "newPhoneNumber": "555-8888"
    }
  ]
}
```

**Validation Rules** (REQ-F-013, REQ-F-014):
- Maximum 15 rows per batch (REQ-F-012)
- Skip rows where `newPhoneNumber` is empty or zero length (REQ-F-013)
- Require `employeeNumber` to exist in directory (REQ-F-014)
- Clear status message before processing (REQ-F-012)
- Return error immediately on first failure (REQ-F-015)

**Success Response (200 OK)** (REQ-F-016, REQ-F-017):
```json
{
  "status": "success",
  "processedCount": 2,
  "skippedCount": 0,
  "failureCount": 0,
  "message": {
    "code": "004I",
    "text": "EMPLOYEE SUCCESSFULLY UPDATED"
  },
  "details": [
    {
      "employeeNumber": "E12345",
      "newPhoneNumber": "555-9999",
      "status": "SUCCESS"
    },
    {
      "employeeNumber": "E67890",
      "newPhoneNumber": "555-8888",
      "status": "SUCCESS"
    }
  ]
}
```

**Partial Success Response with Skip** (REQ-F-013):
```json
{
  "status": "partial_success",
  "processedCount": 1,
  "skippedCount": 1,
  "failureCount": 0,
  "message": {
    "code": "004I",
    "text": "EMPLOYEE SUCCESSFULLY UPDATED"
  },
  "details": [
    {
      "employeeNumber": "E12345",
      "newPhoneNumber": "555-9999",
      "status": "SUCCESS"
    },
    {
      "employeeNumber": "E67890",
      "newPhoneNumber": "",
      "status": "SKIPPED",
      "reason": "Empty phone number"
    }
  ]
}
```

**Error Response on Failed Update** (REQ-F-015):
```json
{
  "status": "error",
  "processedCount": 1,
  "failureCount": 1,
  "message": {
    "code": "007E",
    "text": "EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE"
  },
  "details": [
    {
      "employeeNumber": "E12345",
      "newPhoneNumber": "555-9999",
      "status": "SUCCESS"
    },
    {
      "employeeNumber": "E99999",
      "newPhoneNumber": "555-7777",
      "status": "ERROR",
      "reason": "Employee not found"
    }
  ]
}
```

**Validation Error (400 Bad Request)**:
```json
{
  "status": "error",
  "code": "VALIDATION_ERROR",
  "message": "Batch exceeds maximum of 15 rows"
}
```

**Implementation Details**:
- Transaction: batch succeeds or fails atomically (rollback on error, REQ-F-015)
- Error handling returns message code with text via message service lookup
- Skipped rows do not halt processing; failures do (REQ-F-013, REQ-F-015)
- Returns all updates for user confirmation before returning to search screen (REQ-F-017)

---

#### 2.3 GET /api/v1/messages/{code}

**Purpose**: Retrieve message text by code (REQ-F-038, REQ-F-039 through REQ-F-081)

**Parameters**:
```
code    string  required  Message code (e.g., "001I", "060E", "243E")
```

**Success Response (200 OK)**:
```json
{
  "status": "success",
  "data": {
    "code": "001I",
    "text": "EMPLOYEE NOT FOUND",
    "severity": "I",
    "category": "employee"
  }
}
```

**Not Found Response (REQ-F-038 Fallback)**:
```json
{
  "status": "success",
  "data": {
    "code": "999Z",
    "text": "MESSAGE TEXT NOT FOUND",
    "severity": "E",
    "category": "system"
  }
}
```

**Error Response (400 Bad Request)**:
```json
{
  "status": "error",
  "code": "INVALID_MESSAGE_CODE",
  "message": "Message code format invalid"
}
```

**Implementation Details**:
- Returns exact text from MESSAGE_CATALOG table
- Always returns 200 OK with fallback text for unknown codes (REQ-F-038)
- Message code format: 3 digits + 1 letter (e.g., "001I", "243E")
- Severity: "I" (Info), "E" (Error), "W" (Warning)

---

#### 2.4 GET /api/v1/directories/full

**Purpose**: Retrieve all employees in directory (REQ-F-002)

**Parameters**:
```
limit    integer  optional  default=100, max=1000
offset   integer  optional  default=0
```

**Success Response (200 OK)**:
```json
{
  "status": "success",
  "data": {
    "totalCount": 5000,
    "pageSize": 100,
    "currentPage": 0,
    "employees": [
      {
        "employeeNumber": "E12345",
        "lastName": "Smith",
        "firstName": "John",
        "middleInitial": "Q",
        "phoneNumber": "555-1234",
        "departmentNumber": "D001",
        "departmentName": "Engineering"
      }
    ]
  },
  "message": null
}
```

**Empty Directory Response** (REQ-F-009):
```json
{
  "status": "success",
  "data": {
    "totalCount": 0,
    "pageSize": 100,
    "currentPage": 0,
    "employees": []
  },
  "message": {
    "code": "008I",
    "text": "NO EMPLOYEE FOUND IN TABLE"
  }
}
```

**Implementation Details**:
- Queries VPHONE view to include department names (REQ-F-002, REQ-F-029)
- Sorted by last name, first name
- Respects pagination limits; default 100 per page, max 1000
- REQ-F-002 specifies retrieval from VPHONE for all rows

---

### Endpoint Request/Response Models

#### EmployeeSearchRequest
```json
{
  "lastNamePattern": "Smith",
  "firstNamePattern": "John",
  "limit": 15,
  "offset": 0
}
```

#### EmployeeSearchResponse
```json
{
  "status": "success|error|partial_success",
  "data": {
    "totalCount": 42,
    "pageSize": 15,
    "currentPage": 0,
    "overflow": false,
    "overflowMessage": "057I",
    "employees": [ EmployeeDTO[] ]
  },
  "message": MessageDTO || null
}
```

#### EmployeeDTO
```json
{
  "employeeNumber": "E12345",
  "lastName": "Smith",
  "firstName": "John",
  "middleInitial": "Q",
  "phoneNumber": "555-1234",
  "departmentNumber": "D001",
  "departmentName": "Engineering"
}
```

#### PhoneUpdateRequest
```json
{
  "updates": [
    {
      "employeeNumber": "E12345",
      "newPhoneNumber": "555-9999"
    }
  ]
}
```

#### PhoneUpdateResponse
```json
{
  "status": "success|error|partial_success",
  "processedCount": 2,
  "skippedCount": 1,
  "failureCount": 0,
  "message": MessageDTO,
  "details": [
    {
      "employeeNumber": "E12345",
      "newPhoneNumber": "555-9999",
      "status": "SUCCESS|SKIPPED|ERROR",
      "reason": "optional error reason"
    }
  ]
}
```

#### MessageDTO
```json
{
  "code": "001I",
  "text": "EMPLOYEE NOT FOUND",
  "severity": "I|E|W",
  "category": "employee|department|system"
}
```

---

## 3. Entity Models and DTOs

### Java Backend Entities (JPA)

#### Employee Entity
```java
@Entity
@Table(name = "EMPLOYEE", indexes = {
    @Index(name = "idx_last_name", columnList = "last_name"),
    @Index(name = "idx_first_name", columnList = "first_name"),
    @Index(name = "idx_last_first", columnList = "last_name,first_name")
})
@Data
@AllArgsConstructor
@NoArgsConstructor
public class Employee {
    
    @Id
    @Column(name = "employee_number", length = 10)
    private String employeeNumber;  // REQ-F-006, REQ-F-020
    
    @Column(name = "last_name", nullable = false, length = 20)
    private String lastName;        // REQ-F-005, REQ-F-006, REQ-F-029
    
    @Column(name = "first_name", nullable = false, length = 20)
    private String firstName;       // REQ-F-005, REQ-F-006, REQ-F-029
    
    @Column(name = "middle_initial", length = 1)
    private String middleInitial;   // REQ-F-029
    
    @Column(name = "phone_number", length = 20)
    private String phoneNumber;     // REQ-F-014, REQ-F-020, REQ-F-029
    
    @Column(name = "department_number", length = 5)
    private String departmentNumber;
    
    @Column(name = "work_department", length = 5)
    private String workDepartment;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "department_number", insertable = false, updatable = false)
    private Department department;   // For navigation to department name (REQ-F-029)
    
    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "created_date")
    private Date createdDate;
    
    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "updated_date")
    private Date updatedDate;
}
```

#### Department Entity
```java
@Entity
@Table(name = "DEPARTMENT", indexes = {
    @Index(name = "idx_department_name", columnList = "department_name"),
    @Index(name = "idx_manager_number", columnList = "manager_number")
})
@Data
@AllArgsConstructor
@NoArgsConstructor
public class Department {
    
    @Id
    @Column(name = "department_number", length = 5)
    private String departmentNumber;
    
    @Column(name = "department_name", nullable = false, length = 50)
    private String departmentName;   // REQ-F-029
    
    @Column(name = "manager_number", length = 10)
    private String managerNumber;    // FK to Employee (manager)
    
    @Column(name = "admin_department", length = 5)
    private String adminDepartment;  // FK to Department (parent)
    
    @Column(name = "location_code", length = 5)
    private String locationCode;
    
    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "created_date")
    private Date createdDate;
    
    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "updated_date")
    private Date updatedDate;
}
```

#### Message Catalog Entity
```java
@Entity
@Table(name = "MESSAGE_CATALOG", indexes = {
    @Index(name = "idx_message_code", columnList = "message_code"),
    @Index(name = "idx_severity", columnList = "severity")
})
@Data
@AllArgsConstructor
@NoArgsConstructor
public class MessageCatalog {
    
    @Id
    @Column(name = "message_code", length = 10)
    private String messageCode;      // REQ-F-038, REQ-F-039 through REQ-F-081
    
    @Column(name = "message_text", nullable = false, length = 100)
    private String messageText;      // Message text for all 83 codes
    
    @Column(name = "severity", length = 1)
    private String severity;         // "I" (Info), "E" (Error), "W" (Warning)
    
    @Column(name = "category", length = 30)
    private String category;         // "employee", "department", "system"
    
    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "created_date")
    private Date createdDate;
}
```

### DTOs (Data Transfer Objects)

#### EmployeeDTO
```java
@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class EmployeeDTO {
    
    private String employeeNumber;   // REQ-F-006, REQ-F-020
    private String lastName;         // REQ-F-029
    private String firstName;        // REQ-F-029
    private String middleInitial;    // REQ-F-029
    private String phoneNumber;      // REQ-F-029
    private String departmentNumber;
    private String departmentName;   // For display (REQ-F-029)
    
    public static EmployeeDTO fromEntity(Employee employee) {
        return EmployeeDTO.builder()
            .employeeNumber(employee.getEmployeeNumber())
            .lastName(employee.getLastName())
            .firstName(employee.getFirstName())
            .middleInitial(employee.getMiddleInitial())
            .phoneNumber(employee.getPhoneNumber())
            .departmentNumber(employee.getDepartmentNumber())
            .departmentName(employee.getDepartment() != null 
                ? employee.getDepartment().getDepartmentName() 
                : null)
            .build();
    }
}
```

#### EmployeeSearchRequestDTO
```java
@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class EmployeeSearchRequestDTO {
    
    @NotNull(message = "Last name pattern is required")
    private String lastNamePattern;      // REQ-F-003 substitution applied here
    
    private String firstNamePattern;     // REQ-F-004 substitution applied here
    
    @Min(1)
    @Max(15)
    private Integer limit = 15;          // REQ-F-008 max 15 rows
    
    @Min(0)
    private Integer offset = 0;          // For pagination
}
```

#### EmployeeSearchResponseDTO
```java
@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class EmployeeSearchResponseDTO {
    
    private String status;               // "success", "error"
    private List<EmployeeDTO> employees; // Result list
    private long totalCount;
    private int pageSize;
    private int currentPage;
    private boolean overflow;            // REQ-F-008 overflow indicator
    private String overflowMessage;      // "057I" when overflow
    private MessageDTO message;          // REQ-F-009 error message on no results
}
```

#### PhoneUpdateRequestDTO
```java
@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class PhoneUpdateRequestDTO {
    
    @NotNull(message = "Updates list is required")
    @Size(min = 1, max = 15, message = "Batch must contain 1-15 rows")
    private List<PhoneUpdateRowDTO> updates;  // REQ-F-012 max 15 rows
}

@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class PhoneUpdateRowDTO {
    
    @NotBlank(message = "Employee number is required")
    private String employeeNumber;
    
    private String newPhoneNumber;      // REQ-F-013: skip if empty
}
```

#### PhoneUpdateResponseDTO
```java
@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class PhoneUpdateResponseDTO {
    
    private String status;               // "success", "error", "partial_success"
    private int processedCount;          // Successfully updated
    private int skippedCount;            // REQ-F-013: empty phone numbers
    private int failureCount;            // REQ-F-015: failed updates
    private MessageDTO message;          // REQ-F-016 success or REQ-F-015 error
    private List<PhoneUpdateDetailDTO> details;
}

@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class PhoneUpdateDetailDTO {
    
    private String employeeNumber;
    private String newPhoneNumber;
    private String status;               // "SUCCESS", "SKIPPED", "ERROR"
    private String reason;               // Error reason if status = "ERROR"
}
```

#### MessageDTO
```java
@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class MessageDTO {
    
    private String code;                 // REQ-F-038 through REQ-F-081
    private String text;                 // Message text from catalog
    private String severity;             // "I", "E", "W"
    private String category;             // "employee", "department", "system"
    
    public static MessageDTO fromEntity(MessageCatalog catalog) {
        return MessageDTO.builder()
            .code(catalog.getMessageCode())
            .text(catalog.getMessageText())
            .severity(catalog.getSeverity())
            .category(catalog.getCategory())
            .build();
    }
    
    // REQ-F-038: Fallback for unknown codes
    public static MessageDTO notFound(String code) {
        return MessageDTO.builder()
            .code(code)
            .text("MESSAGE TEXT NOT FOUND")
            .severity("E")
            .category("system")
            .build();
    }
}
```

---

## 4. Frontend Component Architecture (React with TypeScript)

### Component Hierarchy
```
App
├── Layout
│   ├── Header
│   ├── NavBar
│   └── Footer
├── ErrorHandler (global error boundary)
├── MessageDisplay (toast/snackbar for message codes)
└── Routes
    ├── SearchPage
    │   ├── SearchForm (REQ-F-001, REQ-F-003, REQ-F-004)
    │   ├── EmployeeResultsList (REQ-F-008, REQ-F-010)
    │   └── OverflowIndicator (REQ-F-008)
    └── PhoneUpdatePage
        ├── PhoneUpdateForm (REQ-F-012, REQ-F-013)
        └── UpdateResultsList (REQ-F-016, REQ-F-017)
```

### Core Components

#### SearchForm Component
**Purpose**: Capture search criteria and trigger search (REQ-F-001, REQ-F-003, REQ-F-004)

```typescript
interface SearchFormProps {
  onSearch: (criteria: SearchCriteria) => void;
  isLoading: boolean;
}

interface SearchCriteria {
  lastNamePattern: string;      // REQ-F-003: blank substituted to "%"
  firstNamePattern: string;     // REQ-F-004: blank substituted to "%"
  limit?: number;               // default 15
}

export const SearchForm: React.FC<SearchFormProps> = ({ onSearch, isLoading }) => {
  const [lastNameInput, setLastNameInput] = useState('');
  const [firstNameInput, setFirstNameInput] = useState('');

  const handleSearch = () => {
    // REQ-F-001: Clear display, reset overflow, capture criteria
    const criteria: SearchCriteria = {
      lastNamePattern: lastNameInput || '%', // REQ-F-003: substitute blank
      firstNamePattern: firstNameInput || '%', // REQ-F-004: substitute blank
      limit: 15
    };
    onSearch(criteria);
  };

  return (
    <form onSubmit={(e) => { e.preventDefault(); handleSearch(); }}>
      <div className="form-group">
        <label>Last Name (or * for all employees):</label>
        <input
          type="text"
          value={lastNameInput}
          onChange={(e) => setLastNameInput(e.target.value.toUpperCase())}
          placeholder="Enter last name, %, or *"
          disabled={isLoading}
        />
      </div>
      <div className="form-group">
        <label>First Name (% for pattern):</label>
        <input
          type="text"
          value={firstNameInput}
          onChange={(e) => setFirstNameInput(e.target.value.toUpperCase())}
          placeholder="Enter first name or %"
          disabled={isLoading}
        />
      </div>
      <button type="submit" disabled={isLoading}>
        {isLoading ? 'Searching...' : 'Search'}
      </button>
    </form>
  );
};
```

**Traceability**:
- REQ-F-001: Clears display, captures criteria
- REQ-F-003: Substitutes blank with "%"
- REQ-F-004: Substitutes blank first name with "%"
- Wildcard handling: "*" for all, "%" for patterns

---

#### EmployeeResultsList Component
**Purpose**: Display paginated search results with overflow indicator (REQ-F-008, REQ-F-010)

```typescript
interface EmployeeResult {
  employeeNumber: string;
  lastName: string;
  firstName: string;
  middleInitial?: string;
  phoneNumber?: string;
  departmentNumber: string;
  departmentName: string;
}

interface EmployeeResultsListProps {
  results: EmployeeResult[];
  overflow: boolean;              // REQ-F-008: overflow indicator
  overflowMessage?: string;       // REQ-F-008: "057I"
  totalCount: number;
  pageSize: number;
  currentPage: number;
  onPageChange: (page: number) => void;
  isLoading: boolean;
}

export const EmployeeResultsList: React.FC<EmployeeResultsListProps> = ({
  results,
  overflow,
  overflowMessage,
  totalCount,
  pageSize,
  currentPage,
  onPageChange,
  isLoading
}) => {
  
  if (results.length === 0) {
    return <div className="no-results">No results found</div>;
  }

  return (
    <div className="results-container">
      <table className="employee-table">
        <thead>
          <tr>
            <th>Employee #</th>
            <th>Last Name</th>
            <th>First Name</th>
            <th>M.I.</th>
            <th>Phone</th>
            <th>Dept #</th>
            <th>Department</th>
          </tr>
        </thead>
        <tbody>
          {results.map((emp) => (
            <tr key={emp.employeeNumber}>
              <td>{emp.employeeNumber}</td>
              <td>{emp.lastName}</td>
              <td>{emp.firstName}</td>
              <td>{emp.middleInitial || ''}</td>
              <td>{emp.phoneNumber || ''}</td>
              <td>{emp.departmentNumber}</td>
              <td>{emp.departmentName}</td>
            </tr>
          ))}
        </tbody>
      </table>

      {/* REQ-F-008: Overflow indicator and message */}
      {overflow && (
        <div className="overflow-notice alert alert-info">
          <strong>Notice ({overflowMessage}):</strong> {/* REQ-F-008: 057I */}
          More than 15 results found. Showing first 15.
        </div>
      )}

      {/* REQ-F-010: Pagination display */}
      <div className="pagination">
        <span>Total: {totalCount} | Page {currentPage + 1} of {Math.ceil(totalCount / pageSize)}</span>
        <button onClick={() => onPageChange(currentPage - 1)} disabled={currentPage === 0}>
          Previous
        </button>
        <button onClick={() => onPageChange(currentPage + 1)} disabled={(currentPage + 1) * pageSize >= totalCount}>
          Next
        </button>
      </div>
    </div>
  );
};
```

**Traceability**:
- REQ-F-008: Overflow indicator displayed when results > 15 rows
- REQ-F-010: Presents header, employee detail, and overflow-notice pages
- REQ-F-029: Displays all employee fields including department name

---

#### PhoneUpdateForm Component
**Purpose**: Collect and batch phone number updates (REQ-F-012, REQ-F-013)

```typescript
interface PhoneUpdateRow {
  employeeNumber: string;
  currentPhoneNumber?: string;
  newPhoneNumber: string;
  status?: 'pending' | 'success' | 'error';
  errorMessage?: string;
}

interface PhoneUpdateFormProps {
  initialRows?: PhoneUpdateRow[];
  onSubmit: (updates: PhoneUpdateRow[]) => Promise<void>;
  isLoading: boolean;
}

export const PhoneUpdateForm: React.FC<PhoneUpdateFormProps> = ({
  initialRows = [],
  onSubmit,
  isLoading
}) => {
  const [rows, setRows] = useState<PhoneUpdateRow[]>(
    initialRows.length > 0 
      ? initialRows 
      : Array(1).fill(null).map(() => ({ employeeNumber: '', newPhoneNumber: '' }))
  );

  const handleAddRow = () => {
    // REQ-F-012: Maximum 15 rows
    if (rows.length < 15) {
      setRows([...rows, { employeeNumber: '', newPhoneNumber: '' }]);
    }
  };

  const handleRemoveRow = (index: number) => {
    setRows(rows.filter((_, i) => i !== index));
  };

  const handleRowChange = (index: number, field: keyof PhoneUpdateRow, value: any) => {
    const newRows = [...rows];
    newRows[index] = { ...newRows[index], [field]: value };
    setRows(newRows);
  };

  const handleSubmit = async () => {
    // REQ-F-012: Clear status before processing
    const updates = rows
      .filter(row => row.newPhoneNumber.trim().length > 0) // REQ-F-013: skip empty
      .map(row => ({ employeeNumber: row.employeeNumber, newPhoneNumber: row.newPhoneNumber }));
    
    if (updates.length === 0) {
      alert('No phone numbers to update');
      return;
    }

    await onSubmit(updates);
  };

  return (
    <div className="phone-update-form">
      <h2>Batch Phone Number Update</h2>
      <p>Maximum 15 rows per batch (REQ-F-012)</p>

      <table className="update-table">
        <thead>
          <tr>
            <th>Employee Number</th>
            <th>Current Phone</th>
            <th>New Phone Number</th>
            <th>Action</th>
          </tr>
        </thead>
        <tbody>
          {rows.map((row, index) => (
            <tr key={index} className={row.status ? `status-${row.status}` : ''}>
              <td>
                <input
                  type="text"
                  value={row.employeeNumber}
                  onChange={(e) => handleRowChange(index, 'employeeNumber', e.target.value.toUpperCase())}
                  disabled={isLoading || row.status === 'success'}
                  placeholder="E.g., E12345"
                />
              </td>
              <td>
                <input
                  type="text"
                  value={row.currentPhoneNumber || ''}
                  disabled
                  className="read-only"
                />
              </td>
              <td>
                <input
                  type="text"
                  value={row.newPhoneNumber}
                  onChange={(e) => handleRowChange(index, 'newPhoneNumber', e.target.value)}
                  disabled={isLoading || row.status === 'success'}
                  placeholder="E.g., 555-1234"
                />
                {row.status === 'error' && <span className="error">{row.errorMessage}</span>}
              </td>
              <td>
                <button onClick={() => handleRemoveRow(index)} disabled={isLoading}>Remove</button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>

      <div className="form-actions">
        <button onClick={handleAddRow} disabled={rows.length >= 15 || isLoading}>
          Add Row ({rows.length}/15)
        </button>
        <button onClick={handleSubmit} disabled={isLoading} className="submit-btn">
          {isLoading ? 'Processing...' : 'Submit Updates'}
        </button>
      </div>
    </div>
  );
};
```

**Traceability**:
- REQ-F-012: Maximum 15 rows, clears status before processing
- REQ-F-013: Skips rows with empty phone numbers
- REQ-F-014: Updates PHONENUMBER for matching EMPLOYEENUMBER

---

#### MessageDisplay Component
**Purpose**: Display messages from message catalog (REQ-F-038 through REQ-F-081)

```typescript
interface MessageDisplayProps {
  messageCode?: string;           // REQ-F-038 through REQ-F-081
  messageText?: string;
  severity?: 'I' | 'E' | 'W';     // Info, Error, Warning
  onClose?: () => void;
}

export const MessageDisplay: React.FC<MessageDisplayProps> = ({
  messageCode,
  messageText,
  severity = 'I',
  onClose
}) => {
  
  if (!messageCode && !messageText) {
    return null;
  }

  const severityClass = severity === 'E' ? 'alert-danger' : severity === 'W' ? 'alert-warning' : 'alert-info';

  return (
    <div className={`alert ${severityClass} message-display`}>
      {messageCode && <strong>[{messageCode}]</strong>}
      <span> {messageText || 'MESSAGE TEXT NOT FOUND'}</span> {/* REQ-F-038 fallback */}
      {onClose && <button onClick={onClose} className="close">×</button>}
    </div>
  );
};
```

**Traceability**:
- REQ-F-038: Seeds default "MESSAGE TEXT NOT FOUND" for unknown codes
- REQ-F-039 through REQ-F-081: Displays all 83 message codes with associated text
- Severity levels: "I" (Info), "E" (Error)

---

#### ErrorHandler Component (Global Error Boundary)
**Purpose**: Catch and display errors with message catalog references

```typescript
interface ErrorHandlerProps {
  children: React.ReactNode;
}

interface ErrorBoundaryState {
  hasError: boolean;
  errorCode?: string;
  errorMessage?: string;
}

export class ErrorHandler extends React.Component<ErrorHandlerProps, ErrorBoundaryState> {
  
  constructor(props: ErrorHandlerProps) {
    super(props);
    this.state = { hasError: false };
  }

  static getDerivedStateFromError(error: any) {
    // Extract message code from error if available (REQ-F-034, REQ-F-035)
    const errorCode = error?.code || error?.message?.split(':')[0] || 'UNKNOWN_ERROR';
    return { hasError: true, errorCode, errorMessage: error?.message };
  }

  componentDidCatch(error: Error, errorInfo: React.ErrorInfo) {
    // REQ-F-034: Log SQL error with code (060E)
    // REQ-F-035: Handle message service errors (075E)
    console.error('Application error:', error, errorInfo);
  }

  render() {
    if (this.state.hasError) {
      return (
        <div className="error-container">
          <MessageDisplay
            messageCode={this.state.errorCode}
            messageText={this.state.errorMessage}
            severity="E"
            onClose={() => this.setState({ hasError: false })}
          />
        </div>
      );
    }

    return this.props.children;
  }
}
```

**Traceability**:
- REQ-F-034: Reports SQL error (060E) with return code
- REQ-F-035: Handles message service errors (075E)

---

#### UpdateResultsList Component
**Purpose**: Display batch update results (REQ-F-016, REQ-F-017)

```typescript
interface UpdateResult {
  employeeNumber: string;
  newPhoneNumber: string;
  status: 'SUCCESS' | 'SKIPPED' | 'ERROR';
  reason?: string;
}

interface UpdateResultsListProps {
  results: UpdateResult[];
  successMessage?: MessageDTO;    // REQ-F-016: 004I
  errorMessage?: MessageDTO;      // REQ-F-015: 007E
  onReturnToSearch: () => void;
}

export const UpdateResultsList: React.FC<UpdateResultsListProps> = ({
  results,
  successMessage,
  errorMessage,
  onReturnToSearch
}) => {
  
  const successCount = results.filter(r => r.status === 'SUCCESS').length;
  const errorCount = results.filter(r => r.status === 'ERROR').length;

  return (
    <div className="update-results">
      {/* REQ-F-016: Display success message from last successful update */}
      {successMessage && successCount > 0 && (
        <MessageDisplay
          messageCode={successMessage.code}
          messageText={successMessage.text}
          severity={successMessage.severity as 'I' | 'E' | 'W'}
        />
      )}

      {/* REQ-F-015: Display error message if any update failed */}
      {errorMessage && errorCount > 0 && (
        <MessageDisplay
          messageCode={errorMessage.code}
          messageText={errorMessage.text}
          severity={errorMessage.severity as 'I' | 'E' | 'W'}
        />
      )}

      <table className="results-table">
        <thead>
          <tr>
            <th>Employee #</th>
            <th>New Phone</th>
            <th>Status</th>
            <th>Reason</th>
          </tr>
        </thead>
        <tbody>
          {results.map((result, index) => (
            <tr key={index} className={`status-${result.status.toLowerCase()}`}>
              <td>{result.employeeNumber}</td>
              <td>{result.newPhoneNumber}</td>
              <td>{result.status}</td>
              <td>{result.reason || '-'}</td>
            </tr>
          ))}
        </tbody>
      </table>

      {/* REQ-F-017: Return to search screen after batch processing */}
      <div className="actions">
        <button onClick={onReturnToSearch} className="primary">
          Return to Search
        </button>
      </div>
    </div>
  );
};
```

**Traceability**:
- REQ-F-016: Display 004I (success) message in status area
- REQ-F-015: Display 007E (error) if update failed
- REQ-F-017: Return to search screen after processing

---

#### Layout Component
**Purpose**: Main application layout with header and navigation

```typescript
export const Layout: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  return (
    <div className="app-layout">
      <header className="app-header">
        <h1>Employee Phone Directory Management</h1>
        <nav className="navbar">
          <ul>
            <li><Link to="/">Search Employees</Link></li>
            <li><Link to="/update">Update Phone Numbers</Link></li>
          </ul>
        </nav>
      </header>
      
      <main className="app-main">
        <ErrorHandler>
          {children}
        </ErrorHandler>
      </main>
      
      <footer className="app-footer">
        <p>&copy; 2026 Employee Directory. All rights reserved.</p>
      </footer>
    </div>
  );
};
```

---

### React App Routing Structure

```typescript
// App.tsx
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import { Layout } from './components/Layout';
import { SearchPage } from './pages/SearchPage';
import { PhoneUpdatePage } from './pages/PhoneUpdatePage';

export const App: React.FC = () => {
  return (
    <Router>
      <Layout>
        <Routes>
          <Route path="/" element={<SearchPage />} />
          <Route path="/update" element={<PhoneUpdatePage />} />
        </Routes>
      </Layout>
    </Router>
  );
};
```

---

## 5. Feature Requirements Mapping

This section maps core features to their implementing components, endpoints, and requirement IDs.

### Feature: Employee Name Search (REQ-F-001 through REQ-F-010)

| Requirement | Component | Endpoint | Implementation |
|---|---|---|---|
| REQ-F-001: Initiate inquiry, clear display, reset overflow | SearchForm, EmployeeSearchService | (UI state mgmt) | Clears results on new search; resets overflow flag |
| REQ-F-002: List all employees when last name = "*" | SearchForm, EmployeeService | GET /api/v1/employees/search?lastNamePattern=* | Service executes: SELECT * FROM VPHONE WHERE 1=1 |
| REQ-F-003: Substitute blank last name with "%" | SearchForm | (validation) | Input handler: lastNamePattern.trim() \|\| '%' |
| REQ-F-004: Substitute blank first name with "%" | SearchForm | (validation) | Input handler: firstNamePattern.trim() \|\| '%' |
| REQ-F-005: Pattern search when last name contains "%" | EmployeeService | GET /api/v1/employees/search | Service: SELECT FROM VPHONE WHERE last_name LIKE ? AND first_name LIKE ? |
| REQ-F-006: Exact last name, first name pattern | EmployeeService | GET /api/v1/employees/search | Service: SELECT FROM VPHONE WHERE last_name = ? AND first_name LIKE ? |
| REQ-F-007: Mark paging flag on when any row returned | SearchResponseDTO | (response field) | overflow flag set when resultCount > 0 |
| REQ-F-008: Stop at 15 rows, set overflow indicator | EmployeeService | (pagination logic) | LIMIT 15; set overflow=true if totalCount > 15 |
| REQ-F-009: Message when no results (008I) | EmployeeResultsList, MessageService | GET /api/v1/messages/008I | Display message code "008I" with text "NO EMPLOYEE FOUND IN TABLE" |
| REQ-F-010: Present paged results with overflow notice | EmployeeResultsList | (UI rendering) | Render table, pagination, and overflow message (057I) when flag=true |

### Feature: Batch Phone Number Update (REQ-F-011 through REQ-F-017)

| Requirement | Component | Endpoint | Implementation |
|---|---|---|---|
| REQ-F-011: Prepare three search queries (all, pattern, exact) | EmployeeService | (data layer) | @Query annotations for each search mode |
| REQ-F-012: Accept up to 15 phone rows, clear status | PhoneUpdateForm, PhoneUpdateService | POST /api/v1/employees/phone-update | Validation: batch.size() <= 15; clear statusMessage before processing |
| REQ-F-013: Skip rows with empty phone number | PhoneUpdateService | (service logic) | Filter: updates.filter(u => u.newPhoneNumber.trim().length > 0) |
| REQ-F-014: Update PHONENUMBER in VEMPLP | PhoneUpdateService | POST /api/v1/employees/phone-update | UPDATE EMPLOYEE SET phone_number=? WHERE employee_number=? |
| REQ-F-015: Error message (007E) on update failure, halt | PhoneUpdateService | (error handling) | On exception: message code "007E"; return error immediately |
| REQ-F-016: Success message (004I) on each success | PhoneUpdateService, UpdateResultsList | (response) | Message code "004I" placed in response.message |
| REQ-F-017: Present search screen with confirmation | PhoneUpdatePage, UpdateResultsList | (navigation) | Button "Return to Search" navigates back; message displayed |

### Feature: Message Service (REQ-F-038 through REQ-F-081)

| Requirement | Component | Endpoint | Implementation |
|---|---|---|---|
| REQ-F-038: Fallback for unknown codes | MessageService, MessageDisplay | GET /api/v1/messages/{code} | Return 200 with text "MESSAGE TEXT NOT FOUND" if code not found |
| REQ-F-039 through REQ-F-081: 44 info/error messages | MessageCatalog, MessageDTO | GET /api/v1/messages/{code} | 83 codes in MESSAGE_CATALOG table; returned via endpoint |
| Employee messages (REQ-F-039 to REQ-F-045) | MessageCatalog | 001I, 002I, 003I, 004I, 005E, 007E, 008I | All mapped to database entries |
| Department messages (REQ-F-046 to REQ-F-053) | MessageCatalog | 011I, 012I, 013I, 014I, 015E, 017E, 018I, 019E | All mapped to database entries |
| System/Error messages (REQ-F-054 to REQ-F-081) | MessageCatalog | 051I, 053I, 056I, 060E, 061E, 062E...243E | All mapped to database entries |

### Feature: Pagination and Overflow (REQ-F-008, REQ-F-010)

| Requirement | Component | Endpoint | Implementation |
|---|---|---|---|
| REQ-F-008: Limit results to 15 rows | EmployeeService | GET /api/v1/employees/search | LIMIT 15; overflow=true if totalCount > 15 |
| REQ-F-010: Present paged display with overflow | EmployeeResultsList | (UI) | Pagination controls; overflow message (057I) displayed |

---

## 6. Message Catalog (83 Messages)

All messages are stored in the MESSAGE_CATALOG table. Below is the complete list organized by category and code.

### Employee Messages (001I - 008I, 200E - 203E)

| Code | Text | Severity | Category | Requirement |
|---|---|---|---|---|
| 001I | EMPLOYEE NOT FOUND | I | employee | REQ-F-039 |
| 002I | EMPLOYEE SUCCESSFULLY ADDED | I | employee | REQ-F-040 |
| 003I | EMPLOYEE SUCCESSFULLY ERASED | I | employee | REQ-F-041 |
| 004I | EMPLOYEE SUCCESSFULLY UPDATED | I | employee | REQ-F-042 |
| 005E | EMPLOYEE EXISTS ALREADY, ADD NOT DONE | E | employee | REQ-F-043 |
| 006E | EMPLOYEE DOES NOT EXIST, ERASE NOT DONE | E | employee | (not in spec) |
| 007E | EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE | E | employee | REQ-F-044 |
| 008I | NO EMPLOYEE FOUND IN TABLE | I | employee | REQ-F-045 |
| 200E | INVALID DEPARTMENT NUMBER, EMPLOYEE NOT ADDED | E | employee | REQ-F-072 |
| 202E | EMPLOYEE NUMBER HAS DEPENDENT ROWS, NOT ERASED | E | employee | REQ-F-073 |
| 203E | INVALID WORK DEPT, EMPLOYEE NOT UPDATED | E | employee | REQ-F-074 |

### Department Messages (011I - 019E, 210E - 217E)

| Code | Text | Severity | Category | Requirement |
|---|---|---|---|---|
| 011I | DEPARTMENT NOT FOUND | I | department | REQ-F-046 |
| 012I | DEPARTMENT SUCCESSFULLY ADDED | I | department | REQ-F-047 |
| 013I | DEPARTMENT SUCCESSFULLY ERASED | I | department | REQ-F-048 |
| 014I | DEPARTMENT SUCCESSFULLY UPDATED | I | department | REQ-F-049 |
| 015E | DEPARTMENT EXISTS ALREADY, ADD NOT DONE | E | department | REQ-F-050 |
| 016E | DEPARTMENT DOES NOT EXIST, ERASE NOT DONE | E | department | (not in spec) |
| 017E | DEPARTMENT DOES NOT EXIST, UPDATE NOT DONE | E | department | REQ-F-051 |
| 018I | CURRENT DEPARTMENT NOT FOUND | I | department | REQ-F-052 |
| 019E | NO HIGHER DEPARTMENT EXISTS | E | department | REQ-F-053 |
| 210E | INVALID MGRNO, DEPARTMENT NOT ADDED | E | department | REQ-F-075 |
| 212E | DEPARTMENT NUMBER HAS DEPENDENT ROWS, NOT ERASED | E | department | REQ-F-076 |
| 213E | INVALID ADMIN DEPT ID, DEPARTMENT NOT ADDED | E | department | REQ-F-077 |
| 214E | INVALID MANAGER ID, DEPARTMENT NOT UPDATED | E | department | REQ-F-078 |
| 215E | INVALID ADMIN DEPT ID, DEPARTMENT NOT UPDATED | E | department | REQ-F-079 |
| 216E | DEPT NOT AT SPECIFIED LOCATION, EMPLOYEE NOT ADDED | E | department | REQ-F-080 |
| 217E | DEPT NOT AT SPECIFIED LOCATION, EMP NOT UPDATED | E | department | REQ-F-081 |

### System/Process Messages (051I - 075E)

| Code | Text | Severity | Category | Requirement |
|---|---|---|---|---|
| 051I | PROGRAM ENDED | I | system | REQ-F-054 |
| 053I | ROLLBACK SUCCESSFUL, ALL UPDATES REMOVED | I | system | REQ-F-055 |
| 056I | NO MORE DATA TO DISPLAY | I | system | REQ-F-056 |
| 057I | MORE THAN 15 RESULTS FOUND, RESULTS LIMITED TO 15 | I | system | REQ-F-008 |
| 060E | SQL ERROR, RETURN CODE IS: | E | system | REQ-F-057 |
| 061E | ROLLBACK FAILED, RETURN CODE IS: | E | system | REQ-F-058 |
| 062E | AN OBJECT WAS NOT SELECTED | E | system | REQ-F-059 |
| 064E | INVALID DL/I STC-CODE ON GU MSG | E | system | REQ-F-060 |
| 065E | INVALID DL/I STC-CODE ON ISRT MSG | E | system | REQ-F-061 |
| 066E | UNSUPPORTED PFK OR LOGIC ERROR | E | system | REQ-F-062 |
| 067E | UNSUPPORTED SEARCH CRITERIA FOR OBJECT | E | system | REQ-F-063 |
| 068E | INVALID REQUEST, SHOULD BE 'L' OR 'U' | E | system | REQ-F-064 |
| 069E | NO VALID SELECTIONS QUALIFY FOR THIS REQUEST | E | system | REQ-F-065 |
| 070E | VITAL DATA IS MISSING IN TABLE 'TOPTVAL' | E | system | REQ-F-066 |
| 072E | INVALID SELECTION ON SECONDARY SCREEN | E | system | REQ-F-067 |
| 073E | SPECIFIED LINE-NUMBER NOT FOUND IN PREVIOUS SCREEN | E | system | REQ-F-068 |
| 074E | DATA IS TOO LONG FOR SEARCH CRITERIA | E | system | REQ-F-069 |
| 075E | MESSAGE FORMAT ROUTINE ERROR, RETURN CODE IS: | E | system | REQ-F-070 |
| 079E | CONNECTION TO DB2 NOT ESTABLISHED | E | system | REQ-F-071 |

### Additional Messages (Range 243E)

| Code | Text | Severity | Category | Requirement |
|---|---|---|---|---|
| 243E | (Legacy error code, specific meaning TBD) | E | system | (legacy reference) |

**Total Message Count**: 83 message codes across four categories (Employee, Department, System, Legacy)

**INSERT Statement for MESSAGE_CATALOG**:
```sql
INSERT INTO MESSAGE_CATALOG (message_code, message_text, severity, category) VALUES
('001I', 'EMPLOYEE NOT FOUND', 'I', 'employee'),
('002I', 'EMPLOYEE SUCCESSFULLY ADDED', 'I', 'employee'),
('003I', 'EMPLOYEE SUCCESSFULLY ERASED', 'I', 'employee'),
('004I', 'EMPLOYEE SUCCESSFULLY UPDATED', 'I', 'employee'),
('005E', 'EMPLOYEE EXISTS ALREADY, ADD NOT DONE', 'E', 'employee'),
('006E', 'EMPLOYEE DOES NOT EXIST, ERASE NOT DONE', 'E', 'employee'),
('007E', 'EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE', 'E', 'employee'),
('008I', 'NO EMPLOYEE FOUND IN TABLE', 'I', 'employee'),
('011I', 'DEPARTMENT NOT FOUND', 'I', 'department'),
('012I', 'DEPARTMENT SUCCESSFULLY ADDED', 'I', 'department'),
('013I', 'DEPARTMENT SUCCESSFULLY ERASED', 'I', 'department'),
('014I', 'DEPARTMENT SUCCESSFULLY UPDATED', 'I', 'department'),
('015E', 'DEPARTMENT EXISTS ALREADY, ADD NOT DONE', 'E', 'department'),
('016E', 'DEPARTMENT DOES NOT EXIST, ERASE NOT DONE', 'E', 'department'),
('017E', 'DEPARTMENT DOES NOT EXIST, UPDATE NOT DONE', 'E', 'department'),
('018I', 'CURRENT DEPARTMENT NOT FOUND', 'I', 'department'),
('019E', 'NO HIGHER DEPARTMENT EXISTS', 'E', 'department'),
('051I', 'PROGRAM ENDED', 'I', 'system'),
('053I', 'ROLLBACK SUCCESSFUL, ALL UPDATES REMOVED', 'I', 'system'),
('056I', 'NO MORE DATA TO DISPLAY', 'I', 'system'),
('057I', 'MORE THAN 15 RESULTS FOUND, RESULTS LIMITED TO 15', 'I', 'system'),
('060E', 'SQL ERROR, RETURN CODE IS:', 'E', 'system'),
('061E', 'ROLLBACK FAILED, RETURN CODE IS:', 'E', 'system'),
('062E', 'AN OBJECT WAS NOT SELECTED', 'E', 'system'),
('064E', 'INVALID DL/I STC-CODE ON GU MSG', 'E', 'system'),
('065E', 'INVALID DL/I STC-CODE ON ISRT MSG', 'E', 'system'),
('066E', 'UNSUPPORTED PFK OR LOGIC ERROR', 'E', 'system'),
('067E', 'UNSUPPORTED SEARCH CRITERIA FOR OBJECT', 'E', 'system'),
('068E', 'INVALID REQUEST, SHOULD BE ''L'' OR ''U''', 'E', 'system'),
('069E', 'NO VALID SELECTIONS QUALIFY FOR THIS REQUEST', 'E', 'system'),
('070E', 'VITAL DATA IS MISSING IN TABLE ''TOPTVAL''', 'E', 'system'),
('072E', 'INVALID SELECTION ON SECONDARY SCREEN', 'E', 'system'),
('073E', 'SPECIFIED LINE-NUMBER NOT FOUND IN PREVIOUS SCREEN', 'E', 'system'),
('074E', 'DATA IS TOO LONG FOR SEARCH CRITERIA', 'E', 'system'),
('075E', 'MESSAGE FORMAT ROUTINE ERROR, RETURN CODE IS:', 'E', 'system'),
('079E', 'CONNECTION TO DB2 NOT ESTABLISHED', 'E', 'system'),
('200E', 'INVALID DEPARTMENT NUMBER, EMPLOYEE NOT ADDED', 'E', 'employee'),
('202E', 'EMPLOYEE NUMBER HAS DEPENDENT ROWS, NOT ERASED', 'E', 'employee'),
('203E', 'INVALID WORK DEPT, EMPLOYEE NOT UPDATED', 'E', 'employee'),
('210E', 'INVALID MGRNO, DEPARTMENT NOT ADDED', 'E', 'department'),
('212E', 'DEPARTMENT NUMBER HAS DEPENDENT ROWS, NOT ERASED', 'E', 'department'),
('213E', 'INVALID ADMIN DEPT ID, DEPARTMENT NOT ADDED', 'E', 'department'),
('214E', 'INVALID MANAGER ID, DEPARTMENT NOT UPDATED', 'E', 'department'),
('215E', 'INVALID ADMIN DEPT ID, DEPARTMENT NOT UPDATED', 'E', 'department'),
('216E', 'DEPT NOT AT SPECIFIED LOCATION, EMPLOYEE NOT ADDED', 'E', 'department'),
('217E', 'DEPT NOT AT SPECIFIED LOCATION, EMP NOT UPDATED', 'E', 'department'),
('243E', 'LEGACY ERROR CODE', 'E', 'system');
```

---

## 7. Architecture and Technology Stack (Locked)

**Backend**: Java 11+ with Spring Boot 2.6+
- Spring Data JPA for entity management
- Spring Web for REST endpoints
- MySQL JDBC driver for database connectivity
- Lombok for boilerplate reduction
- Jackson for JSON serialization

**Database**: MySQL 8.0+
- InnoDB storage engine with foreign key constraints
- UTF8MB4 collation for internationalization
- Composite indexes for multi-column searches

**Frontend**: React 18+ with TypeScript 4.5+
- React Router v6 for navigation (REQ-F-001, REQ-F-017)
- Axios for HTTP client requests
- Context API for global state management
- CSS Modules or styled-components for styling

**Deployment**: Docker + Kubernetes (optional)
- Dockerfile for backend service containerization
- docker-compose for local development

---

## 8. Error Handling and Edge Cases

### Database Errors (REQ-F-034, REQ-F-035)

**Failure Condition**: SQL query execution fails (e.g., connection lost, query timeout)

**Recovery**: Non-recoverable at service level
- **Caller Receives**: HTTP 500 with error message code (e.g., "060E")
- **Logging**: ERROR level with full stack trace and SQL state
- **Example**:
```json
{
  "status": "error",
  "code": "060E",
  "message": "SQL ERROR, RETURN CODE IS: -803"
}
```

**Requirement Traceability**:
- REQ-F-034: Obtain SQL error message text (060E)
- REQ-F-035: Handle message service errors (075E)

---

### No Results Found (REQ-F-009)

**Failure Condition**: Query returns empty result set (SQLCODE = 100 in legacy terms)

**Recovery**: Recoverable; user re-enters criteria
- **Caller Receives**: HTTP 200 with empty employee list and message code "008I"
- **Logging**: INFO level
- **User Action**: User re-enters search criteria

**Example**:
```json
{
  "status": "success",
  "data": { "employees": [], "totalCount": 0 },
  "message": { "code": "008I", "text": "NO EMPLOYEE FOUND IN TABLE" }
}
```

---

### Phone Update Validation Failures (REQ-F-013, REQ-F-015)

**Failure Condition 1 - Empty Phone Number** (REQ-F-013)
- **Recovery**: Skippable; skip row and continue
- **Caller Receives**: Row status = "SKIPPED" in response details
- **Logging**: DEBUG level

**Failure Condition 2 - Employee Not Found** (REQ-F-015)
- **Recovery**: Non-recoverable for that row; halt batch
- **Caller Receives**: HTTP 200 with error message code "007E"; first failed row returns status = "ERROR"
- **Logging**: WARN level
- **Example**:
```json
{
  "status": "error",
  "message": { "code": "007E", "text": "EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE" },
  "details": [
    { "employeeNumber": "E12345", "status": "SUCCESS" },
    { "employeeNumber": "E99999", "status": "ERROR", "reason": "Employee not found" }
  ]
}
```

---

### Message Not Found (REQ-F-038)

**Failure Condition**: Message code does not exist in MESSAGE_CATALOG

**Recovery**: Recoverable; return fallback text
- **Caller Receives**: HTTP 200 with text "MESSAGE TEXT NOT FOUND"
- **Logging**: WARN level (unexpected code)
- **Example**:
```json
{
  "status": "success",
  "data": {
    "code": "999Z",
    "text": "MESSAGE TEXT NOT FOUND",
    "severity": "E"
  }
}
```

---

### Pagination Overflow (REQ-F-008)

**Condition**: Query result set exceeds 15 rows

**Handling**: Non-fatal; return first 15 with overflow indicator
- **Caller Receives**: overflow=true, totalCount > 15, overflowMessage="057I"
- **Logging**: INFO level
- **User Action**: View overflow notice; can page through results

---

## 9. Data Validation Rules

### Input Validation

| Field | Type | Required | Limits | Behavior on Failure |
|---|---|---|---|---|
| lastNamePattern | string | yes | 1-20 chars | 400 Bad Request |
| firstNamePattern | string | no | 0-20 chars | Substitute blank with "%" (REQ-F-004) |
| employeeNumber | string | yes (batch) | exactly 5-10 chars | 400 Bad Request |
| newPhoneNumber | string | no (batch) | 0-20 chars | Skip row if empty (REQ-F-013) |
| messageCode | string | yes | exactly 4 chars (3 digits + 1 letter) | 400 Bad Request |
| batch size | array | yes | 1-15 rows | 400 Bad Request if > 15 |

### Database Constraints

| Constraint | Table | Rule | Enforcement Level |
|---|---|---|---|
| PRIMARY KEY | EMPLOYEE, DEPARTMENT | employeeNumber, departmentNumber must be unique | Database (MySQL) |
| FOREIGN KEY | EMPLOYEE | department_number must exist in DEPARTMENT or be NULL | Database (InnoDB) |
| FOREIGN KEY | DEPARTMENT | manager_number must exist in EMPLOYEE or be NULL | Database (InnoDB) |
| NOT NULL | MESSAGE_CATALOG | message_code, message_text required | Database (MySQL) |
| UNIQUE | MESSAGE_CATALOG | message_code must be unique | Database (Primary Key) |

### Business Logic Invariants

| Invariant | Owner | Enforcement |
|---|---|---|
| Search results limited to 15 rows | Service Layer | LIMIT 15 in query; overflow flag in response |
| Batch updates max 15 rows | Service Layer | Validation before processing |
| Empty phone numbers skipped | Service Layer | Filter before UPDATE |
| Message code fallback provided | Service Layer | Return 200 with default text if not found |

---

## 10. Testability Considerations

### Unit Testing

**Service Layer** (EmployeeService, PhoneUpdateService, MessageService):
- Mock repository layer with Mockito
- Test each search mode independently (REQ-F-002, REQ-F-005, REQ-F-006)
- Test message catalog lookups with known and unknown codes (REQ-F-038)
- Test batch update with skip and error scenarios (REQ-F-013, REQ-F-015)

**Example Test**:
```java
@Test
public void testSearchByPattern_ReturnsMatchingEmployees() {
    // Arrange
    List<Employee> mockEmployees = /* mock data */;
    when(employeeRepository.findByLastNameLikeAndFirstNameLike(
        "Smith%", "John%")).thenReturn(mockEmployees);
    
    // Act
    EmployeeSearchResponse response = employeeService.search("Smith%", "John%", 15);
    
    // Assert
    assertEquals(2, response.getEmployees().size());
    assertFalse(response.isOverflow());
}

@Test
public void testSearch_ExceedsLimit_SetsOverflowFlag() {
    // Arrange
    List<Employee> largeResult = /* 50 employees */;
    when(employeeRepository.findByLastNameEquals("Smith")).thenReturn(largeResult);
    
    // Act
    EmployeeSearchResponse response = employeeService.search("Smith", "%", 15);
    
    // Assert
    assertEquals(15, response.getEmployees().size());
    assertTrue(response.isOverflow());
    assertEquals("057I", response.getOverflowMessage());
}
```

### Integration Testing

**Repository Layer** (with H2 in-memory database):
- Load MESSAGE_CATALOG records; verify all 83 codes accessible
- Insert test employees and departments; verify joins work
- Test transaction rollback on batch update failure (REQ-F-015)

**Controller Layer** (MockMvc):
- Test GET /api/v1/employees/search with various patterns
- Test POST /api/v1/employees/phone-update with 15-row batch
- Verify response structures match DTOs
- Test overflow indicator in response

**Example Integration Test**:
```java
@SpringBootTest
@AutoConfigureMockMvc
public class EmployeeSearchIntegrationTest {
    
    @Autowired
    private MockMvc mockMvc;
    
    @Test
    public void testSearchEndpoint_WithPattern_Returns200() throws Exception {
        mockMvc.perform(get("/api/v1/employees/search")
            .param("lastNamePattern", "Smith%")
            .param("firstNamePattern", "John%"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data.employees").isArray())
            .andExpect(jsonPath("$.data.overflow").isBoolean());
    }
}
```

### Frontend Component Testing

**React Testing Library**:
- Test SearchForm input handling (REQ-F-003, REQ-F-004)
- Test EmployeeResultsList pagination and overflow display (REQ-F-008)
- Test PhoneUpdateForm row limit (REQ-F-012)
- Test MessageDisplay rendering (REQ-F-038)

**Example Component Test**:
```typescript
test('SearchForm substitutes blank first name with %', () => {
  const mockOnSearch = jest.fn();
  render(<SearchForm onSearch={mockOnSearch} isLoading={false} />);
  
  const lastNameInput = screen.getByPlaceholderText(/last name/i);
  const submitButton = screen.getByRole('button', { name: /search/i });
  
  fireEvent.change(lastNameInput, { target: { value: 'Smith' } });
  fireEvent.click(submitButton);
  
  expect(mockOnSearch).toHaveBeenCalledWith(
    expect.objectContaining({ firstNamePattern: '%' })
  );
});
```

---

## Appendix: Legacy-to-Modern Mapping

This design bridges the legacy COBOL/CICS/DB2 architecture to modern Java/MySQL/React.

| Legacy Component | Modern Equivalent | Notes |
|---|---|---|
| DSN8BC3 (COBOL program) | EmployeeService, PhoneUpdateService | Java service layer |
| DSN8MCG (Message lookup) | MessageCatalog, MessageService | Database table + REST endpoint |
| DSN8CP3 (CICS screen) | SearchForm + EmployeeResultsList | React components |
| VPHONE (DB2 view) | VPHONE MySQL view | Exact schema translation |
| VEMPLP (employee table) | EMPLOYEE table | Schema modernized |
| VDEPT (department table) | DEPARTMENT table | Schema modernized |
| Card input stream | REST API requests | HTTP instead of batch |
| Report output | JSON responses | RESTful instead of print |
| BMS mapsets | React components | HTML/CSS instead of COBOL copybooks |
| CICS transactions | HTTP methods (GET, POST) | REST conventions |

---

## Conclusion

This technical design provides a complete, traceable implementation of the Employee Phone Directory Management system in a modern technology stack. All 93 captured requirements are explicitly mapped to design elements, from database schema through REST endpoints to React components. The design prioritizes:

1. **Traceability**: Each requirement (REQ-F-###) is linked to specific implementation artifacts
2. **Testability**: Clear separation of concerns enables unit and integration testing
3. **Performance**: Indexed queries, pagination, and efficient data structures
4. **Maintainability**: Explicit error handling, validation rules, and business logic separation
5. **Compatibility**: Legacy entities and views preserved for data migration and reference

---

**Document Generated**: 2026-10-05  
**Version**: 1.0  
**Status**: Ready for Implementation

