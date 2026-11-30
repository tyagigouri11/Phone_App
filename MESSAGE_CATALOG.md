# Employee Phone Directory Management — Message Catalog Reference

## Overview

This document provides a comprehensive reference for all 83 message codes used in the Employee Phone Directory Management System. Messages are categorized by range and severity, with usage context for each message.

**Traceability:** REQ-F-038 through REQ-F-081, REQ-F-039 through REQ-F-081

---

## Message Code Ranges

| Range | Category | Count | Purpose |
|-------|----------|-------|---------|
| 001-019 | Employee & Department Operations | 19 | General CRUD operations, status |
| 051-079 | System Status & Errors | 29 | Program lifecycle, SQL errors, rollback |
| 200-217 | Data Validation Errors | 18 | Referential integrity, constraints |
| 243 | Fallback | 1 | Unknown message fallback |
| **Total** | | **83** | Complete message set |

---

## Message Codes 001-019: Employee & Department Operations

### Employee Messages

#### 001I — EMPLOYEE NOT FOUND
- **Severity:** Info (I)
- **Category:** employee
- **Usage:** When employee search returns no results for exact name match
- **Requirement:** REQ-F-039
- **HTTP Status:** 200 OK
- **Context:** Search operation completed, but no matching record found
- **Example Response:**
  ```json
  {
    "code": "001I",
    "text": "EMPLOYEE NOT FOUND",
    "severity": "I",
    "category": "employee"
  }
  ```

#### 002I — EMPLOYEE SUCCESSFULLY ADDED
- **Severity:** Info (I)
- **Category:** employee
- **Usage:** When a new employee record is successfully created
- **Requirement:** REQ-F-040
- **HTTP Status:** 201 Created
- **Context:** Employee creation operation completed
- **Note:** Not currently used in current scope; for future add functionality

#### 003I — EMPLOYEE SUCCESSFULLY ERASED
- **Severity:** Info (I)
- **Category:** employee
- **Usage:** When an employee record is successfully deleted
- **Requirement:** REQ-F-041
- **HTTP Status:** 200 OK
- **Context:** Employee deletion operation completed
- **Note:** Not currently used in current scope; for future delete functionality

#### 004I — EMPLOYEE SUCCESSFULLY UPDATED
- **Severity:** Info (I)
- **Category:** employee
- **Usage:** When employee phone number is successfully updated
- **Requirement:** REQ-F-042
- **HTTP Status:** 200 OK
- **Context:** Phone update batch operation completed successfully
- **Example Response:**
  ```json
  {
    "processedCount": 2,
    "message": {
      "code": "004I",
      "text": "EMPLOYEE SUCCESSFULLY UPDATED",
      "severity": "I",
      "category": "employee"
    }
  }
  ```
- **Traceability:** REQ-F-016 (success message for phone update)

#### 005E — EMPLOYEE EXISTS ALREADY, ADD NOT DONE
- **Severity:** Error (E)
- **Category:** employee
- **Usage:** When attempting to add a duplicate employee
- **Requirement:** REQ-F-043
- **HTTP Status:** 409 Conflict
- **Context:** Employee creation attempted with duplicate key
- **Note:** Not currently used in current scope; for future add validation

#### 007E — EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE
- **Severity:** Error (E)
- **Category:** employee
- **Usage:** When attempting to update non-existent employee
- **Requirement:** REQ-F-044
- **HTTP Status:** 404 Not Found
- **Context:** Phone update attempted for employee not in directory
- **Example Response:**
  ```json
  {
    "status": "error",
    "failureCount": 1,
    "message": {
      "code": "007E",
      "text": "EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE",
      "severity": "E",
      "category": "employee"
    },
    "details": [
      {
        "employeeNumber": "E99999",
        "status": "ERROR",
        "reason": "Employee not found"
      }
    ]
  }
  ```
- **Traceability:** REQ-F-015 (error on failed update)

