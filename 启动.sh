#!/bin/bash

# WMS System Startup Script for Linux

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Set JAVA_HOME (modify this path according to your environment)
# export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
# export PATH=$JAVA_HOME/bin:$PATH

echo ""
echo "========================================"
echo "  WMS System - Starting Services"
echo "========================================"
echo ""
if [ -n "$JAVA_HOME" ]; then
    echo "Java: $JAVA_HOME"
else
    echo -e "${YELLOW}JAVA_HOME not set, using system default Java${NC}"
    echo "Java: $(which java)"
fi
echo ""

# Check MySQL
echo "[1/3] Checking MySQL service..."
if systemctl is-active --quiet mysql || systemctl is-active --quiet mysqld; then
    echo -e "${GREEN}OK: MySQL running${NC}"
elif service mysql status >/dev/null 2>&1; then
    echo -e "${GREEN}OK: MySQL running${NC}"
else
    echo -e "${RED}ERROR: MySQL not running${NC}"
    echo "Please start MySQL first:"
    echo "  sudo systemctl start mysql"
    echo "  or: sudo service mysql start"
    exit 1
fi
echo ""

# Check dependencies
echo "[2/3] Checking dependencies..."
if [ ! -d "src/main/resources/static/node_modules" ]; then
    echo "Installing dependencies..."
    cd src/main/resources/static
    npm install
    cd ../../../..
fi
echo -e "${GREEN}OK: Dependencies ready${NC}"
echo ""

# Start backend
echo "[3/3] Starting backend..."
./mvnw spring-boot:run > backend.log 2>&1 &
BACKEND_PID=$!
echo "Backend starting on port 8080 (PID: $BACKEND_PID)"
echo ""

# Wait for backend
echo "Waiting 30 seconds for backend..."
sleep 30

# Check if backend is still running
if ! ps -p $BACKEND_PID > /dev/null; then
    echo -e "${RED}ERROR: Backend failed to start. Check backend.log for details.${NC}"
    tail -20 backend.log
    exit 1
fi

# Start frontend
echo "Starting frontend..."
cd src/main/resources/static
npm run dev > ../../../../frontend.log 2>&1 &
FRONTEND_PID=$!
cd ../../../..
echo "Frontend starting on port 5173 (PID: $FRONTEND_PID)"
echo ""

# Wait for frontend
echo "Waiting 10 seconds for frontend..."
sleep 10

# Check if frontend is still running
if ! ps -p $FRONTEND_PID > /dev/null; then
    echo -e "${RED}ERROR: Frontend failed to start. Check frontend.log for details.${NC}"
    tail -20 frontend.log
    exit 1
fi

echo ""
echo "========================================"
echo "  Services Started!"
echo "========================================"
echo ""
echo -e "${GREEN}Frontend: http://localhost:5173${NC}"
echo -e "${GREEN}Backend:  http://localhost:8080${NC}"
echo ""
echo "Backend PID:  $BACKEND_PID"
echo "Frontend PID: $FRONTEND_PID"
echo ""
echo "Logs:"
echo "  Backend:  backend.log"
echo "  Frontend: frontend.log"
echo ""

# Save PIDs to file for later stopping
echo $BACKEND_PID > .backend.pid
echo $FRONTEND_PID > .frontend.pid

# Open browser (if available)
if command -v xdg-open &> /dev/null; then
    echo "Opening browser..."
    sleep 2
    xdg-open http://localhost:5173 &
elif command -v gnome-open &> /dev/null; then
    echo "Opening browser..."
    sleep 2
    gnome-open http://localhost:5173 &
else
    echo "Please open http://localhost:5173 in your browser"
fi

echo ""
echo -e "${BLUE}Services are running in background${NC}"
echo "To stop services, run: ./停止.sh"
echo ""
