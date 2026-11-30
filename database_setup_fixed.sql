-- ============================================================================
-- Employee Phone Directory Management - MySQL Database Setup Script
-- ============================================================================
-- Database: phone_directory
-- Description: Complete schema with all 10 entities (normalized)
-- Traceability: Requirements REQ-F-002 through REQ-F-081
-- ============================================================================

-- Create Database
DROP DATABASE IF EXISTS phone_directory;
CREATE DATABASE phone_directory;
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
        ON DELETE RESTRICT ON UPDATE CASCADE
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
    updated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='System option values from VOPTVAL, REQ-F-032, REQ-F-033';

-- ============================================================================
-- TABLE: EXTENSION
-- Purpose: Store extension codes (REQ-F-030, REQ-F-031)
-- Links to: VLOC, VEXT
-- ============================================================================
CREATE TABLE EXTENSION (
    extension_code VARCHAR(5) NOT NULL PRIMARY KEY,
    extension_description VARCHAR(100),
    location_id VARCHAR(5),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Extension records from VEXT, REQ-F-030, REQ-F-031';

-- ============================================================================
-- TABLE: LOCATION
-- Purpose: Store physical locations (REQ-F-030)
-- Links to: VLOC
-- ============================================================================
CREATE TABLE LOCATION (
    location_id VARCHAR(5) NOT NULL PRIMARY KEY,
    location_name VARCHAR(100) NOT NULL,
    description VARCHAR(200),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Physical locations from VLOC, REQ-F-030';

-- ============================================================================
-- TABLE: CONTACT_HISTORY
-- Purpose: Audit trail for contact searches and updates (REQ-F-016, REQ-F-017)
-- ============================================================================
CREATE TABLE CONTACT_HISTORY (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_number VARCHAR(10) NOT NULL,
    action_type VARCHAR(20) COMMENT 'SEARCH, UPDATE, VIEW, DELETE',
    action_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    action_details VARCHAR(500),
    
    INDEX idx_employee_history (employee_number),
    INDEX idx_action_timestamp (action_timestamp),
    INDEX idx_action_type (action_type),
    
    CONSTRAINT fk_history_employee 
        FOREIGN KEY (employee_number) REFERENCES EMPLOYEE(employee_number)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Contact access history for auditing, REQ-F-016, REQ-F-017';

-- ============================================================================
-- TABLE: PHONE_UPDATE_LOG
-- Purpose: Track phone number updates (REQ-F-014, REQ-F-020)
-- Links to: VEMPLP (phone update target)
-- ============================================================================
CREATE TABLE PHONE_UPDATE_LOG (
    update_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_number VARCHAR(10) NOT NULL,
    old_phone_number VARCHAR(20),
    new_phone_number VARCHAR(20) NOT NULL,
    update_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_reason VARCHAR(100),
    updated_by VARCHAR(50),
    
    INDEX idx_employee_phone_update (employee_number),
    INDEX idx_update_timestamp (update_timestamp),
    
    CONSTRAINT fk_phone_update_employee 
        FOREIGN KEY (employee_number) REFERENCES EMPLOYEE(employee_number)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Phone update audit trail, REQ-F-014, REQ-F-020';

-- ============================================================================
-- TABLE: SEARCH_LOG
-- Purpose: Track all search operations (REQ-F-016, REQ-F-017)
-- ============================================================================
CREATE TABLE SEARCH_LOG (
    search_id INT AUTO_INCREMENT PRIMARY KEY,
    search_type VARCHAR(20) COMMENT 'BY_NAME, BY_DEPARTMENT, BY_EXTENSION',
    search_criteria VARCHAR(100),
    results_count INT,
    search_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    search_duration_ms INT,
    
    INDEX idx_search_type (search_type),
    INDEX idx_search_timestamp (search_timestamp)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Search operation logs, REQ-F-016, REQ-F-017';

-- ============================================================================
-- TABLE: SYSTEM_LOG
-- Purpose: Store system events and errors (REQ-F-023)
-- ============================================================================
CREATE TABLE SYSTEM_LOG (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    log_level VARCHAR(10) COMMENT 'INFO, WARN, ERROR, DEBUG',
    log_message VARCHAR(500),
    log_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    stack_trace LONGTEXT,
    
    INDEX idx_log_level (log_level),
    INDEX idx_log_timestamp (log_timestamp)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='System event logs, REQ-F-023';

-- ============================================================================
-- TABLE: API_AUDIT
-- Purpose: Track API access and responses (REQ-F-016, REQ-F-017)
-- ============================================================================
CREATE TABLE API_AUDIT (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    endpoint_path VARCHAR(200) NOT NULL,
    http_method VARCHAR(10) NOT NULL,
    request_params VARCHAR(500),
    response_status INT,
    response_time_ms INT,
    client_ip VARCHAR(45),
    audit_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_endpoint (endpoint_path),
    INDEX idx_audit_timestamp (audit_timestamp),
    INDEX idx_response_status (response_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='API audit trail, REQ-F-016, REQ-F-017';

-- ============================================================================
-- Sample indexes for query performance optimization
-- ============================================================================
CREATE INDEX idx_dept_location ON DEPARTMENT(location_code);
CREATE INDEX idx_emp_phone ON EMPLOYEE(phone_number);
CREATE INDEX idx_emp_work_dept ON EMPLOYEE(work_department);

-- ============================================================================
-- Database initialization complete
-- ============================================================================