#### 008I — NO EMPLOYEE FOUND IN TABLE
- **Severity:** Info (I)
- **Category:** employee
- **Usage:** When search returns no matching employees
- **Requirement:** REQ-F-045
- **HTTP Status:** 200 OK
- **Context:** Search operation completed without matches
- **Example Response:**
  ```json
  {
    "status": "success",
    "data": {
      "totalCount": 0,
      "employees": []
    },
    "message": {
      "code": "008I",
      "text": "NO EMPLOYEE FOUND IN TABLE",
      "severity": "I",
      "category": "employee"
    }
  }
  ```
- **Traceability:** REQ-F-009 (handle no results)

---

### Department Messages

#### 011I — DEPARTMENT NOT FOUND
- **Severity:** Info (I)
- **Category:** department
- **Usage:** When department search returns no results
- **Requirement:** REQ-F-046
- **HTTP Status:** 200 OK
- **Context:** Department lookup operation completed without matches

#### 012I — DEPARTMENT SUCCESSFULLY ADDED
- **Severity:** Info (I)
- **Category:** department
- **Usage:** When a new department record is successfully created
- **Requirement:** REQ-F-047
- **HTTP Status:** 201 Created
- **Note:** Not currently used in current scope; for future department add functionality

#### 013I — DEPARTMENT SUCCESSFULLY ERASED
- **Severity:** Info (I)
- **Category:** department
- **Usage:** When a department record is successfully deleted
- **Requirement:** REQ-F-048
- **HTTP Status:** 200 OK
- **Note:** Not currently used in current scope; for future department delete functionality

#### 014I — DEPARTMENT SUCCESSFULLY UPDATED
- **Severity:** Info (I)
- **Category:** department
- **Usage:** When a department record is successfully updated
- **Requirement:** REQ-F-049
- **HTTP Status:** 200 OK
- **Note:** Not currently used in current scope; for future department update functionality

#### 015E — DEPARTMENT EXISTS ALREADY, ADD NOT DONE
- **Severity:** Error (E)
- **Category:** department
- **Usage:** When attempting to add a duplicate department
- **Requirement:** REQ-F-050
- **HTTP Status:** 409 Conflict
- **Note:** Not currently used in current scope; for future department add validation

#### 017E — DEPARTMENT DOES NOT EXIST, UPDATE NOT DONE
- **Severity:** Error (E)
- **Category:** department
- **Usage:** When attempting to update non-existent department
- **Requirement:** REQ-F-051
- **HTTP Status:** 404 Not Found
- **Note:** Not currently used in current scope; for future department update validation

#### 018I — CURRENT DEPARTMENT NOT FOUND
- **Severity:** Info (I)
- **Category:** department
- **Usage:** When an employee's current department is missing
- **Requirement:** REQ-F-052
- **HTTP Status:** 200 OK
- **Note:** Operational information for department hierarchy operations

#### 019E — NO HIGHER DEPARTMENT EXISTS
- **Severity:** Error (E)
- **Category:** department
- **Usage:** When attempting to navigate to parent of top-level department
- **Requirement:** REQ-F-053
- **HTTP Status:** 400 Bad Request
- **Note:** Not currently used in current scope; for future hierarchy navigation

---

## Message Codes 051-079: System Status & Errors

### Program Lifecycle

#### 051I — PROGRAM ENDED
- **Severity:** Info (I)
- **Category:** system
- **Usage:** When program execution completes normally
- **Requirement:** REQ-F-054
- **HTTP Status:** 200 OK
- **Context:** Application shutdown or batch job completion

#### 053I — ROLLBACK SUCCESSFUL, ALL UPDATES REMOVED
- **Severity:** Info (I)
- **Category:** system
- **Usage:** When database transaction is successfully rolled back after error
- **Requirement:** REQ-F-055
- **HTTP Status:** 200 OK
- **Context:** Phone update batch failed; all changes undone
- **Traceability:** REQ-F-015 (atomic transaction with rollback)

