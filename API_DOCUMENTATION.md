# Employee Phone Directory - REST API Documentation

## Overview

Complete REST API for the Employee Phone Directory Management system.

**Base URL:** `http://localhost:8080/api/v1`

**Version:** 1.0.0

---

## 🔗 API Endpoints

### 1. Employee Search

**Endpoint:** `GET /employees/search`

**Description:** Search for employees by name with multiple search modes

**Query Parameters:**

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `lastName` | String | No | `*` | Last name (use `*` for all, `%` for pattern) |
| `firstName` | String | No | `*` | First name (use `*` for all, `%` for pattern) |
| `searchMode` | String | No | `AUTO` | Search mode: `ALL`, `PATTERN`, `EXACT`, or `AUTO` |

**Search Modes:**

| Mode | Behavior |
|------|----------|
| `ALL` | Returns all employees (when lastName is `*`) |
| `PATTERN` | Pattern matching on both names (when lastName contains `%`) |
| `EXACT` | Exact match on lastName, pattern on firstName |
| `AUTO` | Automatically determines mode based on input |

**Example Requests:**

```bash
# Get all employees
GET http://localhost:8080/api/v1/employees/search?lastName=*

# Search for SMITH
GET http://localhost:8080/api/v1/employees/search?lastName=SMITH&searchMode=EXACT

# Pattern search
GET http://localhost:8080/api/v1/employees/search?lastName=SMI%&firstName=JO%&searchMode=PATTERN

# Search by first name
GET http://localhost:8080/api/v1/employees/search?lastName=&firstName=JOHN
```

**Response (Success - 200 OK):**

```json
{
  "success": true,
  "message": "Search completed successfully",
  "data": {
    "employees": [
      {
        "employeeNumber": "000001",
        "firstName": "JOHN",
        "lastName": "SMITH",
        "middleInitial": "A",
        "phoneNumber": "2025551001",
        "departmentNumber": "D001",
        "departmentName": "Human Resources"
      },
      {
        "employeeNumber": "000002",
        "firstName": "JANE",
        "lastName": "SMITH",
        "middleInitial": "B",
        "phoneNumber": "2025551002",
        "departmentNumber": "D001",
        "departmentName": "Human Resources"
      }
    ],
    "totalResults": 2,
    "maxResults": 15,
    "overflow": false
  }
}
```

**Response (No Results - 200 OK):**

```json
{
  "success": true,
  "message": "No employees found matching the search criteria",
  "data": {
    "employees": [],
    "totalResults": 0,
    "maxResults": 15,
    "overflow": false
  }
}
```

**Error Response (400 Bad Request):**

```json
{
  "success": false,
  "message": "Invalid search parameters",
  "error": "Search mode must be one of: ALL, PATTERN, EXACT, AUTO"
}
```

**HTTP Status Codes:**
- `200 OK` - Search completed successfully
- `400 Bad Request` - Invalid parameters
- `500 Internal Server Error` - Server error

---

### 2. Get All Employees

**Endpoint:** `GET /employees/all`

**Description:** Get all employees without search criteria

**Query Parameters:**

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `limit` | Integer | No | 15 | Maximum number of results |
| `offset` | Integer | No | 0 | Pagination offset |

**Example Request:**

```bash
GET http://localhost:8080/api/v1/employees/all?limit=10&offset=0
```

**Response (Success - 200 OK):**

```json
{
  "success": true,
  "message": "Retrieved all employees",
  "data": {
    "employees": [
      {
        "employeeNumber": "000001",
        "firstName": "JOHN",
        "lastName": "SMITH",
        "phoneNumber": "2025551001",
        "departmentNumber": "D001"
      }
    ],
    "totalCount": 20,
    "returned": 10,
    "limit": 10,
    "offset": 0
  }
}
```

---

### 3. Update Phone Numbers (Batch)

**Endpoint:** `POST /directories/update`

**Description:** Update phone numbers for multiple employees in a batch

**Request Body:**

