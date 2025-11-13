@echo off
title Network Adapter Restart
echo --------------------------------------------
echo   Simple Windows Network Adapter Restart Tool
echo --------------------------------------------
echo.

:: Check if running as Administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [Error] Please run this file as "Administrator".
    pause
    exit /b
)

:: Check if netsh command exists
where netsh >nul 2>&1
if errorlevel 1 (
    echo [Error] The command 'netsh' was not found on this system.
    pause
    exit /b
)

:: Show all network adapters
echo Available network adapters:
echo ---------------------------
netsh interface show interface
echo ---------------------------
echo.

:: Get adapter name from user
set /p adapter=Enter the exact name of the adapter you want to restart: 

if "%adapter%"=="" (
    echo [Error] No adapter name entered.
    pause
    exit /b
)

:: Check if the adapter exists
netsh interface show interface name="%adapter%" >nul 2>&1
if errorlevel 1 (
    echo [Error] The adapter "%adapter%" was not found.
    pause
    exit /b
)

:: Ask for confirmation
set /p confirm=Are you sure you want to restart "%adapter%"? (y/n): 
if /i not "%confirm%"=="y" (
    echo [Info] Operation canceled by user.
    pause
    exit /b
)

echo.
echo Disabling "%adapter%" ...
netsh interface set interface name="%adapter%" admin=disabled >nul 2>&1
if errorlevel 1 (
    echo [Error] Failed to disable the adapter.
    pause
    exit /b
)

:: Wait a few seconds before enabling
timeout /t 5 >nul

echo Enabling "%adapter%" ...
netsh interface set interface name="%adapter%" admin=enabled >nul 2>&1
if errorlevel 1 (
    echo [Error] Failed to enable the adapter.
    pause
    exit /b
)

echo.
echo [Success] The adapter "%adapter%" has been restarted successfully.
pause
exit /b