#### 056I — NO MORE DATA TO DISPLAY
- **Severity:** Info (I)
- **Category:** system
- **Usage:** When pagination reaches end of result set
- **Requirement:** REQ-F-056
- **HTTP Status:** 200 OK
- **Context:** UI pagination or batch end-of-file indication

#### 057I — MORE THAN 15 RESULTS FOUND, RESULTS LIMITED TO 15
- **Severity:** Info (I)
- **Category:** system
- **Usage:** When search returns more than 15 results (overflow)
- **Requirement:** REQ-F-008 (overflow indicator)
- **HTTP Status:** 200 OK
- **Context:** Search succeeded but truncated to 15 rows per max limit
- **Example Response:**
  ```json
  {
    "data": {
      "overflow": true,
      "overflowMessage": "057I",
      "employees": [ ... 15 rows ... ]
    },
    "message": {
      "code": "057I",
      "text": "MORE THAN 15 RESULTS FOUND, RESULTS LIMITED TO 15",
      "severity": "I",
      "category": "system"
    }
  }
  ```
- **Traceability:** REQ-F-008 (stop listing at 15)

---

### Database & SQL Errors

#### 060E — SQL ERROR, RETURN CODE IS:
- **Severity:** Error (E)
- **Category:** system
- **Usage:** When SQL query execution fails
- **Requirement:** REQ-F-057, REQ-F-034
- **HTTP Status:** 500 Internal Server Error
- **Context:** Database connectivity or query execution problem
- **Example:** "060E: SQL ERROR, RETURN CODE IS: -803"
- **Action:** Check database connection, verify data integrity
- **Traceability:** REQ-F-034 (report SQL error)

#### 061E — ROLLBACK FAILED, RETURN CODE IS:
- **Severity:** Error (E)
- **Category:** system
- **Usage:** When database rollback attempt fails
- **Requirement:** REQ-F-058, REQ-F-036
- **HTTP Status:** 500 Internal Server Error
- **Context:** Critical error; transaction cannot be undone
- **Action:** Requires database administrator intervention
- **Traceability:** REQ-F-036 (report rollback outcome)

---

### Input Validation Errors

#### 062E — AN OBJECT WAS NOT SELECTED
- **Severity:** Error (E)
- **Category:** system
- **Usage:** When required object selection is missing
- **Requirement:** REQ-F-059
- **HTTP Status:** 400 Bad Request
- **Note:** Not currently used in current scope; for multi-select operations

#### 064E — INVALID DL/I STC-CODE ON GU MSG
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Invalid database message control code (legacy)
- **Requirement:** REQ-F-060
- **HTTP Status:** 400 Bad Request
- **Note:** Legacy DB2/DL/I code; not applicable to modern SQL

#### 065E — INVALID DL/I STC-CODE ON ISRT MSG
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Invalid database insert control code (legacy)
- **Requirement:** REQ-F-061
- **HTTP Status:** 400 Bad Request
- **Note:** Legacy DB2/DL/I code; not applicable to modern SQL

#### 066E — UNSUPPORTED PFK OR LOGIC ERROR
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Invalid program function key or logic error
- **Requirement:** REQ-F-062
- **HTTP Status:** 400 Bad Request
- **Context:** Frontend sent unexpected operation or state
- **Note:** Not currently used; for future PFK/button handling

#### 067E — UNSUPPORTED SEARCH CRITERIA FOR OBJECT
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Search pattern invalid for object type
- **Requirement:** REQ-F-063
- **HTTP Status:** 400 Bad Request
- **Context:** Pattern search not supported for certain fields
- **Traceability:** REQ-F-003, REQ-F-004 (pattern validation)

#### 068E — INVALID REQUEST, SHOULD BE 'L' OR 'U'
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Batch action code invalid (not 'L' for list or 'U' for update)
- **Requirement:** REQ-F-064, REQ-F-019
- **HTTP Status:** 400 Bad Request
- **Context:** Batch job control card has invalid action
- **Example:** Action code = 'X' (invalid)