```json
{
  "updates": [
    {
      "employeeNumber": "000001",
      "newPhoneNumber": "2025559999"
    },
    {
      "employeeNumber": "000002",
      "newPhoneNumber": "2025558888"
    }
  ]
}
```

**Body Parameters:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `updates` | Array | Yes | Array of update objects |
| `updates[].employeeNumber` | String | Yes | Employee ID to update |
| `updates[].newPhoneNumber` | String | Yes | New phone number |

**Constraints:**
- Maximum 15 updates per request
- Employee must exist in database
- Phone number cannot be empty

**Example Request:**

```bash
curl -X POST http://localhost:8080/api/v1/directories/update \
  -H "Content-Type: application/json" \
  -d '{
    "updates": [
      {"employeeNumber": "000001", "newPhoneNumber": "2025559999"},
      {"employeeNumber": "000002", "newPhoneNumber": "2025558888"}
    ]
  }'
```

**Response (Success - 200 OK):**

```json
{
  "success": true,
  "message": "Phone numbers updated successfully",
  "data": {
    "totalUpdates": 2,
    "successfulUpdates": 2,
    "failedUpdates": 0,
    "updates": [
      {
        "employeeNumber": "000001",
        "newPhoneNumber": "2025559999",
        "status": "SUCCESS",
        "message": "EMPLOYEE SUCCESSFULLY UPDATED"
      },
      {
        "employeeNumber": "000002",
        "newPhoneNumber": "2025558888",
        "status": "SUCCESS",
        "message": "EMPLOYEE SUCCESSFULLY UPDATED"
      }
    ]
  }
}
```

**Response (Partial Failure - 200 OK):**

```json
{
  "success": false,
  "message": "Some updates failed",
  "data": {
    "totalUpdates": 2,
    "successfulUpdates": 1,
    "failedUpdates": 1,
    "updates": [
      {
        "employeeNumber": "000001",
        "status": "SUCCESS",
        "message": "EMPLOYEE SUCCESSFULLY UPDATED"
      },
      {
        "employeeNumber": "000999",
        "status": "ERROR",
        "message": "EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE"
      }
    ]
  }
}
```

**Error Response (400 Bad Request):**

```json
{
  "success": false,
  "message": "Invalid request format",
  "error": "Updates array cannot be empty"
}
```

**HTTP Status Codes:**
- `200 OK` - Updates processed
- `400 Bad Request` - Invalid request
- `500 Internal Server Error` - Server error

---

### 4. Get Message

**Endpoint:** `GET /messages`

**Description:** Get message text for a specific message code

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `code` | String | Yes | Message code (e.g., '001I', '007E') |

**Example Requests:**

```bash
# Get employee not found message
GET http://localhost:8080/api/v1/messages?code=001I

# Get employee successfully updated message
GET http://localhost:8080/api/v1/messages?code=004I

# Get employee does not exist message
GET http://localhost:8080/api/v1/messages?code=007E
```

**Response (Found - 200 OK):**

```json
{
  "success": true,
  "message": "Message retrieved successfully",
  "data": {
    "messageCode": "001I",
    "messageText": "EMPLOYEE NOT FOUND",
    "severity": "INFO"
  }
}
```

**Response (Not Found - 200 OK):**

```json
{
  "success": true,
  "message": "Message retrieved successfully",
  "data": {
    "messageCode": "999Z",
    "messageText": "MESSAGE TEXT NOT FOUND",
    "severity": "ERROR"
  }
}
```

**Error Response (400 Bad Request):**

```json
{
  "success": false,
  "message": "Message code is required",
  "error": "Missing query parameter: code"
}
```

**HTTP Status Codes:**
- `200 OK` - Message retrieved
- `400 Bad Request` - Missing code parameter
- `500 Internal Server Error` - Server error

---

### 5. Get All Message Codes

**Endpoint:** `GET /messages/all`

**Description:** Get all message codes in the system

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `severity` | String | No | Filter by severity (INFO, ERROR, WARNING) |

**Example Requests:**

