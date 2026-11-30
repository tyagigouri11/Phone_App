# Employee Phone Directory Management — Requirements


## Global Preconditions

- All operations require valid input data and appropriate authorization.



## 1. Employee Name Search and Display
As a user of the employee phone directory, I want to search for employees by name so that I can find contact information for individuals or groups matching my search criteria.

### Requirements

REQ-F-001: [Event-driven] When the user submits a phone directory inquiry (`D8PT`), the system shall clear the output display area, reset the overflow indicator to not-overflowed, and capture the user's last-name and first-name search criteria.

REQ-F-002: [Event-driven] When the user's last-name search input (`NameSearchInput.last_name_input`) is the wildcard sentinel (`*`), the system shall retrieve every row from the phone data store (VPHONE) and copy each row's department name into the next available slot of the employee list result, continuing until the phone data store signals no more rows (`SQLCODE = 100`).

REQ-F-003: [Event-driven] When the user's last-name search input is blank, the system shall substitute an all-wildcard value (`%%%%%%%%%%%%%%%`) for the last-name field before determining the search mode.

REQ-F-004: [Event-driven] When the user's first-name search input is blank, the system shall substitute an all-wildcard value (`%%%%%%%%%%%%`) for the first-name field before querying.

REQ-F-005: [Event-driven] When the user's last-name input (after blank substitution) contains the wildcard character (`%`), the system shall replace all wildcard characters (`%`) with blanks in both the last-name and first-name values, then retrieve rows from the phone data store where last name and first name match the user's patterns, copy each matching row's department name into the next available slot of the employee list result, and continue until the phone data store returns no more matches (`SQLCODE = 100`).

REQ-F-006: [Event-driven] When the user's last-name input contains no wildcard character, the system shall retrieve rows from the phone data store where the last name exactly matches the user-supplied last name and the first name matches the user's first-name pattern, copy each matching row's department name into the next available slot of the employee list result, and continue until the phone data store returns no more matches (`SQLCODE = 100`).

REQ-F-007: [Event-driven] When any row is returned by any search mode, the system shall mark the paging flag as on.

REQ-F-008: [Event-driven] When the employee list result reaches fifteen rows (`ProgramControl.row_counter = 15`), the system shall set the overflow indicator to overflowed and place the overflow-notice message (`057I`) into the overflow error output area (`EmployeeListErrorOutput.error_message_output`).

REQ-F-009: [Unwanted] If no employee matches the user's search criteria (the phone data store returns no rows, `SQLCODE = 100`), the system shall retrieve the 'no rows found' informational message (`008I`), place its text into the error message area (`ErrorMessageInput.error_message_text`), and present the inquiry screen with the error message so the user can re-enter new search criteria.

REQ-F-010: [Event-driven] When the search produces at least one employee row, the system shall present the header page and employee detail page to the user as a paged display, and additionally present the overflow-notice page carrying the `057I` message only when the overflow indicator is on.


---


## 2. Employee Phone Number Update
As an operator, I want to submit a batch of up to fifteen employee phone-number changes so that the employee phone directory is updated and I am returned to the name-search screen to begin another lookup.

### Requirements

REQ-F-011: [Ubiquitous] The system shall prepare three search queries against the Phone data store (VPHONE): one that retrieves all entries, one that matches both last name and first name using pattern wildcards, and one that requires an exact last name with a wildcard first name, making the directory available for subsequent name-based searches.

REQ-F-012: [Ubiquitous] The system shall accept a submitted batch of up to fifteen phone-number change rows, where each row carries a new phone number and the employee number it applies to, and shall clear the status message field before processing so that no stale status text appears if no rows contain changes.

REQ-F-013: [Event-driven] When a submitted row's entered new-number length is zero, the system shall skip that row and take no further action for it.

REQ-F-014: [Event-driven] When a submitted row contains a new phone number for an employee, the system shall update the employee phone directory (VEMPLP) by setting the phone number (PHONENUMBER) for the matching employee number (EMPLOYEENUMBER).

REQ-F-015: [Unwanted] If an employee phone update does not complete successfully, the system shall retrieve the error message for identifier `'007E'` from the message service, display it in the error message area, and halt processing of all remaining rows in the batch.

