#!/bin/bash
# =============================================================================
# ADBMS Project: Contact Management System
# Master Terminal Runner
# =============================================================================

echo "============================================================"
echo "    CONTACT MANAGEMENT SYSTEM - ADBMS MYSQL 8.x RUNNER     "
echo "============================================================"

# Default credentials (can be overridden via environment variables)
DB_USER=${DB_USER:-"root"}
DB_HOST=${DB_HOST:-"127.0.0.1"}
DB_PORT=${DB_PORT:-"3306"}

echo "Connecting to MySQL at $DB_HOST:$DB_PORT with user '$DB_USER'..."
echo "You will be prompted for your MySQL root password if set."
echo ""

# Execute the master SQL script
mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p --table < run_all.sql

EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo ""
    echo "============================================================"
    echo " [SUCCESS] All 16 SQL modules executed successfully!"
    echo "============================================================"
else
    echo ""
    echo "============================================================"
    echo " [ERROR] Execution failed with exit code $EXIT_CODE."
    echo "============================================================"
fi

exit $EXIT_CODE