```bash
# Get all messages
GET http://localhost:8080/api/v1/messages/all

# Get only error messages
GET http://localhost:8080/api/v1/messages/all?severity=ERROR

# Get only info messages
GET http://localhost:8080/api/v1/messages/all?severity=INFO
```

**Response (Success - 200 OK):**

```json
{
  "success": true,
  "message": "Retrieved all message codes",
  "data": {
    "messages": [
      {
        "messageCode": "001I",
        "messageText": "EMPLOYEE NOT FOUND",
        "severity": "INFO"
      },
      {
        "messageCode": "004I",
        "messageText": "EMPLOYEE SUCCESSFULLY UPDATED",
        "severity": "INFO"
      },
      {
        "messageCode": "007E",
        "messageText": "EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE",
        "severity": "ERROR"
      }
    ],
    "totalMessages": 43
  }
}
```

---

## 🔄 Request/Response Patterns

### Standard Success Response

All successful responses follow this pattern:

```json
{
  "success": true,
  "message": "Description of what was accomplished",
  "data": {
    "...": "Actual response data depends on endpoint"
  }
}
```

### Standard Error Response

All error responses follow this pattern:

```json
{
  "success": false,
  "message": "User-friendly error message",
  "error": "Technical error details",
  "timestamp": "2026-11-30T12:00:00Z"
}
```

---

## 🔐 Authentication

Currently, **no authentication is required** for these endpoints.

For production deployment, consider implementing:
- JWT token authentication
- API key authentication
- OAuth 2.0

---

## 📊 HTTP Status Codes

| Code | Meaning | Usage |
|------|---------|-------|
| 200 | OK | Request succeeded |
| 400 | Bad Request | Invalid parameters or malformed request |
| 404 | Not Found | Resource not found |
| 500 | Server Error | Unexpected server error |

---

## 🧪 Test with cURL

### Test 1: Search for all employees
```bash
curl "http://localhost:8080/api/v1/employees/search?lastName=*"
```

### Test 2: Search for SMITH
```bash
curl "http://localhost:8080/api/v1/employees/search?lastName=SMITH&searchMode=EXACT"
```

### Test 3: Update phone number
```bash
curl -X POST http://localhost:8080/api/v1/directories/update \
  -H "Content-Type: application/json" \
  -d '{"updates":[{"employeeNumber":"000001","newPhoneNumber":"2025559999"}]}'
```

### Test 4: Get message code
```bash
curl "http://localhost:8080/api/v1/messages?code=001I"
```

### Test 5: Get all employees
```bash
curl "http://localhost:8080/api/v1/employees/all?limit=10"
```

---

## 🌐 Test with Postman

### Import Collection

1. Open Postman
2. Click "Import"
3. Select "Folder"
4. Create requests for each endpoint (see examples below)

### Sample Requests

**Request 1: GET All Employees**
```
Method: GET
URL: http://localhost:8080/api/v1/employees/search?lastName=*
```

**Request 2: GET Specific Employee**
```
Method: GET
URL: http://localhost:8080/api/v1/employees/search?lastName=SMITH&firstName=JOHN
```

**Request 3: POST Update**
```
Method: POST
URL: http://localhost:8080/api/v1/directories/update
Headers: Content-Type: application/json
Body: {
  "updates": [
    {
      "employeeNumber": "000001",
      "newPhoneNumber": "2025559999"
    }
  ]
}
```

---

## 📝 Notes

- All string parameters are case-insensitive
- Phone numbers should include area code
- Maximum 15 updates per batch request
- Maximum 15 search results returned
- Overflow indicator shows if more results exist

---

## 🔧 Configuration

**Server:** http://localhost:8080  
**Context Path:** /api/v1  
**Port:** 8080  
**Protocol:** HTTP  

---

## 📚 Related Documentation

- **Backend README:** `backend/README.md`
- **Technical Design:** `phone_directory_design.md`
- **Database Schema:** `database_setup.sql`
- **Sample Data:** `sample_data.sql`

---

**API is ready for use!**

Generated: 2026-11-30  
Version: 1.0.0