REQ-F-016: [Event-driven] When an employee phone update completes successfully, the system shall retrieve the informational message for identifier `'004I'` from the message service and place it in the status message field, overwriting any previous success message.

REQ-F-017: [Event-driven] When all submitted phone-update rows have been processed without a failure, the system shall present the name-search screen with the confirmation message from the last successful update carried into the status area.


### Open Questions

OQ-001: The rules state the batch carries "up to fifteen" rows. Should the system enforce a hard maximum of fifteen rows and reject submissions exceeding that count, or silently ignore rows beyond fifteen? — Owner: business/product team

OQ-002: The data entity vocabulary maps VEMPLP as "Employee Pay data store," yet the phone number update is applied to it. Should phone number be stored in a dedicated phone directory entity separate from pay data, or is VEMPLP the authoritative store for employee phone numbers? — Owner: data architecture team


---


## 3. Employee Phone Directory Update and Reporting
As a batch operations team, I want employee phone directory requests processed from an input card stream so that phone numbers are updated in the employee data store and directory listings are produced in a report for each request.

**Restart/Recovery:** The bind-and-run phase and the program preparation phase each check whether any preceding step completed with a return code greater than 4; if so, those phases are skipped and the data stores are left unchanged.


#### Phone Directory Request Processing

### Requirements

REQ-F-018: [State-driven] While input cards remain available on the input card source, the system shall read each card into the work area and dispatch it for processing, stopping when the input is exhausted and the end-of-input indicator is set to `'N'`.

REQ-F-019: [Event-driven] When a card has been read and carries an action code, the system shall route list requests (`'L'`) to the listing handler, route update requests (`'U'`) to the telephone-update handler, and route any other action value to the invalid-request handler.

REQ-F-020: [Event-driven] When a card with action code `'U'` is dispatched to the telephone-update handler, the system shall update the phone column (`PHONENUMBER`) in the employee store (`VEMPLP`) to the card's new phone value (`NEWNO`) for the row whose key column (`EMPLOYEENUMBER`) matches the card's employee number (`ENO`).

REQ-F-021: [Event-driven] When an input request begins processing, the system shall write three heading lines to the report, starting on a new page.

REQ-F-022: [Event-driven] When a listing request is dispatched, the system shall substitute `'%'` for a blank last name, then invoke the full-directory listing when the last name is `'*'`, the generic listing when the last name contains any `'%'` character, or the specific listing otherwise.

REQ-F-023: [State-driven] While the full-directory retrieval is open and rows continue to be returned successfully (SQL return code = 0) from the phone data store (VPHONE), the system shall print each fetched row as a directory line; when the retrieval returns no rows at all (SQL return code = +100), the system shall write the no-employees-found message (`'008I'`) to the report via the message formatting service (`DSN8BC3`).

REQ-F-024: [State-driven] While the full-directory retrieval loop is active, the system shall print the current employee row and fetch the next row from the phone data store (VPHONE).

REQ-F-025: [State-driven] While the pattern retrieval is open and rows matching the supplied last-name and first-name patterns continue to be returned successfully (SQL return code = 0) from the phone data store (VPHONE), the system shall print each matching row as a directory line; when the retrieval returns no matching rows (SQL return code = +100), the system shall write the no-employees-found message (`'008I'`) to the report via the message formatting service (`DSN8BC3`).

REQ-F-026: [State-driven] While the pattern retrieval loop is active, the system shall print the current employee row and fetch the next matching row from the phone data store (VPHONE).

REQ-F-027: [State-driven] While the exact-last-name retrieval is open and rows matching the supplied last name and first-name pattern continue to be returned successfully (SQL return code = 0) from the phone data store (VPHONE), the system shall print each matching row as a directory line; when the retrieval returns no matching rows (SQL return code = +100), the system shall write the no-employees-found message (`'008I'`) to the report via the message formatting service (`DSN8BC3`).

REQ-F-028: [State-driven] While the exact-last-name retrieval loop is active, the system shall print the current employee row and fetch the next matching row from the phone data store (VPHONE).

REQ-F-029: [Event-driven] When an employee row has been fetched from any retrieval, the system shall compose a directory line from the employee's last name, first name, middle initial, telephone extension, employee number, department number, and department name, and write it to the report.

