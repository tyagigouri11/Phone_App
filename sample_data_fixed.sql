-- ============================================================================
-- Employee Phone Directory Management - Sample Data Script (Fixed Order)
-- ============================================================================
-- Purpose: Insert test data for the phone directory application
-- Usage: Run this script after setup_database.bat to populate sample data
-- Database: phone_directory
-- ============================================================================

USE phone_directory;

-- ============================================================================
-- TABLE: LOCATION (Must be first)
-- ============================================================================
INSERT INTO LOCATION (location_id, location_name, description) VALUES
('LOC1', 'Downtown Office', 'Main downtown office building'),
('LOC2', 'Tech Park', 'Technology and engineering facility'),
('LOC3', 'Operations Center', 'Operations and logistics center');

-- ============================================================================
-- TABLE: EXTENSION (May be populated if needed)
-- ============================================================================
INSERT INTO EXTENSION (extension_code, extension_description, location_id) VALUES
('EXT1', 'Main Reception', 'LOC1'),
('EXT2', 'Sales Department', 'LOC1'),
('EXT3', 'Engineering', 'LOC2'),
('EXT4', 'Operations', 'LOC3');

-- ============================================================================
-- TABLE: DEPARTMENT (Without manager references initially)
-- ============================================================================
INSERT INTO DEPARTMENT (department_number, department_name, admin_department, location_code) VALUES
('D001', 'Human Resources', NULL, 'LOC1'),
('D002', 'Sales', NULL, 'LOC1'),
('D003', 'Engineering', NULL, 'LOC2'),
('D004', 'Marketing', NULL, 'LOC1'),
('D005', 'Finance', NULL, 'LOC1'),
('D006', 'Operations', NULL, 'LOC3'),
('D007', 'Customer Service', NULL, 'LOC2'),
('D008', 'Quality Assurance', NULL, 'LOC2');

-- ============================================================================
-- TABLE: EMPLOYEE (Insert all employees)
-- ============================================================================
INSERT INTO EMPLOYEE (employee_number, first_name, last_name, middle_initial, phone_number, department_number, work_department) VALUES
('000010', 'SUSAN', 'DAVIS', 'J', '2025551010', 'D005', 'D005'),
('000020', 'ELIZABETH', 'ANDERSON', 'T', '2025551020', 'D008', 'D008'),
('000030', 'MICHAEL', 'WILLIAMS', 'E', '2025551005', 'D003', 'D003'),
('000040', 'DAVID', 'BROWN', 'G', '2025551007', 'D004', 'D004'),
('000050', 'JAMES', 'DAVIS', 'I', '2025551009', 'D005', 'D005'),
('000060', 'WILLIAM', 'MILLER', 'K', '2025551015', 'D006', 'D006'),
('000070', 'THOMAS', 'TAYLOR', 'Q', '2025551017', 'D007', 'D007'),
('000080', 'CHARLES', 'ANDERSON', 'S', '2025551019', 'D008', 'D008'),
('000001', 'JOHN', 'SMITH', 'A', '2025551001', 'D001', 'D001'),
('000002', 'JANE', 'SMITH', 'B', '2025551002', 'D001', 'D001'),
('000003', 'ROBERT', 'JOHNSON', 'C', '2025551003', 'D002', 'D002'),
('000004', 'MARY', 'JOHNSON', 'D', '2025551004', 'D002', 'D002'),
('000005', 'MICHAEL', 'WILLIAMS', 'E', '2025551005', 'D003', 'D003'),
('000006', 'SARAH', 'WILLIAMS', 'F', '2025551006', 'D003', 'D003'),
('000007', 'DAVID', 'BROWN', 'G', '2025551007', 'D004', 'D004'),
('000008', 'LISA', 'BROWN', 'H', '2025551008', 'D004', 'D004'),
('000009', 'JAMES', 'DAVIS', 'I', '2025551009', 'D005', 'D005'),
('000011', 'WILLIAM', 'MILLER', 'K', '2025551011', 'D003', 'D003'),
('000012', 'PATRICIA', 'MILLER', 'L', '2025551012', 'D003', 'D003'),
('000013', 'RICHARD', 'WILSON', 'M', '2025551013', 'D002', 'D002'),
('000014', 'JENNIFER', 'WILSON', 'N', '2025551014', 'D002', 'D002'),
('000015', 'JOSEPH', 'MOORE', 'O', '2025551015', 'D006', 'D006'),
('000016', 'LINDA', 'MOORE', 'P', '2025551016', 'D006', 'D006'),
('000017', 'THOMAS', 'TAYLOR', 'Q', '2025551017', 'D007', 'D007'),
('000018', 'BARBARA', 'TAYLOR', 'R', '2025551018', 'D007', 'D007'),
('000019', 'CHARLES', 'ANDERSON', 'S', '2025551019', 'D008', 'D008');

-- ============================================================================
-- TABLE: DEPARTMENT (Update manager references)
-- ============================================================================
UPDATE DEPARTMENT SET manager_number = '000010' WHERE department_number = 'D001';
UPDATE DEPARTMENT SET manager_number = '000020' WHERE department_number = 'D002';
UPDATE DEPARTMENT SET manager_number = '000030' WHERE department_number = 'D003';
UPDATE DEPARTMENT SET manager_number = '000040' WHERE department_number = 'D004';
UPDATE DEPARTMENT SET manager_number = '000050' WHERE department_number = 'D005';
UPDATE DEPARTMENT SET manager_number = '000060' WHERE department_number = 'D006';
UPDATE DEPARTMENT SET manager_number = '000070' WHERE department_number = 'D007';
UPDATE DEPARTMENT SET manager_number = '000080' WHERE department_number = 'D008';

