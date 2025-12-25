#!/bin/bash

# WMS System Stop Script for Linux

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo "========================================"
echo "  WMS System - Stopping Services"
echo "========================================"
echo ""

# Stop backend
if [ -f .backend.pid ]; then
    BACKEND_PID=$(cat .backend.pid)
    if ps -p $BACKEND_PID > /dev/null 2>&1; then
        echo "Stopping backend (PID: $BACKEND_PID)..."
        kill $BACKEND_PID
        sleep 2
        # Force kill if still running
        if ps -p $BACKEND_PID > /dev/null 2>&1; then
            echo "Force stopping backend..."
            kill -9 $BACKEND_PID
        fi
        echo -e "${GREEN}Backend stopped${NC}"
    else
        echo -e "${YELLOW}Backend not running${NC}"
    fi
    rm .backend.pid
else
    echo -e "${YELLOW}No backend PID file found${NC}"
fi

# Stop frontend
if [ -f .frontend.pid ]; then
    FRONTEND_PID=$(cat .frontend.pid)
    if ps -p $FRONTEND_PID > /dev/null 2>&1; then
        echo "Stopping frontend (PID: $FRONTEND_PID)..."
        kill $FRONTEND_PID
        sleep 2
        # Force kill if still running
        if ps -p $FRONTEND_PID > /dev/null 2>&1; then
            echo "Force stopping frontend..."
            kill -9 $FRONTEND_PID
        fi
        echo -e "${GREEN}Frontend stopped${NC}"
    else
        echo -e "${YELLOW}Frontend not running${NC}"
    fi
    rm .frontend.pid
else
    echo -e "${YELLOW}No frontend PID file found${NC}"
fi

# Kill any remaining mvnw or npm processes
echo ""
echo "Cleaning up remaining processes..."
pkill -f "mvnw spring-boot:run" 2>/dev/null && echo -e "${GREEN}Killed remaining backend processes${NC}"
pkill -f "npm run dev" 2>/dev/null && echo -e "${GREEN}Killed remaining frontend processes${NC}"

echo ""
echo "========================================"
echo "  All Services Stopped!"
echo "========================================"
echo ""
