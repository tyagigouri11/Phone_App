# Load Sample Data into Database

## Overview

The `sample_data.sql` script contains test data for your Employee Phone Directory application:
- **20 Test Employees** (across 8 departments)
- **8 Test Departments**
- **43 Message Codes** (for all error/status/info messages)

---

## 🚀 How to Load Sample Data

### **Option 1: Using MySQL Command Line (Fastest)**

```bash
cd c:\Gouri\PhoneAppNeptune
mysql -h localhost -u root -proot phone_directory < sample_data.sql
```

**Expected Output:**
```
Query OK, 20 rows affected
Query OK, 8 rows affected
Query OK, 43 rows affected
```

---

### **Option 2: Using MySQL Workbench**

1. **Connect** to your database in Workbench
2. **Go to File** → **Open SQL Script**
3. **Select:** `c:\Gouri\PhoneAppNeptune\sample_data.sql`
4. **Click "Execute"** (or press Ctrl+Shift+Enter)
5. **Verify** all queries executed successfully

---

### **Option 3: Copy & Paste in Workbench Query Editor**

1. **Open** Workbench and connect to your database
2. **New Query Tab** (Ctrl+T)
3. **Copy** contents of `sample_data.sql`
4. **Paste** into query editor
5. **Execute** (Ctrl+Enter or click Execute icon)

---

## 📊 What Data Gets Loaded

### **Sample Employees (20 total)**

| Employee ID | First Name | Last Name | Phone | Department |
|-------------|-----------|----------|-------|-----------|
| 000001 | JOHN | SMITH | 2025551001 | HR (D001) |
| 000002 | JANE | SMITH | 2025551002 | HR (D001) |
| 000003 | ROBERT | JOHNSON | 2025551003 | Sales (D002) |
| 000004 | MARY | JOHNSON | 2025551004 | Sales (D002) |
| 000005 | MICHAEL | WILLIAMS | 2025551005 | Engineering (D003) |
| 000006 | SARAH | WILLIAMS | 2025551006 | Engineering (D003) |
| 000007 | DAVID | BROWN | 2025551007 | Marketing (D004) |
| 000008 | LISA | BROWN | 2025551008 | Marketing (D004) |
| 000009 | JAMES | DAVIS | 2025551009 | Finance (D005) |
| 000010 | SUSAN | DAVIS | 2025551010 | Finance (D005) |
| ... | ... | ... | ... | ... |

### **Sample Departments (8 total)**

| Department Code | Department Name |
|-----------------|-----------------|
| D001 | Human Resources |
| D002 | Sales |
| D003 | Engineering |
| D004 | Marketing |
| D005 | Finance |
| D006 | Operations |
| D007 | Customer Service |
| D008 | Quality Assurance |

### **Message Codes (43 total)**

| Category | Code | Message |
|----------|------|---------|
| Search | 001I | EMPLOYEE NOT FOUND |
| Update | 002I | EMPLOYEE SUCCESSFULLY ADDED |
| Update | 004I | EMPLOYEE SUCCESSFULLY UPDATED |
| Error | 007E | EMPLOYEE DOES NOT EXIST, UPDATE NOT DONE |
| Status | 053I | ROLLBACK SUCCESSFUL, ALL UPDATES REMOVED |
| ... | ... | ... |

---

## ✅ Verify Data Was Loaded

### **Query 1: Count Employees**
```sql
SELECT COUNT(*) as total_employees FROM EMPLOYEE;
-- Expected: 20
```

### **Query 2: Count Departments**
```sql
SELECT COUNT(*) as total_departments FROM DEPARTMENT;
-- Expected: 8
```

### **Query 3: Count Message Codes**
```sql
SELECT COUNT(*) as total_messages FROM MESSAGE_CATALOG;
-- Expected: 43
```

### **Query 4: View All Employees**
```sql
SELECT employee_number, first_name, last_name, phone_number 
FROM EMPLOYEE 
LIMIT 10;
```

