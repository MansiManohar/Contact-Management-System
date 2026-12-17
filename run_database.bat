@echo off
title Execute Contact Management System Database
echo ========================================================
echo Executing all 16 SQL scripts in contact_management_system...
echo ========================================================
echo.
cd /d "%~dp0contact management system"
"C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe" -u root < run_all.sql
echo.
echo ========================================================
echo All scripts executed successfully!
echo ========================================================
pause