REQ-F-030: [Event-driven] When a telephone update request has been attempted, the system shall set the message code to the update-successful indicator (`'004I'`) when the update succeeded or to the update-failed indicator (`'007E'`) otherwise, obtain the message text via the message formatting service (`DSN8BC3`), and write the formatted message to the report.

REQ-F-031: [Unwanted] If the action code on an input request is neither `'L'` nor `'U'`, the system shall set the message code to the invalid-request indicator (`'068E'`), obtain the message text via the message formatting service (`DSN8BC3`), and write the formatted message to the report.

REQ-F-032: [Ubiquitous] The system shall define three retrieval modes against the phone data store (VPHONE): all employees, employees whose last and first names match wildcard patterns, and employees with an exact last name combined with a wildcard first name.

REQ-F-033: [Event-driven] When a directory request record is read with its indicator set to `'L'` for lookup, the system shall search the phone data store (VPHONE) on the supplied name pattern; when the indicator is `'U'` for update, the system shall apply the supplied telephone number (`'0002304265'`) to the matching directory entry.

REQ-F-034: [Event-driven] When an SQL error has been detected and must be reported, the system shall obtain the SQL-error message text for message code `'060E'` under application identifier `'DSN8BC3'`, combine it with the SQL return code, and append the diagnostic line to the error report.

REQ-F-035: [Event-driven] When the message formatting service (`DSN8BC3`) has completed its request for the SQL-error text and returned zero, the system shall print each accumulated error-text entry up to ten entries; when the service returned non-zero, the system shall request the format-error text for message code `'075E'` and append that diagnostic line to the error report.

REQ-F-036: [Event-driven] When the SQL return code following a rollback is available, the system shall select message code `'053I'` when the SQL return code is zero or `'061E'` otherwise, obtain the matching text from the message formatting service (`DSN8BC3`), and append the rollback-outcome line to the error report.

REQ-F-037: [Event-driven] When an accumulated error-text entry is selected for printing, the system shall append that entry as a single line to the error report.

REQ-F-038: [Ubiquitous] The system shall stamp the caller-supplied message code and module identifier onto the output record and seed the message text with the default `'MESSAGE TEXT NOT FOUND'` so that unrecognised codes return a visible fallback.

REQ-F-039: [Event-driven] When the message code equals `'001I'`, the system shall set the output message text to `'EMPLOYEE NOT FOUND'`.

REQ-F-040: [Event-driven] When the message code equals `'002I'`, the system shall set the output message text to `'EMPLOYEE SUCCESSFULLY ADDED'`.

REQ-F-041: [Event-driven] When the message code equals `'003I'`, the system shall set the output message text to `'EMPLOYEE SUCCESSFULLY ERASED'`.

REQ-F-042: [Event-driven] When the message code equals `'004I'`, the system shall set the output message text to `'EMPLOYEE SUCCESSFULLY UPDATED'`.

REQ-F-043: [Unwanted] If the message code equals `'005E'`, the system shall set the output message text to `'EMPLOYEE EXISTS ALREADY, ADD NOT DONE'`.

REQ-F-044: [Unwanted] If the message code equals `'007E'`, the system shall set the output message text to `'EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE'`.

REQ-F-045: [Event-driven] When the message code equals `'008I'`, the system shall set the output message text to `'NO EMPLOYEE FOUND IN TABLE'`.

REQ-F-046: [Event-driven] When the message code equals `'011I'`, the system shall set the output message text to `'DEPARTMENT NOT FOUND'`.

REQ-F-047: [Event-driven] When the message code equals `'012I'`, the system shall set the output message text to `'DEPARTMENT SUCCESSFULLY ADDED'`.

REQ-F-048: [Event-driven] When the message code equals `'013I'`, the system shall set the output message text to `'DEPARTMENT SUCCESSFULLY ERASED'`.

REQ-F-049: [Event-driven] When the message code equals `'014I'`, the system shall set the output message text to `'DEPARTMENT SUCCESSFULLY UPDATED'`.

REQ-F-050: [Unwanted] If the message code equals `'015E'`, the system shall set the output message text to `'DEPARTMENT EXISTS ALREADY, ADD NOT DONE'`.

