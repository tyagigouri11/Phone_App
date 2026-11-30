# Design Review: Employee Phone Directory Management

**Review Date**: 2026-10-05
**Design Document**: phone_directory_design.md
**Requirements Document**: requirements.md (93 captured requirements)
**Traceability Matrix**: traceability.yaml

---

## Executive Summary

The design document provides a comprehensive technical specification for modernizing the legacy Employee Phone Directory Management system from COBOL/CICS/DB2 to Java/Spring Boot/React/MySQL. However, **10 findings** (3 HIGH, 7 MEDIUM) block implementation. These are primarily **unverified assumptions about behavior** (e.g., message codes that don't match documentation), **ambiguous error handling rules**, and **incomplete schema coverage**. No design decisions conflict with fundamental requirements, but clarification is needed before coding begins.

---

## Findings

### 1. HIGH: Message Catalog Incomplete — Design Claims 83 Messages, Provides Only 44

**Severity**: HIGH
**Location**: Section 6 (Message Catalog), INSERT statement
**Problem**: 
The design states "83 message codes across four categories" (REQ-F-038 through REQ-F-081) but provides only 44 explicit INSERT statements. The traceability matrix confirms 93 captured requirements total, but the message codes section is incomplete. Requirements REQ-F-039 through REQ-F-081 (43 requirements) specify individual message codes, but the design INSERT statement stops at code `217E`, then abruptly ends with a single legacy code `243E` without explanation.

**Examples of Missing Mappings**:
- REQ-F-057 specifies code `060E` text as "SQL ERROR, RETURN CODE IS:" — this is included in the INSERT
- REQ-F-065, REQ-F-066, REQ-F-068, REQ-F-070 specify codes `069E`, `070E`, `072E`, `073E` — these ARE included
- BUT: The INSERT statement does not explicitly verify completeness against all 43 message requirements

**What Must Be Clarified**:
1. Is the message catalog complete (all 83 codes), or is `243E` a placeholder? 
2. Are codes 006E and 016E (erase-operation failures) intentionally excluded (marked not_applicable in traceability), or should they be included?
3. What is the significance of the gap between 217E and 243E?

**Fix**:
Provide a complete, verified message table that explicitly maps:
- All 43 message requirements (REQ-F-039 through REQ-F-081) to their codes and text
- Codes 006E and 016E if they apply; document their exclusion if not
- Fill the gap between 217E and 243E with explicit message codes or document why it exists

**Example of Corrected Section**:
```sql
-- Explicitly map all message codes to requirements
INSERT INTO MESSAGE_CATALOG (message_code, message_text, severity, category, requirement_id) VALUES
-- Employee messages
('001I', 'EMPLOYEE NOT FOUND', 'I', 'employee', 'REQ-F-039'),
('002I', 'EMPLOYEE SUCCESSFULLY ADDED', 'I', 'employee', 'REQ-F-040'),
...
('217E', 'DEPT NOT AT SPECIFIED LOCATION, EMP NOT UPDATED', 'E', 'department', 'REQ-F-081'),
-- [Gap: document which codes exist between 217E and 243E]
('243E', '[PURPOSE TBD]', 'E', 'system', '[REQUIREMENT TBD]');

-- Verification query to confirm all 83 codes are present:
SELECT COUNT(*) FROM MESSAGE_CATALOG; -- Should return 83
```

**Traceability**: REQ-F-038 (fallback mechanism), REQ-F-039 through REQ-F-081 (all message codes)

---

### 2. HIGH: Ambiguous Search Mode Selection Logic — Blank Substitution Timing Unclear

**Severity**: HIGH
**Location**: Section 2.1 (GET /api/v1/employees/search), "Search Mode Selection Logic" and REQ-F-003, REQ-F-004, REQ-F-005, REQ-F-006
**Problem**: 
The design states both in the endpoint description and in multiple component examples that blank input is substituted with `%` **before** mode selection. However, the actual mode-selection rules depend on whether the last-name pattern **contains** `%` after substitution. This creates a logical contradiction:

1. **If blank → "%"** (REQ-F-003, REQ-F-004), then blank input becomes `%`
2. **Then check if `%` is present** (REQ-F-005) → always true for blank input
3. **Result**: Blank input always triggers pattern-match mode, never exact-match mode

**Specific Ambiguity**:
> "If `lastNamePattern == "*"`: retrieve all employees (REQ-F-002)"
> 
> "If `lastNamePattern` contains "%": pattern search on both last and first name (REQ-F-005)"
> 
> "Otherwise: exact last-name search with first-name pattern (REQ-F-006)"

What is the actual precedence? Does "*" bypass the blank substitution? The requirements read:
- REQ-F-003: "When the user's last-name search input **is blank**, the system shall **substitute** an all-wildcard value"
- REQ-F-002: "When the user's last-name search input (`NameSearchInput.last_name_input`) **is the wildcard sentinel** (`*`), ..."

**Question**: Are these **before or after** substitution? The design doesn't clarify the execution order.

**What Must Be Clarified**:
1. What is the actual execution order: (a) check for "*" first, (b) then substitute blanks, (c) then check for "%"? OR (a) substitute blanks, (b) check for "*", (c) check for "%"?
2. Can the user input the literal string `%` as a search pattern? If so, does it get replaced with blank (per REQ-F-005)?
3. Should "*" be case-insensitive or case-sensitive?

**Fix**:
Provide a **pseudocode algorithm** that specifies the exact execution sequence:

```pseudocode
INPUT: lastNameInput, firstNameInput

// Step 1: Exact string matching
IF lastNameInput == "*" (case-sensitive) THEN
  MODE = ALL_EMPLOYEES
  RETURN

// Step 2: Blank substitution (if input is literally empty string)
IF lastNameInput.trim() == "" THEN
  lastNameInput = "%%%%%%" // 15 blanks represented as %
IF firstNameInput.trim() == "" THEN
  firstNameInput = "%%%%" // 12 blanks represented as %

// Step 3: Check for wildcard pattern
IF lastNameInput contains "%" THEN
  MODE = PATTERN_SEARCH
  // Replace all "%" with blanks in SQL binding
ELSE
  MODE = EXACT_LAST_NAME_SEARCH

EXECUTE QUERY based on MODE
```

**Traceability**: REQ-F-002, REQ-F-003, REQ-F-004, REQ-F-005, REQ-F-006

---

### 3. HIGH: Phone Update Transaction Semantics Undefined — Success Criteria Ambiguous

**Severity**: HIGH
**Location**: Section 2.2 (POST /api/v1/employees/phone-update), Validation Rules and Implementation Details
**Problem**: 
REQ-F-013 and REQ-F-015 define two failure modes:
- **Skip silently** when new phone number is empty (REQ-F-013)
- **Halt immediately** when employee is not found (REQ-F-015)

But the design does NOT specify:
1. **Transaction boundaries**: Is the entire batch atomic? Or can some rows persist while others are skipped?
2. **Partial success semantics**: If rows 1-3 succeed, row 4 is skipped (empty phone), and row 5 fails (employee not found), what is the final state? Are rows 1-3 persisted or rolled back?
3. **HTTP status code**: The endpoint returns HTTP 200 on error (per the example response with status = "error"). Is this correct, or should it return 400 or 409 for validation failures?
4. **"Skipped" rows**: Do they consume one of the 15-row batch limit? The design says "maximum 15 rows per batch" but doesn't clarify if skipped rows count toward the limit.

**Current Design Statement** (Ambiguous):
> "Transaction: batch succeeds or fails atomically (rollback on error, REQ-F-015)"
> "Skipped rows do not halt processing; failures do (REQ-F-013, REQ-F-015)"

These two statements are contradictory if "batch atomic" means all-or-nothing. If rows are skipped and others succeed, the batch is **not** atomic in the ACID sense.

**What Must Be Clarified**:
1. Define **atomic transaction boundary**: (a) Entire batch is one transaction (all-or-nothing), OR (b) Each row is independent?
2. If (b), specify the HTTP status code and response structure for each scenario:
   - All 15 rows succeed → HTTP 200
   - 10 rows succeed, 3 skipped, 2 fail → HTTP ? (200 / 400 / 409?)
   - 0 rows succeed, 5 fail → HTTP ? (200 / 400 / 409?)
3. Clarify: Do skipped rows **count** toward the 15-row batch limit?

**Fix**:
Choose one semantic and document it explicitly:

**Option A: Row-Level Transaction (Recommended for Batch Updates)**
```
Each row is processed independently.
- Empty phone number: SKIP (do not update database, do not error)
- Employee not found: ERROR (do not update database, halt batch, return error)
- Success: UPDATE and persist immediately

HTTP Response:
- If any row fails: HTTP 200 with status="error", detail for failed row, details for prior successes
- If all rows skip or succeed: HTTP 200 with status="success" or "partial_success"

Batch Limit: Skipped rows do NOT count toward the 15-row limit; only submitted rows count.
```

**Option B: Atomic Transaction (All-or-Nothing)**
```
Entire batch is one transaction.
- If any row fails: ROLLBACK everything, return HTTP 409 Conflict
- If all rows skip or succeed: COMMIT, return HTTP 200

Batch Limit: All 15 rows consume the limit, regardless of skip/fail.
```

Recommend **Option A** for user experience (partial success feedback); document the choice clearly.

**Traceability**: REQ-F-012, REQ-F-013, REQ-F-015

---

### 4. MEDIUM: Pagination Semantics Unclear — Limit Exceeding 15 Not Addressed

**Severity**: MEDIUM
**Location**: Section 2.1 (GET /api/v1/employees/search), Parameters section
**Problem**: 
The endpoint definition states:
> `limit: integer optional default=15, max=15 (REQ-F-008 overflow indicator)`

This suggests the limit is capped at 15, enforced server-side. However:
1. **What happens if the client submits `limit=100`?** Does the server silently cap it to 15, or return an error?
2. **Is the cap enforced at the HTTP endpoint layer or in the service layer?** The design shows validation in `EmployeeSearchRequestDTO` but doesn't specify the error response.

**Current Design** (Incomplete):
The DTO shows `@Max(15)` but no error message or HTTP status code is specified.

**What Must Be Clarified**:
1. What HTTP status and response body should be returned if the client submits `limit > 15`?

**Fix**:
Document the validation error response:

```json
// If client submits limit > 15:
HTTP 400 Bad Request
{
  "status": "error",
  "code": "VALIDATION_ERROR",
  "message": "limit must not exceed 15",
  "detail": {
    "field": "limit",
    "value": 100,
    "constraint": "max(15)"
  }
}
```

And clarify in the code:
```java
@Min(1)
@Max(15)
@JsonProperty(value = "limit")
private Integer limit = 15; // REQ-F-008: overflow check at 15 rows

// Validation error handler in GlobalExceptionHandler:
@ExceptionHandler(MethodArgumentNotValidException.class)
public ResponseEntity<?> handleValidationError(MethodArgumentNotValidException ex) {
  // Return 400 with validation error details
}
```

**Traceability**: REQ-F-008

---

### 5. MEDIUM: Message Retrieval Fallback Behavior Incorrect for HTTP Status

**Severity**: MEDIUM
**Location**: Section 2.3 (GET /api/v1/messages/{code}), "Not Found Response"
**Problem**: 
The design specifies:
> ```json
> // Not Found Response (REQ-F-038 Fallback):
> {
>   "status": "success",
>   "data": {
>     "code": "999Z",
>     "text": "MESSAGE TEXT NOT FOUND",
>     ...
>   }
> }
> ```

**Issue**: REQ-F-038 states the fallback should be returned when an **unknown code** is supplied. However, the design returns HTTP 200 OK with "MESSAGE TEXT NOT FOUND". This violates HTTP semantics:
- **HTTP 200 OK** should indicate the resource was found and returned successfully
- **HTTP 404 Not Found** should indicate the resource does not exist
- **HTTP 200 with fallback text** is confusing: is the message found or not?

The legacy behavior (returning the same status for found and not-found) doesn't map cleanly to REST conventions. The design should clarify the intended behavior.

**What Must Be Clarified**:
1. Should the endpoint return HTTP 200 or HTTP 404 when the message code is not in the catalog?
2. If HTTP 200, clarify: does returning "MESSAGE TEXT NOT FOUND" count as a successful retrieval?

**Fix**:
Choose one semantic and document it:

**Option A: Always Return HTTP 200 (Legacy Semantics)**
```json
// Message found:
HTTP 200 OK
{
  "status": "success",
  "data": { "code": "001I", "text": "EMPLOYEE NOT FOUND", ... }
}

// Message not found:
HTTP 200 OK
{
  "status": "success",
  "data": { "code": "999Z", "text": "MESSAGE TEXT NOT FOUND", "severity": "E", "category": "system" }
}
```

**Option B: Return HTTP 200 for Found, HTTP 404 for Not Found (REST Semantics)**
```
// Message found:
HTTP 200 OK
{ "status": "success", "data": { "code": "001I", "text": "EMPLOYEE NOT FOUND", ... } }

// Message not found:
HTTP 404 Not Found
{ "status": "error", "code": "MESSAGE_NOT_FOUND", "text": "No message catalog entry for code: 999Z" }
```

**Recommend**: Option B (HTTP 404 for not found) for clarity, unless legacy clients require HTTP 200 for all cases.

**Traceability**: REQ-F-038

---

### 6. MEDIUM: Referential Integrity Conflict — Department Manager Self-Reference Risk

**Severity**: MEDIUM
**Location**: Section 1 (Database Schema), DEPARTMENT table
**Problem**: 
The DEPARTMENT table has a foreign key to EMPLOYEE (manager_number), and the EMPLOYEE table has a foreign key to DEPARTMENT (department_number):

```sql
-- DEPARTMENT table:
CONSTRAINT fk_department_manager 
    FOREIGN KEY (manager_number) REFERENCES EMPLOYEE(employee_number)
    ON DELETE SET NULL ON UPDATE CASCADE

-- EMPLOYEE table:
CONSTRAINT fk_employee_department 
    FOREIGN KEY (department_number) REFERENCES DEPARTMENT(department_number)
    ON DELETE RESTRICT ON UPDATE CASCADE
```

**Problem**: This creates a **circular dependency**. Example scenario:
1. Insert DEPARTMENT D1 with manager_number = NULL (allowed)
2. Insert EMPLOYEE E1 with department_number = D1
3. Update EMPLOYEE E1 to set manager_number = E1 (self-reference, allowed)
4. Update DEPARTMENT D1 to set manager_number = E1 (now E1 manages D1)
5. Try to delete EMPLOYEE E1 → FK constraint blocks it (RESTRICT)
6. Try to delete DEPARTMENT D1 → succeeds (manager_number SET NULL)
7. E1 is now "stranded" (exists but manages no department; department D1 exists but no manager)

**Is this acceptable?** The design doesn't specify business rules about manager-employee-department relationships.

**What Must Be Clarified**:
1. Is a manager required for all departments? (If yes, should manager_number be NOT NULL?)
2. Can an employee be their own manager? (If not, add a CHECK constraint)
3. What is the deletion precedence: Can you delete an employee if they manage a department?
4. Should cascading deletes be used somewhere to maintain consistency?

**Fix**:
Add explicit business rules and constraints:

```sql
-- Option 1: Manager is optional (current), but document the orphan risk
ALTER TABLE DEPARTMENT ADD CONSTRAINT check_manager_not_null
CHECK (manager_number IS NOT NULL OR admin_department IS NOT NULL);
-- OR

-- Option 2: Prevent self-management (safest)
ALTER TABLE DEPARTMENT ADD CONSTRAINT check_no_self_management
CHECK (manager_number != 'SELF' OR manager_number IS NULL);
-- (This requires application-level enforcement since SQL can't compare to employee_number directly)

-- Document the deletion semantics:
-- When deleting EMPLOYEE: 
--   1. Check if employee manages any departments (REQ-F-073 "EMPLOYEE NUMBER HAS DEPENDENT ROWS")
--   2. If yes, block deletion or cascade set manager_number = NULL
-- When deleting DEPARTMENT:
--   1. If manager_number is set, verify consistency
```

**Traceability**: REQ-F-029 (department info), REQ-F-073 (dependent rows)

---

### 7. MEDIUM: DTOs Missing Constructor/Mapper Methods — Implementation Ambiguity

**Severity**: MEDIUM
**Location**: Section 3 (Entity Models and DTOs), EmployeeDTO and other DTOs
**Problem**: 
DTOs are defined with `@Data`, `@AllArgsConstructor`, `@NoArgsConstructor`, `@Builder` Lombok annotations, but the design does **not** specify:
1. **Who calls the builders?** Service layer? Controller? Repository?
2. **Are there validation methods that must be called after construction?**
3. **Are DTOs marshaled/unmarshaled by Jackson?** The design assumes it but doesn't specify Jackson configuration (e.g., `@JsonProperty` for camelCase/snake_case mapping).

**Example**:
```java
// Design shows this:
@Data
@Builder
public class EmployeeDTO { ... }

// But doesn't answer:
// - Should the service do EmployeeDTO.fromEntity(employee) or new EmployeeDTO(...)?
// - Should the controller use a mapper library (MapStruct) or manual mapping?
// - Should DTOs validate their own state?
```

**Risk**: Implementer might choose different patterns, leading to inconsistent code.

**What Must Be Clarified**:
1. What is the mapping strategy from entities to DTOs? (Service layer? Mapper library? Constructor?)
2. Should DTOs validate their own state, or only controllers?

**Fix**:
Specify the mapping pattern explicitly:

```java
// Option 1: Static factory method (shown in design, good)
public static EmployeeDTO fromEntity(Employee employee) {
  return EmployeeDTO.builder()
    .employeeNumber(employee.getEmployeeNumber())
    .lastName(employee.getLastName())
    // ... all fields
    .build();
}

// Option 2: MapStruct mapper (more scalable for many DTOs)
@Mapper(componentModel = "spring")
public interface EmployeeMapper {
  EmployeeDTO toDTO(Employee employee);
  Employee toEntity(EmployeeDTO dto);
}

// In service:
@Service
@RequiredArgsConstructor
public class EmployeeService {
  private final EmployeeRepository repo;
  private final EmployeeMapper mapper; // Injected
  
  public EmployeeDTO search(...) {
    Employee emp = repo.find(...);
    return mapper.toDTO(emp); // Recommended
  }
}
```

**Add to design**:
```
Section 3 Addendum: DTO Mapping Strategy
---
All entity-to-DTO mappings use the static factory method pattern (e.g., EmployeeDTO.fromEntity(employee)).
All DTO-to-entity mappings are performed by the service layer before persistence.
Jackson is configured to use camelCase property names; SQL columns use snake_case.
```

**Traceability**: REQ-F-010, REQ-F-016 (response marshaling)

---

### 8. MEDIUM: Error Handling in SearchForm Component — Unspecified Logging

**Severity**: MEDIUM
**Location**: Section 4 (Frontend), SearchForm Component
**Problem**: 
The SearchForm component in React captures and submits criteria but doesn't specify how errors from the HTTP request are handled or logged. The code shows:

```typescript
const handleSearch = () => {
  // ... build criteria
  onSearch(criteria);  // <-- No error handler shown
};
```

**What if the API returns an error?** The design doesn't show error handling in components or specify whether errors should be logged to console, sent to a logging service, or displayed to the user.

**What Must Be Clarified**:
1. What error handling is required in React components?
2. Should API errors be logged to a backend logging service, or console only?
3. Should users see the full error message, or a user-friendly message?

**Fix**:
Show error handling in component examples:

```typescript
const handleSearch = async () => {
  const criteria: SearchCriteria = { ... };
  try {
    await onSearch(criteria);
  } catch (error) {
    // Log error
    console.error('Search failed:', error);
    // Send to logging service
    logger.logError('SearchForm.handleSearch failed', error, { criteria });
    // Show user message (delegated to parent via callback)
    onError?.(error);
  }
};
```

Add a note to Section 4:
```
Error Handling Strategy:
- All API calls in React components MUST have try/catch blocks.
- Errors are logged to console (dev) and backend logging service (prod).
- Error messages are displayed via MessageDisplay component (REQ-F-038).
```

**Traceability**: REQ-F-034, REQ-F-035 (error reporting)

---

### 9. MEDIUM: OpenAPI/Swagger Specification Missing — API Discoverability

**Severity**: MEDIUM
**Location**: Section 2 (REST API Endpoints)
**Problem**: 
The design defines four REST endpoints but provides no OpenAPI/Swagger specification. This makes it difficult for:
1. Frontend developers to generate type-safe clients
2. QA to test with API tools
3. External integrators to understand the API contract
4. Version control to detect breaking changes

**What Must Be Clarified**:
1. Should an OpenAPI 3.0 specification be generated from code (SpringDoc-OpenAPI) or manually maintained?

**Fix**:
Add a note to Section 2:
```
Section 2 Addendum: API Specification
---
The backend MUST expose a Swagger/OpenAPI 3.0 specification at /api/v1/swagger-ui.html.
Add springdoc-openapi-ui dependency and annotate endpoints with @Operation, @ApiResponse.

Example:
@GetMapping("/search")
@Operation(summary = "Search employees by name", tags = {"Employee"})
@ApiResponse(responseCode = "200", description = "Search results", content = ...)
@ApiResponse(responseCode = "400", description = "Invalid search criteria")
public ResponseEntity<EmployeeSearchResponseDTO> search(EmployeeSearchRequestDTO request) { ... }
```

**Traceability**: REQ-F-003 through REQ-F-010 (API contract)

---

### 10. MEDIUM: Database Connection Pooling Configuration Missing

**Severity**: MEDIUM
**Location**: Section 7 (Architecture), "Backend: Java 11+ with Spring Boot 2.6+"
**Problem**: 
The design specifies Spring Boot and MySQL but does not define:
1. Connection pool size (HikariCP default is 10; insufficient for concurrent batch updates)
2. Connection timeout settings
3. How REQ-F-071 ("CONNECTION TO DB2 NOT ESTABLISHED") maps to connection failures in Spring Boot

**What Must Be Clarified**:
1. What is the minimum and maximum connection pool size for expected load?
2. What timeout thresholds trigger REQ-F-079 error?

**Fix**:
Add to Section 7 (Architecture):
```
Database Connection Configuration:
- Use HikariCP (default in Spring Boot)
- Configuration (application.yml):
  spring.datasource.hikari.maximum-pool-size=20  # for concurrent batch updates
  spring.datasource.hikari.connection-timeout=10000  # 10 seconds
  spring.datasource.hikari.idle-timeout=600000      # 10 minutes
  spring.datasource.hikari.max-lifetime=1800000     # 30 minutes
  
When connection pool is exhausted:
- Retry with exponential backoff (up to 3 attempts)
- If all retries fail, return HTTP 503 Service Unavailable with message code 079E
```

**Traceability**: REQ-F-034, REQ-F-035 (error handling), REQ-F-071 (no DB connection)

---

## Verified Assumptions

The following design assumptions were verified against requirements and source code:

1. **Search Mode Precedence (Partial)**: 
   - ✅ REQ-F-002 specifies "*" retrieves all employees (confirmed in requirements)
   - ✅ REQ-F-005, REQ-F-006 define pattern and exact search modes (confirmed)
   - ⚠️ **Timing of blank substitution vs. mode selection unverified** (Finding #2)

2. **Message Catalog Table**:
   - ✅ REQ-F-038 through REQ-F-081 require 44 message code specifications (confirmed in requirements: REQ-F-039 through REQ-F-081)
   - ⚠️ **Total count of 83 messages unverified** (Finding #1 — only 44 shown in design)

3. **Phone Update Batch Limit**:
   - ✅ REQ-F-012 specifies "up to fifteen" rows (confirmed: "REQ-F-012: The system shall accept a submitted batch of up to fifteen phone-number change rows")
   - ✅ REQ-F-013 skip empty phone numbers (confirmed)
   - ⚠️ **Transaction atomicity unverified** (Finding #3)

4. **Overflow Indicator**:
   - ✅ REQ-F-008 specifies 15-row limit and overflow message "057I" (confirmed in requirements and INSERT statement)

5. **Foreign Key Referential Integrity**:
   - ✅ EMPLOYEE and DEPARTMENT foreign keys are defined (confirmed in DDL)
   - ⚠️ **Circular dependency risk not addressed** (Finding #6)

6. **REST Endpoint Structure**:
   - ✅ Four endpoints (search, update, messages, full directory) map to requirements (confirmed)
   - ⚠️ **HTTP status codes for error cases not fully specified** (Finding #5)

---

## Unverified/Wrong Assumptions

The following assumptions in the design lack verification or contradict the requirements:

1. **Message Catalog Count**: 
   - **Design Claim**: "83 message codes" in Section 6
   - **Requirement Basis**: 44 message codes explicitly specified (REQ-F-039 through REQ-F-081)
   - **Discrepancy**: Design provides 44 explicit codes + placeholder "243E"; claims 83 total. Traceability matrix shows 93 captured requirements, but only 44 are message code specifications.
   - **Status**: WRONG or INCOMPLETE (Finding #1)

2. **Phone Update Transaction Semantics**:
   - **Design Claim**: "batch succeeds or fails atomically (rollback on error)" AND "Skipped rows do not halt processing; failures do"
   - **Requirement Basis**: REQ-F-013 (skip), REQ-F-015 (halt)
   - **Contradiction**: "Atomic" and "skip some rows" are mutually exclusive in ACID terms.
   - **Status**: UNVERIFIED / CONTRADICTORY (Finding #3)

3. **Search Mode Execution Order**:
   - **Design Claim**: "Blank input is substituted with '%' before mode selection"
   - **Requirement Basis**: REQ-F-002 (check for "*"), REQ-F-003 (substitute blank), REQ-F-005 (check for "%")
   - **Ambiguity**: Unclear which step runs first if input is "*" after substitution becomes "%"
   - **Status**: UNVERIFIED / AMBIGUOUS (Finding #2)

4. **HTTP Status Codes**:
   - **Design Claim**: Message retrieval returns HTTP 200 for both found and not-found (REQ-F-038)
   - **Issue**: HTTP 200 semantics expect successful retrieval; returning "MESSAGE TEXT NOT FOUND" at HTTP 200 is misleading
   - **Status**: UNVERIFIED / VIOLATES HTTP SEMANTICS (Finding #5)

---

## Traceability Gaps

The design document does **not** explicitly map every requirement to implementation artifacts:

1. **REQ-F-021, REQ-F-023 through REQ-F-031, REQ-F-034 through REQ-F-036**: These batch reporting and error-handling requirements are from the legacy COBOL program and are not relevant to the interactive REST API. The traceability matrix marks them as "not_applicable" to the modernized system. **This is correct**, but the design should explicitly state which legacy requirements are not implemented.

2. **REQ-F-083 through REQ-F-093**: These are COBOL precompilation, binding, and runtime requirements. **Correctly marked not_applicable** in the modernized system.

**Recommendation**: Add a section in the design stating: "Legacy Requirements Not Applicable to Modernized System: REQ-F-021, REQ-F-023 through REQ-F-031 (batch reporting), REQ-F-034 through REQ-F-036 (legacy error handling), REQ-F-083 through REQ-F-093 (COBOL toolchain)."

---

## Missing Details

### 1. Database Initialization and Seeding

The design defines DDL for all tables but does **not** specify:
- Initial data for MESSAGE_CATALOG (INSERT statement incomplete)
- How to populate EMPLOYEE and DEPARTMENT test data
- Whether seed data should be in SQL scripts, CSV files, or Flyway migrations

**Recommendation**: Add a "Database Initialization" section with SQL scripts for test data.

### 2. API Input Validation Rules

The design specifies `@Max(15)` and `@NotBlank` annotations but does **not** specify:
- Max length for phone numbers, last names, first names
- Allowed characters (alphanumeric? spaces? hyphens?)
- SQL injection prevention (parameterized queries? Spring Data handles this, but should be stated)

**Recommendation**: Add a "Validation Rules" section with specific lengths and character sets.

### 3. Pagination Token Strategy

The design uses `offset` and `limit` for pagination but does **not** address:
- Performance implications of high offsets (e.g., offset=10000)
- Whether cursor-based pagination should be supported for large result sets
- Stability of results if data changes between page requests

**Recommendation**: Document pagination strategy and add a note about performance.

### 4. Frontend State Management

The design mentions React and Context API but does **not** specify:
- Redux or Zustand as alternatives?
- How search state persists across navigation?
- Authentication token storage?

**Recommendation**: Add a "Frontend State Management" section.

---

## Summary of Changes Requested

| Finding | Type | Severity | Action Required |
|---------|------|----------|-----------------|
| 1 | Incomplete message catalog | HIGH | Provide complete list of all 83 message codes OR clarify the discrepancy |
| 2 | Search mode selection timing | HIGH | Specify execution order of blank substitution and mode selection with pseudocode |
| 3 | Phone update transaction semantics | HIGH | Choose atomic vs. row-level transaction model and document HTTP status codes |
| 4 | Pagination limit validation | MEDIUM | Document error response for limit > 15 |
| 5 | Message retrieval HTTP semantics | MEDIUM | Choose HTTP 200 vs. HTTP 404 for not-found cases |
| 6 | Referential integrity circular dependency | MEDIUM | Specify business rules for manager-employee-department relationships |
| 7 | DTO mapping strategy | MEDIUM | Specify mapping pattern (static factory, MapStruct, or manual) |
| 8 | Error handling in React components | MEDIUM | Show try/catch and logging patterns in component examples |
| 9 | OpenAPI/Swagger specification | MEDIUM | Add directive to generate OpenAPI 3.0 spec from Spring Boot annotations |
| 10 | Database connection pooling | MEDIUM | Specify HikariCP configuration and connection failure handling |

---

## Recommendation

**VERDICT**: CHANGES_REQUESTED

The design is architecturally sound and covers all major functional areas. However, **three HIGH-severity findings** must be resolved before implementation:

1. **Message catalog discrepancy** (83 vs. 44 codes) must be clarified
2. **Search mode selection logic** must have pseudocode that specifies execution order
3. **Phone update transaction semantics** must be explicitly defined (atomic vs. row-level)

Additionally, **seven MEDIUM findings** should be addressed to avoid implementation ambiguity.

**Next Steps**:
1. Address all HIGH findings before code review
2. Address all MEDIUM findings before final QA sign-off
3. Create a "Clarifications" document that answers each finding with the chosen option
4. Update the design document with resolved findings and re-submit for approval

