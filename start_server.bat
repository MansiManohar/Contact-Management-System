@echo off
title MySQL Server 8.4
echo ========================================================
echo Starting MySQL Server (Contact Management System)...
echo Keep this window open while using the database!
echo ========================================================
echo.
"C:\Program Files\MySQL\MySQL Server 8.4\bin\mysqld.exe" --datadir="%~dp0.mysql_data" --console
pause