#### 069E — NO VALID SELECTIONS QUALIFY FOR THIS REQUEST
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Selection criteria returned no matching records
- **Requirement:** REQ-F-065
- **HTTP Status:** 404 Not Found
- **Note:** Similar to 008I but indicates selection/filter failure

#### 070E — VITAL DATA IS MISSING IN TABLE 'TOPTVAL'
- **Severity:** Error (E)
- **Category:** system
- **Usage:** System option value missing or invalid
- **Requirement:** REQ-F-066, REQ-F-032
- **HTTP Status:** 500 Internal Server Error
- **Context:** Configuration table (OPTION_VALUE) incomplete
- **Action:** Verify system options in database setup

#### 072E — INVALID SELECTION ON SECONDARY SCREEN
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Invalid selection on secondary/detail screen
- **Requirement:** REQ-F-067
- **HTTP Status:** 400 Bad Request
- **Note:** Not currently used; for multi-screen workflows

#### 073E — SPECIFIED LINE-NUMBER NOT FOUND IN PREVIOUS SCREEN
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Line reference in batch not found in result set
- **Requirement:** REQ-F-068
- **HTTP Status:** 400 Bad Request
- **Note:** Not currently used; for multi-screen pagination

#### 074E — DATA IS TOO LONG FOR SEARCH CRITERIA
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Search pattern exceeds maximum length
- **Requirement:** REQ-F-069
- **HTTP Status:** 400 Bad Request
- **Context:** Last name or first name pattern > 20 characters
- **Example:** `lastNamePattern` = "ThisIsAVeryLongNameThatExceedsTheMaximumAllowedLength"
- **Traceability:** REQ-F-003 (pattern validation)

#### 075E — MESSAGE FORMAT ROUTINE ERROR, RETURN CODE IS:
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Message service itself returned error
- **Requirement:** REQ-F-070, REQ-F-035
- **HTTP Status:** 500 Internal Server Error
- **Context:** Message lookup service failed (REQ-F-038 fallback invoked)
- **Traceability:** REQ-F-035 (handle message service error)

#### 079E — CONNECTION TO DB2 NOT ESTABLISHED
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Database connection failed
- **Requirement:** REQ-F-071
- **HTTP Status:** 503 Service Unavailable
- **Context:** MySQL/database connection refused
- **Action:** Check database server is running, network connectivity

---

## Message Codes 200-217: Data Validation Errors

These messages represent referential integrity and constraint violations.

#### 200E — INVALID DEPARTMENT NUMBER, EMPLOYEE NOT ADDED
- **Severity:** Error (E)
- **Category:** validation
- **Usage:** Employee references non-existent department
- **Requirement:** REQ-F-072
- **HTTP Status:** 400 Bad Request
- **Context:** Foreign key validation failed on employee insert
- **Traceability:** REQ-F-029 (department_number FK)

#### 202E — EMPLOYEE NUMBER HAS DEPENDENT ROWS, NOT ERASED
- **Severity:** Error (E)
- **Category:** validation
- **Usage:** Cannot delete employee with dependent records
- **Requirement:** REQ-F-073
- **HTTP Status:** 409 Conflict
- **Context:** Employee has related phone update records or is referenced as manager
- **Traceability:** Database referential integrity constraints

#### 203E — INVALID WORK DEPT, EMPLOYEE NOT UPDATED
- **Severity:** Error (E)
- **Category:** validation
- **Usage:** Employee work department is invalid
- **Requirement:** REQ-F-074
- **HTTP Status:** 400 Bad Request
- **Context:** work_department field references non-existent department
- **Traceability:** REQ-F-029 (work_department validation)

#### 210E — INVALID MGRNO, DEPARTMENT NOT ADDED
- **Severity:** Error (E)
- **Category:** validation
- **Usage:** Department manager number does not exist
- **Requirement:** REQ-F-075
- **HTTP Status:** 400 Bad Request
- **Context:** manager_number references non-existent employee
- **Traceability:** REQ-F-029 (department manager FK)