REQ-F-051: [Unwanted] If the message code equals `'017E'`, the system shall set the output message text to `'DEPARTMENT DOES NOT EXIST, UPDATE NOT DONE'`.

REQ-F-052: [Event-driven] When the message code equals `'018I'`, the system shall set the output message text to `'CURRENT DEPARTMENT NOT FOUND'`.

REQ-F-053: [Unwanted] If the message code equals `'019E'`, the system shall set the output message text to `'NO HIGHER DEPARTMENT EXISTS'`.

REQ-F-054: [Event-driven] When the message code equals `'051I'`, the system shall set the output message text to `'PROGRAM ENDED'`.

REQ-F-055: [Event-driven] When the message code equals `'053I'`, the system shall set the output message text to `'ROLLBACK SUCCESSFUL, ALL UPDATES REMOVED'`.

REQ-F-056: [Event-driven] When the message code equals `'056I'`, the system shall set the output message text to `'NO MORE DATA TO DISPLAY'`.

REQ-F-057: [Unwanted] If the message code equals `'060E'`, the system shall set the output message text to `'SQL ERROR, RETURN CODE IS:'`.

REQ-F-058: [Unwanted] If the message code equals `'061E'`, the system shall set the output message text to `'ROLLBACK FAILED, RETURN CODE IS:'`.

REQ-F-059: [Unwanted] If the message code equals `'062E'`, the system shall set the output message text to `'AN OBJECT WAS NOT SELECTED'`.

REQ-F-060: [Unwanted] If the message code equals `'064E'`, the system shall set the output message text to `'INVALID DL/I STC-CODE ON GU MSG'`.

REQ-F-061: [Unwanted] If the message code equals `'065E'`, the system shall set the output message text to `'INVALID DL/I STC-CODE ON ISRT MSG'`.

REQ-F-062: [Unwanted] If the message code equals `'066E'`, the system shall set the output message text to `'UNSUPPORTED PFK OR LOGIC ERROR'`.

REQ-F-063: [Unwanted] If the message code equals `'067E'`, the system shall set the output message text to `'UNSUPPORTED SEARCH CRITERIA FOR OBJECT'`.

REQ-F-064: [Unwanted] If the message code equals `'068E'`, the system shall set the output message text to `'INVALID REQUEST, SHOULD BE ''L'' OR ''U'''`.

REQ-F-065: [Unwanted] If the message code equals `'069E'`, the system shall set the output message text to `'NO VALID SELECTIONS QUALIFY FOR THIS REQUEST'`.

REQ-F-066: [Unwanted] If the message code equals `'070E'`, the system shall set the output message text to `'VITAL DATA IS MISSING IN TABLE ''TOPTVAL'''`.

REQ-F-067: [Unwanted] If the message code equals `'072E'`, the system shall set the output message text to `'INVALID SELECTION ON SECONDARY SCREEN'`.

REQ-F-068: [Unwanted] If the message code equals `'073E'`, the system shall set the output message text to `'SPECIFIED LINE-NUMBER NOT FOUND IN PREVIOUS SCREEN'`.

REQ-F-069: [Unwanted] If the message code equals `'074E'`, the system shall set the output message text to `'DATA IS TOO LONG FOR SEARCH CRITERIA'`.

REQ-F-070: [Unwanted] If the message code equals `'075E'`, the system shall set the output message text to `'MESSAGE FORMAT ROUTINE ERROR, RETURN CODE IS:'`.

REQ-F-071: [Unwanted] If the message code equals `'079E'`, the system shall set the output message text to `'CONNECTION TO DB2 NOT ESTABLISHED'`.

REQ-F-072: [Unwanted] If the message code equals `'200E'`, the system shall set the output message text to `'INVALID DEPARTMENT NUMBER, EMPLOYEE NOT ADDED'`.

REQ-F-073: [Unwanted] If the message code equals `'202E'`, the system shall set the output message text to `'EMPLOYEE NUMBER HAS DEPENDENT ROWS, NOT ERASED'`.

REQ-F-074: [Unwanted] If the message code equals `'203E'`, the system shall set the output message text to `'INVALID WORK DEPT, EMPLOYEE NOT UPDATED'`.

REQ-F-075: [Unwanted] If the message code equals `'210E'`, the system shall set the output message text to `'INVALID MGRNO, DEPARTMENT NOT ADDED'`.

