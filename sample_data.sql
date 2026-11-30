-- ============================================================================
-- Employee Phone Directory Management - Sample Data Script
-- ============================================================================
-- Purpose: Insert test data for the phone directory application
-- Usage: Run this script after setup_mysql.bat to populate sample data
-- Database: phone_directory
-- ============================================================================

USE phone_directory;

-- ============================================================================
-- TABLE: DEPARTMENT (Test Departments)
-- ============================================================================

INSERT INTO DEPARTMENT (department_number, department_name, manager_number, admin_department, location_code) VALUES
('D001', 'Human Resources', '000010', NULL, 'LOC1'),
('D002', 'Sales', '000020', NULL, 'LOC1'),
('D003', 'Engineering', '000030', NULL, 'LOC2'),
('D004', 'Marketing', '000040', NULL, 'LOC1'),
('D005', 'Finance', '000050', NULL, 'LOC1'),
('D006', 'Operations', '000060', NULL, 'LOC3'),
('D007', 'Customer Service', '000070', NULL, 'LOC2'),
('D008', 'Quality Assurance', '000080', NULL, 'LOC2');

-- ============================================================================
-- TABLE: EMPLOYEE (Test Employees)
-- ============================================================================

INSERT INTO EMPLOYEE (employee_number, first_name, last_name, middle_initial, phone_number, department_number, work_department) VALUES
('000001', 'JOHN', 'SMITH', 'A', '2025551001', 'D001', 'D001'),
('000002', 'JANE', 'SMITH', 'B', '2025551002', 'D001', 'D001'),
('000003', 'ROBERT', 'JOHNSON', 'C', '2025551003', 'D002', 'D002'),
('000004', 'MARY', 'JOHNSON', 'D', '2025551004', 'D002', 'D002'),
('000005', 'MICHAEL', 'WILLIAMS', 'E', '2025551005', 'D003', 'D003'),
('000006', 'SARAH', 'WILLIAMS', 'F', '2025551006', 'D003', 'D003'),
('000007', 'DAVID', 'BROWN', 'G', '2025551007', 'D004', 'D004'),
('000008', 'LISA', 'BROWN', 'H', '2025551008', 'D004', 'D004'),
('000009', 'JAMES', 'DAVIS', 'I', '2025551009', 'D005', 'D005'),
('000010', 'SUSAN', 'DAVIS', 'J', '2025551010', 'D005', 'D005'),
('000011', 'WILLIAM', 'MILLER', 'K', '2025551011', 'D003', 'D003'),
('000012', 'PATRICIA', 'MILLER', 'L', '2025551012', 'D003', 'D003'),
('000013', 'RICHARD', 'WILSON', 'M', '2025551013', 'D002', 'D002'),
('000014', 'JENNIFER', 'WILSON', 'N', '2025551014', 'D002', 'D002'),
('000015', 'JOSEPH', 'MOORE', 'O', '2025551015', 'D006', 'D006'),
('000016', 'LINDA', 'MOORE', 'P', '2025551016', 'D006', 'D006'),
('000017', 'THOMAS', 'TAYLOR', 'Q', '2025551017', 'D007', 'D007'),
('000018', 'BARBARA', 'TAYLOR', 'R', '2025551018', 'D007', 'D007'),
('000019', 'CHARLES', 'ANDERSON', 'S', '2025551019', 'D008', 'D008'),
('000020', 'ELIZABETH', 'ANDERSON', 'T', '2025551020', 'D008', 'D008');

-- ============================================================================
-- TABLE: MESSAGE_CATALOG (Test Message Codes)
-- ============================================================================

INSERT INTO MESSAGE_CATALOG (message_code, message_text, severity) VALUES
-- Search Result Messages (001I - 009I)
('001I', 'EMPLOYEE NOT FOUND', 'INFO'),
('002I', 'EMPLOYEE SUCCESSFULLY ADDED', 'INFO'),
('003I', 'EMPLOYEE SUCCESSFULLY ERASED', 'INFO'),
('004I', 'EMPLOYEE SUCCESSFULLY UPDATED', 'INFO'),
('005E', 'EMPLOYEE EXISTS ALREADY, ADD NOT DONE', 'ERROR'),
('006E', 'EMPLOYEE DOES NOT EXIST, ERASE NOT DONE', 'ERROR'),
('007E', 'EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE', 'ERROR'),
('008I', 'NO EMPLOYEE FOUND IN TABLE', 'INFO'),
('009I', 'EMPLOYEE LIST COMPLETE', 'INFO'),

-- Department Messages (011I - 019E)
('011I', 'DEPARTMENT NOT FOUND', 'INFO'),
('012I', 'DEPARTMENT SUCCESSFULLY ADDED', 'INFO'),
('013I', 'DEPARTMENT SUCCESSFULLY ERASED', 'INFO'),
('014I', 'DEPARTMENT SUCCESSFULLY UPDATED', 'INFO'),
('015E', 'DEPARTMENT EXISTS ALREADY, ADD NOT DONE', 'ERROR'),
('016E', 'DEPARTMENT DOES NOT EXIST, ERASE NOT DONE', 'ERROR'),
('017E', 'DEPARTMENT DOES NOT EXIST, UPDATE NOT DONE', 'ERROR'),
('018I', 'CURRENT DEPARTMENT NOT FOUND', 'INFO'),
('019E', 'NO HIGHER DEPARTMENT EXISTS', 'ERROR'),