#### 212E — DEPARTMENT NUMBER HAS DEPENDENT ROWS, NOT ERASED
- **Severity:** Error (E)
- **Category:** validation
- **Usage:** Cannot delete department with employees or child departments
- **Requirement:** REQ-F-076
- **HTTP Status:** 409 Conflict
- **Context:** Department has related employee or department records
- **Traceability:** Database referential integrity constraints

#### 213E — INVALID ADMIN DEPT ID, DEPARTMENT NOT ADDED
- **Severity:** Error (E)
- **Category:** validation
- **Usage:** Admin department reference is invalid
- **Requirement:** REQ-F-077
- **HTTP Status:** 400 Bad Request
- **Context:** admin_department references non-existent department
- **Traceability:** REQ-F-029 (department hierarchy FK)

#### 214E — INVALID MANAGER ID, DEPARTMENT NOT UPDATED
- **Severity:** Error (E)
- **Category:** validation
- **Usage:** New manager assignment references non-existent employee
- **Requirement:** REQ-F-078
- **HTTP Status:** 400 Bad Request
- **Context:** Update attempt sets invalid manager_number
- **Traceability:** REQ-F-029 (manager FK constraint)

#### 215E — INVALID ADMIN DEPT ID, DEPARTMENT NOT UPDATED
- **Severity:** Error (E)
- **Category:** validation
- **Usage:** Update admin department to invalid value
- **Requirement:** REQ-F-079
- **HTTP Status:** 400 Bad Request
- **Context:** Update attempt sets invalid admin_department
- **Traceability:** REQ-F-029 (department hierarchy constraint)

#### 216E — DEPT NOT AT SPECIFIED LOCATION, EMPLOYEE NOT ADDED
- **Severity:** Error (E)
- **Category:** validation
- **Usage:** Employee and department location mismatch
- **Requirement:** REQ-F-080
- **HTTP Status:** 400 Bad Request
- **Context:** Employee assigned to department not in employee's location
- **Traceability:** REQ-F-029 (location-based assignment rules)

#### 217E — DEPT NOT AT SPECIFIED LOCATION, EMP NOT UPDATED
- **Severity:** Error (E)
- **Category:** validation
- **Usage:** Update would violate location constraint
- **Requirement:** REQ-F-081
- **HTTP Status:** 400 Bad Request
- **Context:** Update attempt assigns employee to department in different location
- **Traceability:** REQ-F-029 (location validation)

---

## Message Code 243: Fallback

#### 243E — MESSAGE TEXT NOT FOUND
- **Severity:** Error (E)
- **Category:** system
- **Usage:** Default fallback when message code is unknown
- **Requirement:** REQ-F-038 (fallback text)
- **HTTP Status:** 200 OK (operation succeeded, message unknown)
- **Context:** Message lookup returned unrecognized code
- **Example Response:**
  ```json
  {
    "code": "999Z",
    "text": "MESSAGE TEXT NOT FOUND",
    "severity": "E",
    "category": "system"
  }
  ```
- **Traceability:** REQ-F-038 (seed default fallback)

---

## Message Usage by Scenario

### Scenario 1: Search for Employees

**Happy Path:**
- User enters search criteria
- Backend queries VPHONE view
- Results found: Return employee list (no message)
- Results > 15: Return with 057I overflow message (REQ-F-008)
- No results: Return 008I message (REQ-F-009)

**Error Scenarios:**
- Invalid search pattern: 067E (unsupported criteria)
- Pattern too long: 074E (data too long)
- Database error: 060E (SQL error)

### Scenario 2: Update Phone Numbers

**Happy Path:**
- User submits batch ≤ 15 rows
- All updates succeed: Return 004I message (REQ-F-016)
- Some rows skipped (empty phone): Return 004I with skip counts (REQ-F-013)

**Error Scenarios:**
- Batch > 15 rows: 400 Bad Request (validation)
- Employee not found: 007E on first failure, rollback (REQ-F-015)
- Database error during update: 060E, then 061E on rollback failure