REQ-F-076: [Unwanted] If the message code equals `'212E'`, the system shall set the output message text to `'DEPARTMENT NUMBER HAS DEPENDENT ROWS, NOT ERASED'`.

REQ-F-077: [Unwanted] If the message code equals `'213E'`, the system shall set the output message text to `'INVALID ADMIN DEPT ID, DEPARTMENT NOT ADDED'`.

REQ-F-078: [Unwanted] If the message code equals `'214E'`, the system shall set the output message text to `'INVALID MANAGER ID, DEPARTMENT NOT UPDATED'`.

REQ-F-079: [Unwanted] If the message code equals `'215E'`, the system shall set the output message text to `'INVALID ADMIN DEPT ID, DEPARTMENT NOT UPDATED'`.

REQ-F-080: [Unwanted] If the message code equals `'216E'`, the system shall set the output message text to `'DEPT NOT AT SPECIFIED LOCATION, EMPLOYEE NOT ADDED'`.

REQ-F-081: [Unwanted] If the message code equals `'217E'`, the system shall set the output message text to `'DEPT NOT AT SPECIFIED LOCATION, EMP NOT UPDATED'`.

REQ-F-082: [Ubiquitous] The system shall return the fully assembled 69-character message record to the caller in the output parameter.

REQ-F-083: [Unwanted] If a prior step in the job has ended with a severity greater than 4, the system shall bypass preparation of the phone program and leave any existing executable module unchanged.

REQ-F-084: [Ubiquitous] The system shall store the database request module produced from the phone program as member `DSN8BC3` in the database request module store (`PC.DBRMLIB`).

REQ-F-085: [Ubiquitous] The system shall make the source copybook library (`PC.SYSLIB`) available so that COPY references in the phone program can be resolved during preparation.

REQ-F-086: [Ubiquitous] The system shall read the phone program source as member `DSN8BC3` from the sample source input (`PC.SYSIN`).

REQ-F-087: [Ubiquitous] The system shall combine the compiled phone program with the DB2 language interface module (`DSNELI`) and the general sample module (`DSN8MCG`) when producing the executable module.

REQ-F-088: [Unwanted] If any preceding step completed with a return code greater than 4, the system shall skip the bind-and-run step and leave the current package and plan unchanged.

REQ-F-089: [Ubiquitous] The system shall grant bind and execute privileges on the phone directory plan (`DSN8BH13`) to all users (`PUBLIC`) under the authorisation identity `IBMUSER`.

REQ-F-090: [Ubiquitous] The system shall bind the phone directory package (`DSN8BH13`) from the program module (`DSN8BC3`), replacing any existing package, with cursor-stability isolation, current-data enforcement, EBCDIC encoding, and compatibility level `V13R1M501`.

REQ-F-091: [Ubiquitous] The system shall bind the phone directory plan (`DSN8BH13`) over the package list `DSN8BH13.*`, replacing any existing plan while retaining prior authorisations, with cursor-stability isolation, current-data enforcement, and EBCDIC encoding.

REQ-F-092: [Ubiquitous] The system shall run the SQL utility (`DSNTIAD`) under plan (`DSNTIA13`) from the runtime load library (`DSND10.DBDG.RUNLIB.LOAD`) to apply the authorisation grants prepared for the phone directory plan.

REQ-F-093: [Ubiquitous] The system shall run the phone directory program (`DSN8BC3`) under plan (`DSN8BH13`) from the runtime load library (`DSND10.DBDG.RUNLIB.LOAD`) to process the supplied directory requests.


### Open Questions

OQ-003: Rules `a0211a67` and `b7ace4a9` define message texts for `'006E'` (employee does not exist, erase not done) and `'016E'` (department does not exist, erase not done) but were pre-classified as not applicable. Should these message codes be supported by the message text lookup in the modernised system? — Owner: application team

OQ-004: The phone program preparation rules (group 6) reference precompiler and compiler options including IBM COBOL language, apostrophe delimiters, DB2 SQL rules, 31-digit decimal precision, free-form source, reentrant output, and long uppercase program names. In a modernised environment these are build-toolchain concerns; confirm which of these constraints carry forward as business or integration requirements. — Owner: architecture team


---