-- Status Messages (051I - 075E)
('051I', 'PROGRAM ENDED', 'INFO'),
('053I', 'ROLLBACK SUCCESSFUL, ALL UPDATES REMOVED', 'INFO'),
('056I', 'NO MORE DATA TO DISPLAY', 'INFO'),
('057I', 'OVERFLOW - MORE THAN 15 RESULTS', 'WARNING'),
('060E', 'SQL ERROR, RETURN CODE IS:', 'ERROR'),
('061E', 'ROLLBACK FAILED, RETURN CODE IS:', 'ERROR'),
('062E', 'AN OBJECT WAS NOT SELECTED', 'ERROR'),
('064E', 'INVALID DL/I STC-CODE ON GU MSG', 'ERROR'),
('065E', 'INVALID DL/I STC-CODE ON ISRT MSG', 'ERROR'),
('066E', 'UNSUPPORTED PFK OR LOGIC ERROR', 'ERROR'),
('067E', 'UNSUPPORTED SEARCH CRITERIA FOR OBJECT', 'ERROR'),
('068E', 'INVALID REQUEST, SHOULD BE L OR U', 'ERROR'),
('069E', 'NO VALID SELECTIONS QUALIFY FOR THIS REQUEST', 'ERROR'),
('070E', 'VITAL DATA IS MISSING IN TABLE TOPTVAL', 'ERROR'),
('072E', 'INVALID SELECTION ON SECONDARY SCREEN', 'ERROR'),
('073E', 'SPECIFIED LINE-NUMBER NOT FOUND IN PREVIOUS SCREEN', 'ERROR'),
('074E', 'DATA IS TOO LONG FOR SEARCH CRITERIA', 'ERROR'),
('075E', 'MESSAGE FORMAT ROUTINE ERROR, RETURN CODE IS:', 'ERROR'),
('079E', 'CONNECTION TO DB2 NOT ESTABLISHED', 'ERROR'),

-- Validation Messages (200E - 217E)
('200E', 'INVALID DEPARTMENT NUMBER, EMPLOYEE NOT ADDED', 'ERROR'),
('202E', 'EMPLOYEE NUMBER HAS DEPENDENT ROWS, NOT ERASED', 'ERROR'),
('203E', 'INVALID WORK DEPT, EMPLOYEE NOT UPDATED', 'ERROR'),
('210E', 'INVALID MGRNO, DEPARTMENT NOT ADDED', 'ERROR'),
('212E', 'DEPARTMENT NUMBER HAS DEPENDENT ROWS, NOT ERASED', 'ERROR'),
('213E', 'INVALID ADMIN DEPT ID, DEPARTMENT NOT ADDED', 'ERROR'),
('214E', 'INVALID MANAGER ID, DEPARTMENT NOT UPDATED', 'ERROR'),
('215E', 'INVALID ADMIN DEPT ID, DEPARTMENT NOT UPDATED', 'ERROR'),
('216E', 'DEPT NOT AT SPECIFIED LOCATION, EMPLOYEE NOT ADDED', 'ERROR'),
('217E', 'DEPT NOT AT SPECIFIED LOCATION, EMP NOT UPDATED', 'ERROR');

-- ============================================================================
-- TABLE: PHONE_DIRECTORY (Automatically populated from EMPLOYEE view)
-- ============================================================================
-- Note: This table is typically a view in production. It's populated
-- automatically when records are inserted into EMPLOYEE and DEPARTMENT tables.
-- If your schema includes this as a materialized table, it will be populated
-- automatically through triggers or batch jobs.

-- ============================================================================
-- VERIFICATION QUERIES - Run these to verify data was loaded
-- ============================================================================

-- Query 1: Verify employee count
-- SELECT COUNT(*) as total_employees FROM EMPLOYEE;
-- Expected Result: 20

-- Query 2: Verify department count
-- SELECT COUNT(*) as total_departments FROM DEPARTMENT;
-- Expected Result: 8

-- Query 3: Verify message code count
-- SELECT COUNT(*) as total_messages FROM MESSAGE_CATALOG;
-- Expected Result: 43

-- Query 4: View all employees
-- SELECT employee_number, first_name, last_name, phone_number, department_number FROM EMPLOYEE LIMIT 10;

-- Query 5: View all departments
-- SELECT department_number, department_name, manager_number FROM DEPARTMENT;

-- Query 6: Search for SMITH
-- SELECT * FROM EMPLOYEE WHERE last_name = 'SMITH';
-- Expected Result: 2 employees (JOHN and JANE SMITH)

-- Query 7: Employee by department
-- SELECT d.department_name, COUNT(e.employee_number) as count 
-- FROM EMPLOYEE e 
-- LEFT JOIN DEPARTMENT d ON e.department_number = d.department_number 
-- GROUP BY d.department_number, d.department_name;

-- Query 8: View info messages
-- SELECT message_code, message_text FROM MESSAGE_CATALOG WHERE severity = 'INFO';

-- Query 9: View error messages
-- SELECT message_code, message_text FROM MESSAGE_CATALOG WHERE severity = 'ERROR';

-- Query 10: Phone directory lookup
-- SELECT e.employee_number, e.first_name, e.last_name, e.phone_number, d.department_name 
-- FROM EMPLOYEE e 
-- LEFT JOIN DEPARTMENT d ON e.department_number = d.department_number 
-- WHERE e.last_name LIKE '%SMITH%' OR e.last_name LIKE '%JOHNSON%';

-- ============================================================================
-- END OF SAMPLE DATA SCRIPT
-- ============================================================================

-- Summary:
-- ✅ Inserted 20 test employees
-- ✅ Inserted 8 test departments
-- ✅ Inserted 43 message codes
-- ✅ Ready for testing phone directory search and update functionality

COMMIT;