-- ============================================================================
-- TABLE: MESSAGE_CATALOG (Test Message Codes)
-- ============================================================================
INSERT INTO MESSAGE_CATALOG (message_code, message_text, severity, category) VALUES
('001I', 'EMPLOYEE NOT FOUND', 'I', 'SEARCH'),
('002I', 'EMPLOYEE SUCCESSFULLY ADDED', 'I', 'ADD'),
('003I', 'EMPLOYEE SUCCESSFULLY ERASED', 'I', 'DELETE'),
('004I', 'EMPLOYEE SUCCESSFULLY UPDATED', 'I', 'UPDATE'),
('005E', 'EMPLOYEE EXISTS ALREADY, ADD NOT DONE', 'E', 'ADD'),
('006E', 'EMPLOYEE DOES NOT EXIST, ERASE NOT DONE', 'E', 'DELETE'),
('007E', 'EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE', 'E', 'UPDATE'),
('008I', 'NO EMPLOYEE FOUND IN TABLE', 'I', 'SEARCH'),
('009I', 'EMPLOYEE LIST COMPLETE', 'I', 'SEARCH'),
('011I', 'DEPARTMENT NOT FOUND', 'I', 'SEARCH'),
('012I', 'DEPARTMENT SUCCESSFULLY ADDED', 'I', 'ADD'),
('013I', 'DEPARTMENT SUCCESSFULLY ERASED', 'I', 'DELETE'),
('014I', 'DEPARTMENT SUCCESSFULLY UPDATED', 'I', 'UPDATE'),
('015E', 'DEPARTMENT EXISTS ALREADY, ADD NOT DONE', 'E', 'ADD'),
('016E', 'DEPARTMENT DOES NOT EXIST, ERASE NOT DONE', 'E', 'DELETE'),
('017E', 'DEPARTMENT DOES NOT EXIST, UPDATE NOT DONE', 'E', 'UPDATE'),
('018I', 'CURRENT DEPARTMENT NOT FOUND', 'I', 'SEARCH'),
('019E', 'NO HIGHER DEPARTMENT EXISTS', 'E', 'NAV'),
('051I', 'PROGRAM ENDED', 'I', 'STATUS'),
('053I', 'ROLLBACK SUCCESSFUL, ALL UPDATES REMOVED', 'I', 'STATUS'),
('056I', 'NO MORE DATA TO DISPLAY', 'I', 'STATUS'),
('057W', 'OVERFLOW - MORE THAN 15 RESULTS', 'W', 'STATUS'),
('060E', 'SQL ERROR, RETURN CODE IS:', 'E', 'ERROR'),
('061E', 'ROLLBACK FAILED, RETURN CODE IS:', 'E', 'ERROR'),
('062E', 'AN OBJECT WAS NOT SELECTED', 'E', 'VALIDATION'),
('064E', 'INVALID DL/I STC-CODE ON GU MSG', 'E', 'ERROR'),
('065E', 'INVALID DL/I STC-CODE ON ISRT MSG', 'E', 'ERROR'),
('066E', 'UNSUPPORTED PFK OR LOGIC ERROR', 'E', 'ERROR'),
('067E', 'UNSUPPORTED SEARCH CRITERIA FOR OBJECT', 'E', 'SEARCH'),
('068E', 'INVALID REQUEST, SHOULD BE L OR U', 'E', 'VALIDATION'),
('069E', 'NO VALID SELECTIONS QUALIFY FOR THIS REQUEST', 'E', 'VALIDATION'),
('070E', 'VITAL DATA IS MISSING IN TABLE TOPTVAL', 'E', 'SYSTEM'),
('072E', 'INVALID SELECTION ON SECONDARY SCREEN', 'E', 'VALIDATION'),
('073E', 'SPECIFIED LINE-NUMBER NOT FOUND IN PREVIOUS SCREEN', 'E', 'VALIDATION'),
('074E', 'DATA IS TOO LONG FOR SEARCH CRITERIA', 'E', 'VALIDATION'),
('075E', 'MESSAGE FORMAT ROUTINE ERROR, RETURN CODE IS:', 'E', 'ERROR'),
('079E', 'CONNECTION TO DB2 NOT ESTABLISHED', 'E', 'CONNECTION'),
('200E', 'INVALID DEPARTMENT NUMBER, EMPLOYEE NOT ADDED', 'E', 'VALIDATION'),
('201E', 'INVALID EMPLOYEE NUMBER, NOT ADDED', 'E', 'VALIDATION'),
('202E', 'EMPLOYEE NUMBER ALREADY EXISTS', 'E', 'VALIDATION'),
('203E', 'REQUIRED FIELD IS EMPTY', 'E', 'VALIDATION');

-- ============================================================================
-- TABLE: OPTION_VALUE (System Parameters)
-- ============================================================================
INSERT INTO OPTION_VALUE (option_code, option_value, option_description) VALUES
('MAX_RESULTS', '15', 'Maximum search results to display'),
('TIMEOUT_MINS', '30', 'Session timeout in minutes'),
('SEARCH_TYPE', 'BOTH', 'Search by name and department');

-- ============================================================================
-- Sample data load complete
-- ============================================================================
