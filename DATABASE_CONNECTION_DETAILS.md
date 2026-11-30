# MySQL Database Connection Details

## 🗄️ Database Configuration for MySQL Workbench

### Connection Information

```
Hostname/IP:        localhost
Port:               3306
Username:           root
Password:           root
Default Database:   phone_directory
```

---

## 📋 Step-by-Step: Connect in MySQL Workbench

### **Step 1: Open MySQL Workbench**
1. Launch MySQL Workbench application
2. Click on **"MySQL Connections"** (or the **"+"** button)

### **Step 2: Create New Connection**
Click on the **"+"** icon next to "MySQL Connections" to add a new connection

### **Step 3: Fill Connection Details**

Fill in the following fields:

| Field | Value |
|-------|-------|
| **Connection Name** | `Employee_Phone_Directory` (or any name) |
| **Connection Method** | `Standard (TCP/IP)` |
| **Hostname** | `localhost` |
| **Port** | `3306` |
| **Username** | `root` |
| **Password** | `root` (click "Store in Vault" if you want to save it) |
| **Default Schema** | `phone_directory` |

### **Step 4: Test Connection**
1. Click the **"Test Connection"** button
2. You should see: **"Successfully made the MySQL connection"**

### **Step 5: Save Connection**
Click the **"OK"** button to save

---

## 🔗 Connection String Formats

### **For MySQL Workbench (SQL Editor)**
```
USE phone_directory;
```

### **For Java Application (JDBC)**
```
jdbc:mysql://localhost:3306/phone_directory?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true
```

### **For Command Line (MySQL Client)**
```bash
mysql -h localhost -u root -proot -D phone_directory
```

### **For Node.js/JavaScript**
```javascript
const mysql = require('mysql2/promise');
const connection = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: 'root',
  database: 'phone_directory',
  port: 3306
});
```

### **For Python**
```python
import mysql.connector
conn = mysql.connector.connect(
  host='localhost',
  user='root',
  password='root',
  database='phone_directory',
  port=3306
)
```

---

## 🗃️ Database Details

### **Database Name**
```
phone_directory
```

### **Tables in Database**
```
1. EMPLOYEE                 - Employee records
2. DEPARTMENT              - Department information
3. PHONE_DIRECTORY         - Searchable phone directory
4. MESSAGE_CATALOG         - Message codes and text
5. CONNECTION_INFO         - Connection metadata
6. OPTION_VALUES           - Configuration options
7. ASSEMBLER_DETAIL        - Assembly information
8. ASSEMBLER_DETAIL_2      - Secondary assembly info
9. EMPLOYEE_DEPARTMENT     - Employee-department relationships
10. DISPLAY_TEXT           - Display text lookup
```

---

## 🔐 User Credentials

### **MySQL Root User**
```
Username:    root
Password:    root
Host:        localhost
Port:        3306
```

### **Permissions**
- Full access to `phone_directory` database
- All tables
- All operations (SELECT, INSERT, UPDATE, DELETE, etc.)

---

## ✅ Verification Steps

### **Test 1: Check Connection**
```sql
SELECT DATABASE();
-- Should show: phone_directory
```

### **Test 2: View All Tables**
```sql
USE phone_directory;
SHOW TABLES;
```

### **Test 3: Check Table Structure**
```sql
DESCRIBE EMPLOYEE;
-- or
SHOW CREATE TABLE EMPLOYEE;
```

### **Test 4: Count Records**
```sql
SELECT COUNT(*) FROM EMPLOYEE;
SELECT COUNT(*) FROM DEPARTMENT;
SELECT COUNT(*) FROM MESSAGE_CATALOG;
```

---

## 🚀 First Query to Try

After connecting, try this query:

```sql
-- Connect to database
USE phone_directory;

-- View all employees
SELECT 
  employee_number,
  first_name,
  last_name,
  phone_number,
  department_number
FROM EMPLOYEE
LIMIT 10;
```

---

## 🔧 Troubleshooting Connection Issues

### **Issue: "Access denied for user 'root'@'localhost'**

**Solution:**
```bash
# Run from c:\Gouri\PhoneAppNeptune
setup_mysql.bat

# This will:
# 1. Create the database
# 2. Create the user
# 3. Grant permissions
# 4. Load the schema
```

### **Issue: "Can't connect to MySQL server on 'localhost:3306'**

**Solution:**
```bash
# Check if MySQL is running
netstat -ano | findstr :3306

# If not running, start MySQL service
net start MySQL80

# Or open Services.msc and start MySQL80 service manually
```