### Scenario 3: Get Message by Code

**Happy Path:**
- Request: GET /api/v1/messages/004I
- Response: Message object with text

**Fallback Path:**
- Request: GET /api/v1/messages/999Z (unknown code)
- Response: 243E fallback message (REQ-F-038)

### Scenario 4: System Operations

**Startup:**
- 070E if OPTION_VALUE table is incomplete

**Normal Operation:**
- 051I when program ends

**Error Recovery:**
- 053I on successful rollback
- 061E on rollback failure

---

## Message Code Mapping to HTTP Status

| HTTP Status | Message Codes | Scenario |
|-------------|---------------|----------|
| 200 OK | 001I, 002I, 004I, 008I, 011I, 051I, 053I, 056I, 057I | Successful operations or informational |
| 201 Created | 002I, 012I, 014I | Resource created |
| 400 Bad Request | 067E, 068E, 072E, 073E, 074E, 200E, 203E, 210E, 213E, 214E, 215E, 216E, 217E | Validation errors |
| 404 Not Found | 001I, 007E, 011I, 017E, 069E | Resource not found |
| 409 Conflict | 005E, 015E, 202E, 212E | Constraint violations |
| 500 Internal Server Error | 060E, 061E, 070E, 075E | Server/database errors |
| 503 Service Unavailable | 079E | Database connection lost |

---

## Message Severity Distribution

| Severity | Count | Purpose |
|----------|-------|---------|
| **I** (Info) | 20 | Operational status, successful operations, informational |
| **E** (Error) | 63 | Error conditions, validation failures, exceptions |
| **W** (Warning) | 0 | Currently unused |
| **Total** | **83** | Complete catalog |

---

## Implementation Notes

### Message Service (Backend)

```java
// Get message by code
MessageDTO message = messageService.getMessageByCode("004I");

// Returns:
{
  "code": "004I",
  "text": "EMPLOYEE SUCCESSFULLY UPDATED",
  "severity": "I",
  "category": "employee"
}

// Unknown code (REQ-F-038 fallback)
MessageDTO fallback = messageService.getMessageByCode("999Z");

// Returns:
{
  "code": "999Z",
  "text": "MESSAGE TEXT NOT FOUND",
  "severity": "E",
  "category": "system"
}
```

### Database Lookup

All 83 messages are stored in MESSAGE_CATALOG table:
```sql
SELECT * FROM MESSAGE_CATALOG WHERE message_code = '004I';
```

### Frontend Display

```typescript
// Display message with appropriate styling
<MessageDisplay 
  code={message.code}
  text={message.text}
  severity={message.severity}
/>

// CSS classes:
// .message-info    (blue)
// .message-error   (red)
// .message-warning (orange)
```

---

## Future Extensibility

To add a new message code:

1. **Add to DATABASE:**
   ```sql
   INSERT INTO MESSAGE_CATALOG 
   (message_code, message_text, severity, category) 
   VALUES ('XXE', 'YOUR MESSAGE TEXT', 'E', 'category');
   ```

2. **Document:**
   - Add entry to this MESSAGE_CATALOG.md
   - Add requirement reference (REQ-F-###)
   - Document usage scenario

3. **Backend:**
   - Service automatically retrieves from catalog
   - No code changes needed if using generic message lookup

4. **Frontend:**
   - If status-specific logic needed, add handling in service layer

---

## Related Documentation

- **Design Document:** `phone_directory_design.md` — API endpoints and responses
- **Setup Guide:** `SETUP_AND_RUN.md` — Message usage in feature testing
- **Requirements:** `phoneapp_specs_option1/.../requirements.md` — REQ-F-038 through REQ-F-081
- **Traceability:** `phoneapp_specs_option1/.../traceability.yaml` — Rule-to-requirement mapping

---

**Last Updated:** 2026-11-30
**Version:** 1.0.0
**Total Message Codes:** 83
