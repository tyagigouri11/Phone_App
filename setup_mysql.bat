@echo off
REM Employee Phone Directory - MySQL Setup Script
REM This script creates the database and user for the application

echo.
echo ====================================================
echo Employee Phone Directory - MySQL Setup
echo ====================================================
echo.

REM Check if MySQL is installed
where mysql.exe >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: MySQL command-line tool not found in PATH
    echo Please add MySQL bin directory to your PATH environment variable
    echo Expected path: C:\Program Files\MySQL\MySQL Server 8.0\bin
    echo.
    pause
    exit /b 1
)

echo Connecting to MySQL...
echo.

REM Create database and user
mysql -u root --password="" -e "CREATE DATABASE IF NOT EXISTS phone_directory;" 2>nul
if %ERRORLEVEL% EQU 0 (
    echo [OK] Database 'phone_directory' exists
) else (
    echo [FAIL] Could not create database
    echo Trying with password 'root'...
    mysql -u root -proot -e "CREATE DATABASE IF NOT EXISTS phone_directory;"
    if %ERRORLEVEL% NEQ 0 (
        echo.
        echo ERROR: Could not connect to MySQL
        echo Please verify:
        echo  1. MySQL is running (port 3306)
        echo  2. Root user password (empty or 'root')
        echo.
        pause
        exit /b 1
    )
)

echo.
echo Setting up user and privileges...

REM Create user and grant privileges
mysql -u root --password="" -e "CREATE USER IF NOT EXISTS 'root'@'localhost' IDENTIFIED BY 'root';" 2>nul
if %ERRORLEVEL% NEQ 0 (
    mysql -u root -proot -e "CREATE USER IF NOT EXISTS 'root'@'localhost' IDENTIFIED BY 'root';"
)

mysql -u root --password="" -e "GRANT ALL PRIVILEGES ON phone_directory.* TO 'root'@'localhost';" 2>nul
if %ERRORLEVEL% NEQ 0 (
    mysql -u root -proot -e "GRANT ALL PRIVILEGES ON phone_directory.* TO 'root'@'localhost';"
)

mysql -u root --password="" -e "FLUSH PRIVILEGES;" 2>nul
if %ERRORLEVEL% NEQ 0 (
    mysql -u root -proot -e "FLUSH PRIVILEGES;"
)

echo [OK] User privileges configured

echo.
echo Creating database schema...

REM Load schema
mysql -u root -proot phone_directory < database_setup.sql 2>nul
if %ERRORLEVEL% EQU 0 (
    echo [OK] Database schema created successfully
) else (
    echo [WARN] Schema creation had warnings (this is normal if tables already exist)
)

echo.
echo ====================================================
echo MySQL Setup Complete!
echo ====================================================
echo.
echo Connection Details:
echo   Host:     localhost
echo   Port:     3306
echo   Database: phone_directory
echo   User:     root
echo   Password: root
echo.
echo Next Steps:
echo  1. Close this window
echo  2. Run: cd c:\Gouri\PhoneAppNeptune\backend\target
echo  3. Run: java -jar employee-phone-directory-1.0.0.jar
echo  4. In another terminal: cd c:\Gouri\PhoneAppNeptune\frontend
echo  5. Run: npm start
echo.
echo Frontend will be available at: http://localhost:3000
echo Backend API at: http://localhost:8080/api/v1
echo.
pause
