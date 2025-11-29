@echo off
REM Vocal IQ Quick Deployment Script for Windows
REM This script helps you quickly deploy the Vocal IQ platform

echo 🚀 Vocal IQ Deployment Script
echo ==============================
echo.

REM Check if Docker is installed
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker is not installed. Please install Docker Desktop first.
    pause
    exit /b 1
)

REM Check if Docker Compose is installed
docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Compose is not installed. Please install Docker Compose first.
    pause
    exit /b 1
)

REM Check if .env file exists
if not exist .env (
    echo ⚠️  .env file not found. Creating from env.example...
    if exist env.example (
        copy env.example .env >nul
        echo ✅ Created .env file. Please edit it with your configuration.
        echo    Press any key to continue or Ctrl+C to exit and edit .env first...
        pause >nul
    ) else (
        echo ❌ env.example file not found. Please create .env manually.
        pause
        exit /b 1
    )
)

echo 📦 Building Docker images...
docker-compose build

echo 🚀 Starting services...
docker-compose up -d

echo.
echo ✅ Deployment complete!
echo.
echo Services are running:
echo   - Frontend: http://localhost:5173
echo   - Backend API: http://localhost:8000
echo   - API Docs: http://localhost:8000/docs
echo.
echo To view logs:
echo   docker-compose logs -f
echo.
echo To stop services:
echo   docker-compose down
echo.

pause

