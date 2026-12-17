@echo off
title Add MySQL to PATH
echo Adding MySQL to your User Environment PATH...
powershell -NoProfile -Command "[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path', 'User') + ';C:\Program Files\MySQL\MySQL Server 8.4\bin', 'User')"
echo.
echo MySQL has been added to your PATH!
echo Please restart any open terminal windows to use 'mysql' directly.
pause
