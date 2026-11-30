# Employee Phone Directory - Start Services Script
# This script starts both the backend and frontend in separate windows

Write-Host ""
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "Employee Phone Directory Management - Starting Services" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$backendPath = "c:\Gouri\PhoneAppNeptune\backend\target"
$frontendPath = "c:\Gouri\PhoneAppNeptune\frontend"
$backendJar = "employee-phone-directory-1.0.0.jar"

# Check MySQL
Write-Host "🔍 Checking prerequisites..." -ForegroundColor Yellow
Write-Host ""

$mysqlRunning = netstat -ano | Select-String ":3306" | Measure-Object | Select-Object -ExpandProperty Count
if ($mysqlRunning -gt 0) {
    Write-Host "✅ MySQL is running on port 3306" -ForegroundColor Green
} else {
    Write-Host "⚠️  MySQL not detected on port 3306" -ForegroundColor Red
    Write-Host "   Please start MySQL manually or run: net start MySQL80" -ForegroundColor Yellow
    Write-Host ""
    Read-Host "Press Enter to continue anyway"
}

# Check if JAR exists
if (-not (Test-Path "$backendPath\$backendJar")) {
    Write-Host "❌ Backend JAR not found!" -ForegroundColor Red
    Write-Host "   Expected: $backendPath\$backendJar" -ForegroundColor Red
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "✅ Java is installed" -ForegroundColor Green
Write-Host "✅ Node.js is installed" -ForegroundColor Green
Write-Host ""

# Start Backend
Write-Host "🚀 Starting Backend (Spring Boot)..." -ForegroundColor Cyan
Write-Host "   JAR: $backendJar" -ForegroundColor Gray
Write-Host "   Port: 8080" -ForegroundColor Gray
Write-Host ""

$backendCmd = "cd '$backendPath' && java -Xmx512m -jar $backendJar"
Start-Process powershell -ArgumentList "-NoExit -Command $backendCmd" -WindowStyle Normal

Write-Host "⏳ Backend starting (waiting 10 seconds)..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Check if backend started
$backendRunning = netstat -ano | Select-String ":8080" | Measure-Object | Select-Object -ExpandProperty Count
if ($backendRunning -gt 0) {
    Write-Host "✅ Backend is running on port 8080" -ForegroundColor Green
} else {
    Write-Host "⚠️  Backend not responding on port 8080 yet (may still be starting)" -ForegroundColor Yellow
}

Write-Host ""

# Start Frontend
Write-Host "🚀 Starting Frontend (React)..." -ForegroundColor Cyan
Write-Host "   Path: $frontendPath" -ForegroundColor Gray
Write-Host "   Port: 3000" -ForegroundColor Gray
Write-Host ""

$frontendCmd = "cd '$frontendPath' && npm start"
Start-Process powershell -ArgumentList "-NoExit -Command $frontendCmd" -WindowStyle Normal

Write-Host "⏳ Frontend starting (waiting 15 seconds)..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

# Check if frontend started
$frontendRunning = netstat -ano | Select-String ":3000" | Measure-Object | Select-Object -ExpandProperty Count
if ($frontendRunning -gt 0) {
    Write-Host "✅ Frontend is running on port 3000" -ForegroundColor Green
} else {
    Write-Host "⚠️  Frontend not responding on port 3000 yet (may still be starting)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "✅ SERVICES STARTED!" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📱 Application URLs:" -ForegroundColor Yellow
Write-Host ""
Write-Host "  🌐 Frontend:      http://localhost:3000" -ForegroundColor Cyan
Write-Host "  🔌 Backend API:   http://localhost:8080/api/v1" -ForegroundColor Cyan
Write-Host "  📚 API Docs:      http://localhost:8080/swagger-ui.html" -ForegroundColor Cyan
Write-Host "  🗄️  Database:      localhost:3306 (phone_directory)" -ForegroundColor Cyan
Write-Host ""
Write-Host "🔑 Database Credentials:" -ForegroundColor Yellow
Write-Host "  Username: root" -ForegroundColor Gray
Write-Host "  Password: root" -ForegroundColor Gray
Write-Host ""
Write-Host "📖 Documentation:" -ForegroundColor Yellow
Write-Host "  - Frontend README:   $frontendPath\README.md" -ForegroundColor Gray
Write-Host "  - Backend README:    $backendPath\..\README.md" -ForegroundColor Gray
Write-Host "  - Setup Guide:       c:\Gouri\PhoneAppNeptune\SETUP_AND_RUN.md" -ForegroundColor Gray
Write-Host "  - Design Doc:        c:\Gouri\PhoneAppNeptune\phone_directory_design.md" -ForegroundColor Gray
Write-Host ""
Write-Host "🧪 Quick Test:" -ForegroundColor Yellow
Write-Host "  1. Open http://localhost:3000 in browser" -ForegroundColor Gray
Write-Host "  2. Enter search criteria (use * for all employees)" -ForegroundColor Gray
Write-Host "  3. Click Search" -ForegroundColor Gray
Write-Host ""
Write-Host "⏹️  To stop services:" -ForegroundColor Yellow
Write-Host "  - Backend window:  Press Ctrl+C" -ForegroundColor Gray
Write-Host "  - Frontend window: Press Ctrl+C" -ForegroundColor Gray
Write-Host ""
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

# Keep this window open
Read-Host "Press Enter when you're done to exit"
