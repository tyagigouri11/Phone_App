@echo off
REM Database setup script for phone_directory
REM Password: Unlock@1

echo Setting up MySQL database...
cd /d "C:\Program Files\MySQL\MySQL Server 26.10\bin"

echo Creating database and loading schema...
mysql.exe -h localhost -u root -pUnlock@1 < "c:\Gouri\PhoneAppNeptune\database_setup_fixed.sql"

if %ERRORLEVEL% EQU 0 (
  echo.
  echo ============================================
  echo Database setup completed successfully!
  echo ============================================
  echo.
  echo Loading sample data...
  mysql.exe -h localhost -u root -pUnlock@1 phone_directory < "c:\Gouri\PhoneAppNeptune\sample_data_fixed.sql"
  
  if %ERRORLEVEL% EQU 0 (
    echo Sample data loaded successfully!
    echo.
    echo ============================================
    echo Database is now ready to use!
    echo ============================================
  ) else (
    echo Note: Sample data loading had issues
  )
) else (
  echo ERROR: Database setup failed!
  exit /b 1
)

echo.
echo Press any key to close this window...
pause > nul