### **Issue: "Unknown database 'phone_directory'**

**Solution:**
```sql
-- Create database
CREATE DATABASE IF NOT EXISTS phone_directory;

-- Then run the schema setup
-- File: c:\Gouri\PhoneAppNeptune\database_setup.sql
```

---

## 📊 Database Schema Overview

### **EMPLOYEE Table**
```
Columns:
- employee_number (VARCHAR, PRIMARY KEY)
- first_name (VARCHAR)
- last_name (VARCHAR)
- middle_initial (VARCHAR)
- phone_number (VARCHAR)
- department_number (VARCHAR, FK)
- work_department (VARCHAR)
- created_date (TIMESTAMP)
- updated_date (TIMESTAMP)

Indexes:
- PRIMARY KEY: employee_number
- FK: department_number -> DEPARTMENT.department_number
```

### **DEPARTMENT Table**
```
Columns:
- department_number (VARCHAR, PRIMARY KEY)
- department_name (VARCHAR)
- manager_number (VARCHAR)
- admin_department (VARCHAR)
- location_code (VARCHAR)
- created_date (TIMESTAMP)
- updated_date (TIMESTAMP)

Indexes:
- PRIMARY KEY: department_number
- INDEX: department_name
```

### **MESSAGE_CATALOG Table**
```
Columns:
- message_code (VARCHAR, PRIMARY KEY)
- message_text (VARCHAR)
- severity (VARCHAR)
- created_date (TIMESTAMP)

Indexes:
- PRIMARY KEY: message_code
```

---

## 🔍 Useful Queries

### **View All Employees**
```sql
SELECT * FROM EMPLOYEE LIMIT 15;
```

### **Search Employee by Name**
```sql
SELECT * FROM EMPLOYEE 
WHERE last_name LIKE '%SMITH%'
OR first_name LIKE '%JOHN%';
```

### **View Department Information**
```sql
SELECT * FROM DEPARTMENT;
```

### **View Message Codes**
```sql
SELECT message_code, message_text, severity 
FROM MESSAGE_CATALOG 
LIMIT 20;
```

### **Employee Count by Department**
```sql
SELECT d.department_name, COUNT(e.employee_number) as employee_count
FROM EMPLOYEE e
LEFT JOIN DEPARTMENT d ON e.department_number = d.department_number
GROUP BY d.department_number, d.department_name;
```

### **Search by Phone Number**
```sql
SELECT * FROM EMPLOYEE 
WHERE phone_number LIKE '%2025%';
```

---

## 📝 Connection Summary Table

| Parameter | Value |
|-----------|-------|
| **Host** | localhost |
| **Port** | 3306 |
| **User** | root |
| **Password** | root |
| **Database** | phone_directory |
| **Connection Type** | TCP/IP |
| **SSL** | Not Required |
| **Charset** | utf8mb4 |
| **Collation** | utf8mb4_general_ci |

---

## 🎯 Next Steps

1. **Open MySQL Workbench**
2. **Create New Connection** with details above
3. **Test Connection** (click "Test Connection" button)
4. **Connect** (double-click on the connection)
5. **Run Query** to verify:
   ```sql
   USE phone_directory;
   SHOW TABLES;
   ```

---

## 📞 Quick Reference

**To connect from command line:**
```bash
mysql -h localhost -u root -proot phone_directory
```

**To run SQL file:**
```bash
mysql -h localhost -u root -proot phone_directory < database_setup.sql
```

**To export database:**
```bash
mysqldump -h localhost -u root -proot phone_directory > backup.sql
```

**To check MySQL status:**
```bash
netstat -ano | findstr :3306
```

---

## ⚠️ Important Notes

1. **Database is auto-created** by `setup_mysql.bat` script
2. **Schema is auto-loaded** from `database_setup.sql`
3. **User `root` with password `root`** is created by setup script
4. **Port 3306** must be available (not in use by other applications)
5. **MySQL Server 8.0+** is required

---

## 🔄 Reset Database (If Needed)

To reset and recreate the database from scratch:

```sql
-- Drop existing database
DROP DATABASE IF EXISTS phone_directory;

-- Create new database
CREATE DATABASE phone_directory;

-- Then run the schema setup
-- Execute contents of: database_setup.sql
```

Or simply run:
```bash
setup_mysql.bat
```

---

**Database Ready: ✅**  
**Connection Details Verified: ✅**  
**Schema Loaded: ✅**  
**Ready for Use: ✅**

---

Generated: 2026-11-30  
Version: 1.0.0
