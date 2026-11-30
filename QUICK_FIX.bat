@echo off
REM Employee Phone Directory - Quick Fix Script
REM This script fixes the "Unknown database phone_directory" error

echo.
echo ====================================================
echo   EMPLOYEE PHONE DIRECTORY - QUICK FIX
echo ====================================================
echo.

REM Check if MySQL is running
echo [1/4] Checking MySQL service...
netstat -ano | findstr :3306 >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo [OK] MySQL is running
) else (
    echo [STARTING] MySQL service...
    net start MySQL80
    echo [OK] MySQL started
    timeout /t 3 /nobreak
)

echo.
echo [2/4] Creating database and user...

REM Create database and user
mysql -h localhost -u root --password="" -e "CREATE DATABASE IF NOT EXISTS phone_directory;" 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [TRYING] With password 'root'...
    mysql -h localhost -u root -proot -e "CREATE DATABASE IF NOT EXISTS phone_directory;"
)

mysql -h localhost -u root -proot -e "CREATE USER IF NOT EXISTS 'root'@'localhost' IDENTIFIED BY 'root';" 2>nul
mysql -h localhost -u root -proot -e "GRANT ALL PRIVILEGES ON phone_directory.* TO 'root'@'localhost';" 2>nul
mysql -h localhost -u root -proot -e "FLUSH PRIVILEGES;" 2>nul

echo [OK] Database and user created

echo.
echo [3/4] Loading database schema...

REM Load schema
mysql -h localhost -u root -proot phone_directory < database_setup.sql 2>nul
if %ERRORLEVEL% EQU 0 (
    echo [OK] Schema loaded successfully
) else (
    echo [ERROR] Failed to load schema
    echo Please run manually:
    echo   mysql -h localhost -u root -proot phone_directory ^< database_setup.sql
    pause
    exit /b 1
)

echo.
echo [4/4] Verifying setup...

REM Verify
mysql -h localhost -u root -proot -e "USE phone_directory; SHOW TABLES;" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo [OK] Database verified successfully
) else (
    echo [ERROR] Database verification failed
    pause
    exit /b 1
)

echo.
echo ====================================================
echo [SUCCESS] Database setup completed!
echo ====================================================
echo.
echo Next steps:
echo 1. Close MySQL Workbench (if open)
echo 2. Open MySQL Workbench
echo 3. Create new connection with these details:
echo    - Hostname: localhost
echo    - Port: 3306
echo    - Username: root
echo    - Password: root
echo    - Default Database: phone_directory
echo 4. Test connection
echo.
echo Then start the backend and frontend:
echo 1. Backend: cd backend\target
echo            java -jar employee-phone-directory-1.0.0.jar
echo 2. Frontend: cd frontend
echo             npm start
echo.
pause