### **Query 5: Search for SMITH**
```sql
SELECT * FROM EMPLOYEE 
WHERE last_name = 'SMITH';
-- Expected: 2 results (JOHN and JANE SMITH)
```

### **Query 6: Employee by Department**
```sql
SELECT d.department_name, COUNT(e.employee_number) as employee_count
FROM EMPLOYEE e
LEFT JOIN DEPARTMENT d ON e.department_number = d.department_number
GROUP BY d.department_number, d.department_name;
```

### **Query 7: View Phone Directory**
```sql
SELECT e.employee_number, e.first_name, e.last_name, e.phone_number, d.department_name
FROM EMPLOYEE e
LEFT JOIN DEPARTMENT d ON e.department_number = d.department_number
LIMIT 10;
```

---

## 🧪 Test Your Application With Sample Data

Once sample data is loaded, test these features:

### **Test 1: Employee Search**
1. Open http://localhost:3000
2. Search for: `SMITH`
3. Should show: 2 employees (JOHN and JANE SMITH)

### **Test 2: Wildcard Search**
1. Leave search fields blank or enter `*`
2. Should show: All 20 employees (or first 15 with overflow)

### **Test 3: Update Phone Number**
1. Update employee 000001 (JOHN SMITH)
2. Enter new phone: `2025559999`
3. Should show: "EMPLOYEE SUCCESSFULLY UPDATED" message

### **Test 4: Message Lookup**
1. Query: `SELECT * FROM MESSAGE_CATALOG WHERE message_code = '001I'`
2. Should show: "EMPLOYEE NOT FOUND"

---

## 🔄 Reset Sample Data

If you want to reload fresh sample data:

### **Option 1: Drop and Reload**
```bash
# Drop all data
mysql -h localhost -u root -proot phone_directory -e "DELETE FROM EMPLOYEE; DELETE FROM DEPARTMENT; DELETE FROM MESSAGE_CATALOG;"

# Reload sample data
mysql -h localhost -u root -proot phone_directory < sample_data.sql
```

### **Option 2: Full Database Reset**
```bash
# This recreates the entire database
c:\Gouri\PhoneAppNeptune\setup_mysql.bat

# Then reload sample data
mysql -h localhost -u root -proot phone_directory < sample_data.sql
```

---

## 📝 Notes

- **Sample data is not required** for the application to run - it uses an empty database
- **Sample data helps with testing** - you have employees to search for
- **Message codes are required** - the app relies on these for displaying messages
- **Data is persistent** - once loaded, it stays in the database until you delete it
- **You can add more data** - just follow the same SQL INSERT format

---

## 📂 Files Related to Sample Data

| File | Purpose |
|------|---------|
| `sample_data.sql` | SQL script with sample data |
| `database_setup.sql` | Schema DDL (required first) |
| `LOAD_SAMPLE_DATA.md` | This guide |

---

## ⚠️ Troubleshooting

### **Issue: "ERROR 1064: Syntax error"**
**Solution:** 
- Ensure you're running the script on `phone_directory` database
- Try loading in Workbench instead of command line

### **Issue: "ERROR 1452: Cannot add or update a child row"**
**Solution:**
- Ensure database schema is created first (run `setup_mysql.bat`)
- Run sample_data.sql immediately after setup_mysql.bat

### **Issue: "ERROR 1046: No database selected"**
**Solution:**
- Ensure you specify the database: `-D phone_directory`
- Or add `USE phone_directory;` at the top of the script

---

## ✨ What's Next

After loading sample data:

1. ✅ **Search** for employees in the web app
2. ✅ **Update** phone numbers
3. ✅ **Test** message codes
4. ✅ **Verify** all functionality works
5. ✅ **Deploy** to production

---

**Sample data is ready to load! Choose your preferred method above and get started.**

---

Generated: 2026-11-30  
Version: 1.0.0
