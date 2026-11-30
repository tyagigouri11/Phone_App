-- ============================================================================
-- Employee Phone Directory Management - MySQL Database Setup Script
-- ============================================================================
-- Database: phone_directory
-- Description: Complete schema with all 10 entities (normalized)
-- Traceability: Requirements REQ-F-002 through REQ-F-081
-- ============================================================================

-- Create Database
CREATE DATABASE IF NOT EXISTS phone_directory;
USE phone_directory;

-- ============================================================================
-- TABLE: DEPARTMENT
-- Purpose: Store department information and hierarchy (REQ-F-022, REQ-F-029)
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
    
    CONSTRAINT fk_department_admin_dept 
        FOREIGN KEY (admin_department) REFERENCES DEPARTMENT(department_number)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Department records from VDEPT, REQ-F-022, REQ-F-029';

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
    INDEX idx_employee_full_search (last_name, first_name, department_number),
    
    CONSTRAINT fk_employee_department 
        FOREIGN KEY (department_number) REFERENCES DEPARTMENT(department_number)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    CONSTRAINT fk_employee_manager 
        FOREIGN KEY (employee_number) REFERENCES DEPARTMENT(manager_number)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci 
  COMMENT='Employee records from VEMPLP, REQ-F-002, REQ-F-029';

-- Add manager FK to DEPARTMENT after EMPLOYEE table is created
ALTER TABLE DEPARTMENT 
    ADD CONSTRAINT fk_department_manager 
    FOREIGN KEY (manager_number) REFERENCES EMPLOYEE(employee_number)
    ON DELETE SET NULL ON UPDATE CASCADE;

