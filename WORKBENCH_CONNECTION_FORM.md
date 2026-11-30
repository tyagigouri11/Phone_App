# MySQL Workbench - Connection Form Details

## Fill These Exact Values in the Dialog Box

### **Top Section - Basic Information**

| Field | Value |
|-------|-------|
| **Caption** | `Phone_App` |
| **Description** | `Phone app by AWS Neptune` |
| **Tags** | (Leave empty or add: `phone-directory, employee`) |

---

### **Connection Method Section**

| Field | Value |
|-------|-------|
| **Connection Method** | `mysql` (dropdown) |

---

### **Connection Details Section**

| Field | Value |
|-------|-------|
| **User Name** | `root` |
| **Host Name or IP Address** | `localhost` |
| **Port** | `3306` |
| **Default Schema** | `phone_directory` |

---

### **Authentication Section**

| Field | Value |
|-------|-------|
| **Factor 1** | `password` (dropdown - should be pre-selected) |
| **Password** | `root` (you'll enter this when prompted, or store it) |
| **Factor 2** | `None` (dropdown) |
| **Factor 3** | `None` (dropdown) |

---

### **TLS Section**

| Field | Value |
|-------|-------|
| **TLS** | (Leave as default - not required for local connection) |

---

### **Options Section**

| Field | Value |
|-------|-------|
| **Options** | (Leave empty - not needed) |

---

## 📋 Step-by-Step Fill-In Order

1. **Caption:** Type `Phone_App`
2. **Description:** Type `Phone app by AWS Neptune`
3. **Connection Method:** Keep as `mysql` (should be default)
4. **User Name:** Type `root`
5. **Host Name or IP Address:** Keep as `localhost`
6. **Port:** Keep as `3306`
7. **Default Schema:** Type `phone_directory`
8. **Factor 1 (Authentication):** Keep as `password`
9. **Password:** You can either:
   - Leave it empty (you'll be prompted each time)
   - Click "Store Password" button to save it
10. **Factor 2:** Keep as `None`
11. **Factor 3:** Keep as `None`
12. Click **"Test Connection"** button to verify
13. Click **"OK"** button to save

---

## 🔐 Password Handling

You have two options:

### **Option 1: Store Password (Recommended)**
- When prompted for password, enter: `root`
- Click the **"Store Password"** button
- Password will be saved in vault

### **Option 2: Prompt Each Time**
- Leave Factor 1 as `password`
- Click **"OK"**
- Workbench will prompt you for password each time you connect

---

## ✅ Complete Form Values at a Glance

```
Caption:                    Phone_App
Description:                Phone app by AWS Neptune
Connection Method:          mysql
User Name:                  root
Host Name or IP Address:    localhost
Port:                       3306
Default Schema:             phone_directory
Factor 1 (Auth):            password
Password:                   root
Factor 2:                   None
Factor 3:                   None
```

---

## 🧪 Test Connection Before Saving

1. After filling all fields, click **"Test Connection"** button
2. If password is not stored, you'll be prompted to enter: `root`
3. You should see success message: **"Successfully made the MySQL connection"**
4. If successful, click **"OK"** to save connection
5. If failed, verify:
   - MySQL service is running
   - All fields are entered correctly
   - Database exists and user has permissions

---

## 🎯 Once Saved

After clicking "OK", you'll see the connection in MySQL Workbench:
- It will appear in the "MySQL Connections" list
- Double-click it to open/connect
- You'll see the database with all tables

---

**Ready to connect! Follow the values above exactly.**
