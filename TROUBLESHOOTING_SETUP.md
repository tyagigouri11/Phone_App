# Troubleshooting Setup Issues

## ❌ Error: "Unknown database 'phone_directory'"

This means the database was not created. Follow these steps:

---

## 🔧 SOLUTION 1: Run Setup Script (EASIEST - Try This First)

### Step 1: Open Command Prompt

```bash
Windows Key + R
Type: cmd
Press Enter
```

### Step 2: Navigate to Project

```bash
cd c:\Gouri\PhoneAppNeptune
```

### Step 3: Run Setup Script

```bash
setup_mysql.bat
```

**You should see:**
```
Connecting to MySQL...
[OK] Database 'phone_directory' exists
[OK] User privileges configured
[OK] Database schema created successfully

MySQL Setup Complete!
Database ready.
```

### Step 4: Close Command Prompt

```bash
Type: exit
Press Enter
```

---

## 🔄 SOLUTION 2: Manual MySQL Commands (If Script Fails)

### Step 1: Open Command Prompt

```bash
Windows Key + R
Type: cmd
Press Enter
```

### Step 2: Connect to MySQL

```bash
mysql -h localhost -u root -p
```

**When prompted for password, type:** `root`

### Step 3: Run These Commands One by One

```sql
-- Create database
CREATE DATABASE IF NOT EXISTS phone_directory;

-- Create user (if not exists)
CREATE USER IF NOT EXISTS 'root'@'localhost' IDENTIFIED BY 'root';

-- Grant permissions
GRANT ALL PRIVILEGES ON phone_directory.* TO 'root'@'localhost';

-- Apply changes
FLUSH PRIVILEGES;

-- Verify
SHOW DATABASES;
```

### Step 4: Load Schema

```bash
-- Exit MySQL first
exit

-- Then run:
mysql -h localhost -u root -proot phone_directory < database_setup.sql
```

---

## ✅ Verify Database Created

### Method 1: Command Line

```bash
mysql -h localhost -u root -proot -e "SHOW DATABASES;"
```

**Expected output should include:**
```
phone_directory
```

### Method 2: MySQL Workbench

1. Open MySQL Workbench
2. Click on the connection
3. Left panel should show: `phone_directory`
4. If not, right-click and select "Refresh"

---

## 🔄 Fix MySQL Workbench Connection Error

### If Still Getting "Unknown Database"

1. **Close** MySQL Workbench completely
2. **Wait** 10 seconds
3. **Open** MySQL Workbench
4. **Test Connection** again
5. **If still fails**, edit connection:
   - Right-click connection → "Edit Connection"
   - Leave "Default Database" **EMPTY**
   - Click "Test Connection"
   - If successful, do NOT set default database yet
   - Click OK to save

---

## ⚠️ Backend Not Starting - Solutions

### Error: "Access denied for user 'root'@'localhost'"

**Cause:** MySQL database or user not properly set up

**Solution:**
```bash
1. Run: setup_mysql.bat
2. Wait for it to complete
3. Then start backend again
```

### Error: "Can't connect to MySQL server on 'localhost:3306'"

**Cause:** MySQL service not running

**Solution:**
```bash
# Check if MySQL is running
netstat -ano | findstr :3306

# If nothing shows, start MySQL
net start MySQL80

# If error, try restarting
net stop MySQL80
net start MySQL80
```

### Error: "Database initialization failed"

**Cause:** Schema not loaded properly

**Solution:**
```bash
1. Connect to MySQL:
   mysql -h localhost -u root -proot

2. Run these commands:
   DROP DATABASE IF EXISTS phone_directory;
   CREATE DATABASE phone_directory;
   exit

3. Load schema:
   mysql -h localhost -u root -proot phone_directory < database_setup.sql

4. Verify:
   mysql -h localhost -u root -proot phone_directory -e "SHOW TABLES;"
```

---

## 📋 Complete Setup Process (From Scratch)

Follow this if everything is broken:

### Step 1: Stop Everything
```bash
# Close MySQL Workbench
# Close any terminal windows
# Close backend application
```

### Step 2: Verify MySQL Service Running
```bash
netstat -ano | findstr :3306
# Should show something, if not:
net start MySQL80
```

### Step 3: Drop and Recreate Database
```bash
mysql -h localhost -u root -proot -e "DROP DATABASE IF EXISTS phone_directory;"
mysql -h localhost -u root -proot -e "CREATE DATABASE phone_directory;"
```