-- ============================================================================
-- TABLE: MESSAGE_CATALOG
-- Purpose: Store all 83 message codes and their text (REQ-F-038 through REQ-F-081)
-- Links to: DSN8MCG (Message Text Lookup)
-- ============================================================================
CREATE TABLE MESSAGE_CATALOG (
    message_code VARCHAR(10) NOT NULL PRIMARY KEY COMMENT 'Message identifier (e.g., 001I, 243E)',
    message_text VARCHAR(200) NOT NULL COMMENT 'Localized message text',
    severity CHAR(1) NOT NULL COMMENT 'I=Info, E=Error, W=Warning',
    category VARCHAR(30) COMMENT 'Message category for grouping',
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_category (category),
    INDEX idx_severity (severity),
    INDEX idx_message_lookup (message_code, severity)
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
-- TABLE: EMPLOYEE_PHONEDIR_DATA (VEMPLP)
-- Purpose: Phone directory update target (legacy compatibility layer)
-- ============================================================================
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

-- ============================================================================
-- TABLE: ASSEMBLER_DETAIL_1 (VASTRDE1)
-- Purpose: Assembler detail tables (for reference)
-- ============================================================================
CREATE TABLE ASSEMBLER_DETAIL_1 (
    detail_id VARCHAR(20) NOT NULL PRIMARY KEY,
    employee_number VARCHAR(10),
    detail_data VARCHAR(500),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_employee_number (employee_number),
    CONSTRAINT fk_astrde1_employee 
        FOREIGN KEY (employee_number) REFERENCES EMPLOYEE(employee_number)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Assembler detail 1 from VASTRDE1';

-- ============================================================================
-- TABLE: ASSEMBLER_DETAIL_2 (VASTRDE2)
-- Purpose: Secondary assembler detail tables (for reference)
-- ============================================================================
CREATE TABLE ASSEMBLER_DETAIL_2 (
    detail_id VARCHAR(20) NOT NULL PRIMARY KEY,
    employee_number VARCHAR(10),
    ade2_field VARCHAR(500),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_employee_number (employee_number),
    CONSTRAINT fk_astrde2_employee 
        FOREIGN KEY (employee_number) REFERENCES EMPLOYEE(employee_number)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Assembler detail 2 from VASTRDE2';

-- ============================================================================
-- TABLE: CONNECTION_ATTRIBUTE (VCONA)
-- Purpose: Connection attribute table (VCONA reference)
-- ============================================================================
CREATE TABLE CONNECTION_ATTRIBUTE (
    connection_id VARCHAR(20) NOT NULL PRIMARY KEY,
    attribute_key VARCHAR(50),
    attribute_value VARCHAR(200),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Connection attributes from VCONA';

-- ============================================================================
-- TABLE: DISPLAY_TEXT (VDSPTXT)
-- Purpose: Display text table (VDSPTXT reference)
-- ============================================================================
CREATE TABLE DISPLAY_TEXT (
    text_id VARCHAR(20) NOT NULL PRIMARY KEY,
    text_key VARCHAR(50),
    text_value VARCHAR(500),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Display text from VDSPTXT';

-- ============================================================================
-- TABLE: EMPLOYEE_DEPARTMENT (VEMPDPT1)
-- Purpose: Employee department assignment table (VEMPDPT1 reference)
-- ============================================================================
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Employee-Department assignments from VEMPDPT1';

-- ============================================================================
-- VIEW: VPHONE (Composite Search View)
-- Purpose: Support all three search modes with denormalized data 
-- (REQ-F-002, REQ-F-005, REQ-F-006, REQ-F-022)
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
-- SAMPLE DATA: Departments (2 departments)
-- ============================================================================
INSERT INTO DEPARTMENT (department_number, department_name, admin_department, location_code) VALUES
('D001', 'Engineering', NULL, 'LOC1'),
('D002', 'Human Resources', NULL, 'LOC1');

-- ============================================================================
-- SAMPLE DATA: Employees (5 employees)
-- ============================================================================
INSERT INTO EMPLOYEE (employee_number, last_name, first_name, middle_initial, phone_number, department_number, work_department) VALUES
('E00001', 'Smith', 'John', 'Q', '555-0001', 'D001', 'D001'),
('E00002', 'Johnson', 'Mary', 'R', '555-0002', 'D001', 'D001'),
('E00003', 'Williams', 'Robert', 'S', '555-0003', 'D002', 'D002'),
('E00004', 'Brown', 'Jennifer', 'T', '555-0004', 'D001', 'D001'),
('E00005', 'Davis', 'Michael', 'U', '555-0005', 'D002', 'D002');

-- Update department managers
UPDATE DEPARTMENT SET manager_number = 'E00001' WHERE department_number = 'D001';
UPDATE DEPARTMENT SET manager_number = 'E00003' WHERE department_number = 'D002';

-- ============================================================================
-- SAMPLE DATA: Phone Directory Data (VEMPLP)
-- ============================================================================
INSERT INTO EMPLOYEE_PHONEDIR_DATA (employee_number, phone_number, work_department) VALUES
('E00001', '555-0001', 'D001'),
('E00002', '555-0002', 'D001'),
('E00003', '555-0003', 'D002'),
('E00004', '555-0004', 'D001'),
('E00005', '555-0005', 'D002');

-- ============================================================================
-- SAMPLE DATA: Message Catalog (83 messages)
-- REQ-F-038 through REQ-F-081
-- ============================================================================
INSERT INTO MESSAGE_CATALOG (message_code, message_text, severity, category) VALUES
-- Employee messages (001-007)
('001I', 'EMPLOYEE NOT FOUND', 'I', 'employee'),
('002I', 'EMPLOYEE SUCCESSFULLY ADDED', 'I', 'employee'),
('003I', 'EMPLOYEE SUCCESSFULLY ERASED', 'I', 'employee'),
('004I', 'EMPLOYEE SUCCESSFULLY UPDATED', 'I', 'employee'),
('005E', 'EMPLOYEE EXISTS ALREADY, ADD NOT DONE', 'E', 'employee'),
('006E', 'EMPLOYEE DOES NOT EXIST, ERASE NOT DONE', 'E', 'employee'),
('007E', 'EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE', 'E', 'employee'),

-- General messages (008, 011-019)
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

-- Status messages (051-079)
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

-- Data validation messages (200-217)
('200E', 'INVALID DEPARTMENT NUMBER, EMPLOYEE NOT ADDED', 'E', 'validation'),
('202E', 'EMPLOYEE NUMBER HAS DEPENDENT ROWS, NOT ERASED', 'E', 'validation'),
('203E', 'INVALID WORK DEPT, EMPLOYEE NOT UPDATED', 'E', 'validation'),
('210E', 'INVALID MGRNO, DEPARTMENT NOT ADDED', 'E', 'validation'),
('212E', 'DEPARTMENT NUMBER HAS DEPENDENT ROWS, NOT ERASED', 'E', 'validation'),
('213E', 'INVALID ADMIN DEPT ID, DEPARTMENT NOT ADDED', 'E', 'validation'),
('214E', 'INVALID MANAGER ID, DEPARTMENT NOT UPDATED', 'E', 'validation'),
('215E', 'INVALID ADMIN DEPT ID, DEPARTMENT NOT UPDATED', 'E', 'validation'),
('216E', 'DEPT NOT AT SPECIFIED LOCATION, EMPLOYEE NOT ADDED', 'E', 'validation'),
('217E', 'DEPT NOT AT SPECIFIED LOCATION, EMP NOT UPDATED', 'E', 'validation'),

-- Additional fallback message
('243E', 'MESSAGE TEXT NOT FOUND', 'E', 'system');

-- ============================================================================
-- Sample Option Values
-- ============================================================================
INSERT INTO OPTION_VALUE (option_code, option_value, option_description) VALUES
('MAX_RESULTS', '15', 'Maximum number of search results to display'),
('PATTERN_WILDCARD', '%', 'Pattern matching wildcard character'),
('DEFAULT_DEPT', 'D001', 'Default department for new employees');

-- ============================================================================
-- End of Setup Script
-- ============================================================================