### Step 4: Load Schema
```bash
cd c:\Gouri\PhoneAppNeptune
mysql -h localhost -u root -proot phone_directory < database_setup.sql
```

### Step 5: Verify Setup
```bash
mysql -h localhost -u root -proot phone_directory -e "SHOW TABLES;"
# Should show 10+ tables
```

### Step 6: Reload Sample Data (Optional)
```bash
mysql -h localhost -u root -proot phone_directory < sample_data.sql
```

---

## 🚀 Now Start Application

### Step 1: Start Backend
```bash
cd c:\Gouri\PhoneAppNeptune\backend\target
java -jar employee-phone-directory-1.0.0.jar
```

**Wait for:** `Tomcat started on port(s): 8080`

### Step 2: Start Frontend (New Terminal)
```bash
cd c:\Gouri\PhoneAppNeptune\frontend
npm start
```

**Wait for:** `Compiled successfully!`

### Step 3: Open Application
```
http://localhost:3000
```

---

## ✅ Verification Checklist

- [ ] MySQL service is running (port 3306)
- [ ] Database `phone_directory` exists
- [ ] Tables are created (10+ tables)
- [ ] Sample data loaded (optional but recommended)
- [ ] Backend JAR starts successfully
- [ ] Backend listens on port 8080
- [ ] Frontend compiles successfully
- [ ] Frontend listens on port 3000
- [ ] MySQL Workbench can connect

---

## 🔍 Check Each Service

### Is MySQL Running?
```bash
netstat -ano | findstr :3306
# Should show: TCP    0.0.0.0:3306    LISTENING
```

### Is Database Created?
```bash
mysql -h localhost -u root -proot -e "SHOW DATABASES;" | findstr phone_directory
# Should show: phone_directory
```

### Are Tables Created?
```bash
mysql -h localhost -u root -proot phone_directory -e "SHOW TABLES;"
# Should show 10+ tables
```

### Is Backend Running?
```bash
netstat -ano | findstr :8080
# Should show: TCP    0.0.0.0:8080    LISTENING
```

### Is Frontend Running?
```bash
netstat -ano | findstr :3000
# Should show: TCP    0.0.0.0:3000    LISTENING
```

---

## 🎯 Quick Fix for "Unknown Database" in MySQL Workbench

1. **Close Workbench**
2. **Run this command:**
   ```bash
   cd c:\Gouri\PhoneAppNeptune
   mysql -h localhost -u root -proot -e "CREATE DATABASE IF NOT EXISTS phone_directory;"
   ```
3. **Open Workbench**
4. **Right-click connection → Refresh** (or close and reopen connection)
5. **Try again**

---

## 📞 Final Troubleshooting Steps

If still not working after all above:

### Step 1: Reset Everything
```bash
# Stop all services
# Delete application.yml from backend
# Run: setup_mysql.bat
# Run: mysql -h localhost -u root -proot phone_directory < database_setup.sql
```

### Step 2: Check File Locations
```bash
# Verify these files exist:
# c:\Gouri\PhoneAppNeptune\database_setup.sql
# c:\Gouri\PhoneAppNeptune\backend\target\employee-phone-directory-1.0.0.jar
# c:\Gouri\PhoneAppNeptune\frontend\package.json
```

### Step 3: Verify Credentials
- Username: `root` (lowercase)
- Password: `root` (lowercase)
- Host: `localhost` (not 127.0.0.1)
- Port: `3306` (default)

### Step 4: Check MySQL Version
```bash
mysql --version
# Should be: mysql Ver 8.0+
```

---

## ✨ Expected Behavior After Setup

### MySQL Workbench
- ✅ Can connect without errors
- ✅ Shows `phone_directory` database
- ✅ Can expand and see 10+ tables
- ✅ Can run queries

### Backend
- ✅ Starts without errors
- ✅ Shows "Tomcat started on port 8080"
- ✅ Shows "Started PhoneDirectoryApplication"
- ✅ Shows database connection successful

### Frontend
- ✅ npm start completes successfully
- ✅ Opens browser to http://localhost:3000
- ✅ Shows employee search page
- ✅ Can search for employees

---

**If you're still having issues after following all steps above, let me know the exact error message you see!**

Generated: 2026-11-30
