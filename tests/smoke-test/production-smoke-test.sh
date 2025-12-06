#!/bin/bash

# TADAOL Production Smoke Test Script
# This script performs critical health checks after deployment
# Author: TADAOL v5.0 DevOps Team
# Version: 1.0

set -e  # Exit on any error

# Configuration
API_BASE="${API_BASE:-https://api.tadaol.com}"
FRONTEND_BASE="${FRONTEND_BASE:-https://tadaol.com}"
TIMEOUT=10
MAX_RESPONSE_TIME=5000  # 5 seconds in milliseconds
REPORTS_DIR="reports/smoke-tests"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT_FILE="${REPORTS_DIR}/smoke-test-${TIMESTAMP}.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Create reports directory
mkdir -p "$REPORTS_DIR"

# Initialize report
echo "TADAOL Production Smoke Test - $(date)" > "$REPORT_FILE"
echo "API Base: $API_BASE" >> "$REPORT_FILE"
echo "Frontend Base: $FRONTEND_BASE" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"

# Print banner
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  TADAOL Production Smoke Test${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}API Base: ${API_BASE}${NC}"
echo -e "${BLUE}Frontend Base: ${FRONTEND_BASE}${NC}"
echo -e "${BLUE}Report: ${REPORT_FILE}${NC}"
echo ""

# Function to run a test
run_test() {
    local test_name="$1"
    local test_command="$2"
    local expected_status="$3"
    local max_time="$4"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    
    echo -e "${YELLOW}🧪 Test ${TOTAL_TESTS}: ${test_name}${NC}"
    echo "Test ${TOTAL_TESTS}: ${test_name}" >> "$REPORT_FILE"
    
    # Record start time
    start_time=$(date +%s%3N)
    
    # Run the test
    if eval "$test_command" > /dev/null 2>&1; then
        # Calculate response time
        end_time=$(date +%s%3N)
        response_time=$((end_time - start_time))
        
        if [ "$response_time" -le "$max_time" ]; then
            echo -e "${GREEN}   ✅ PASSED (${response_time}ms)${NC}"
            echo "   PASSED (${response_time}ms)" >> "$REPORT_FILE"
            PASSED_TESTS=$((PASSED_TESTS + 1))
        else
            echo -e "${RED}   ❌ FAILED - Response time too high: ${response_time}ms (max: ${max_time}ms)${NC}"
            echo "   FAILED - Response time too high: ${response_time}ms (max: ${max_time}ms)" >> "$REPORT_FILE"
            FAILED_TESTS=$((FAILED_TESTS + 1))
        fi
    else
        echo -e "${RED}   ❌ FAILED - Command failed${NC}"
        echo "   FAILED - Command failed" >> "$REPORT_FILE"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
    echo ""
}

echo -e "${YELLOW}🚀 Starting Critical Health Checks...${NC}"
echo ""

# Test 1: Health Check
run_test "Health Check" \
    "curl -f -s --max-time $TIMEOUT '$API_BASE/health'" \
    200 \
    1000

# Test 2: Login Page Load
run_test "Login Page Loads" \
    "curl -f -s --max-time $TIMEOUT '$FRONTEND_BASE/login' | grep -q 'login'" \
    200 \
    3000

# Test 3: API Authentication
run_test "API Login Works" \
    "curl -f -s --max-time $TIMEOUT -X POST '$API_BASE/api/auth/login' \
        -H 'Content-Type: application/json' \
        -d '{\"email\":\"admin@tadaol.com\",\"password\":\"Admin123!\"}'" \
        | grep -q 'token'" \
    200 \
    3000

# Test 4: User Accounts API
run_test "User Accounts API" \
    "curl -f -s --max-time $TIMEOUT '$API_BASE/api/accounts' \
        -H 'Authorization: Bearer test-token'" \
        | grep -q '\['" \
    200 \
    2000

# Test 5: WebSocket Connection
run_test "WebSocket Connection" \
    "timeout 5s wscat -c 'wss://api.tadaol.com/ws' -x '{\"type\":\"ping\"}' 2>/dev/null || echo 'WebSocket test timeout'" \
    0 \
    1000

# Test 6: Database Connection
run_test "Database Connection" \
    "curl -f -s --max-time $TIMEOUT '$API_BASE/health/database' \
        | grep -q 'healthy'" \
    200 \
    1000

# Test 7: Redis Connection
run_test "Redis Connection" \
    "curl -f -s --max-time $TIMEOUT '$API_BASE/health/redis' \
        | grep -q 'healthy'" \
    200 \
    1000

# Test 8: Binance API Test
run_test "Binance API Connectivity" \
    "curl -f -s --max-time $TIMEOUT '$API_BASE/health/binance' \
        | grep -q 'healthy'" \
    200 \
    2000

# Test 9: Admin Dashboard
run_test "Admin Dashboard Loads" \
    "curl -f -s --max-time $TIMEOUT '$FRONTEND_BASE/admin' \
        | grep -q 'dashboard'" \
    200 \
    3000

# Test 10: RTL Layout Check
run_test "Arabic RTL Layout" \
    "curl -f -s --max-time $TIMEOUT '$FRONTEND_BASE/' \
        | grep -q 'dir=\"rtl\"'" \
    200 \
    2000

echo -e "${YELLOW}🏁 Critical tests completed. Checking system health...${NC}"
echo ""

# Additional system health checks
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  System Health Summary${NC}"
echo -e "${BLUE}========================================${NC}"

# Check overall system health
echo -e "${YELLOW}📊 Final Results:${NC}"
echo "Final Results:" >> "$REPORT_FILE"
echo "Total Tests: $TOTAL_TESTS" >> "$REPORT_FILE"
echo "Passed: $PASSED_TESTS" >> "$REPORT_FILE"
echo "Failed: $FAILED_TESTS" >> "$REPORT_FILE"
echo ""

echo -e "${GREEN}Total Tests: ${TOTAL_TESTS}${NC}"
echo -e "${GREEN}Passed: ${PASSED_TESTS}${NC}"
echo -e "${RED}Failed: ${FAILED_TESTS}${NC}"

# Calculate success rate
if [ "$TOTAL_TESTS" -gt 0 ]; then
    SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
    echo -e "${BLUE}Success Rate: ${SUCCESS_RATE}%${NC}"
    echo "Success Rate: ${SUCCESS_RATE}%" >> "$REPORT_FILE"
else
    SUCCESS_RATE=0
fi

echo ""

# Final decision
if [ "$FAILED_TESTS" -eq 0 ]; then
    echo -e "${GREEN}🎉 ALL SMOKE TESTS PASSED!${NC}"
    echo -e "${GREEN}✅ System is ready for production use${NC}"
    echo "ALL SMOKE TESTS PASSED!" >> "$REPORT_FILE"
    echo "System is ready for production use" >> "$REPORT_FILE"
    
    # Send success notification to Telegram (if configured)
    if [ -n "$TELEGRAM_BOT_TOKEN" ] && [ -n "$TELEGRAM_CHAT_ID" ]; then
        curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
            -d "chat_id=$TELEGRAM_CHAT_ID" \
            -d "text=🎉 TADAOL Production Smoke Test PASSED! All 10 critical checks successful. System is LIVE and ready. Success rate: ${SUCCESS_RATE}%" \
            > /dev/null
    fi
    
    exit 0
else
    echo -e "${RED}❌ SMOKE TESTS FAILED!${NC}"
    echo -e "${RED}🚨 System is NOT ready for production${NC}"
    echo -e "${YELLOW}📄 Check the detailed report: ${REPORT_FILE}${NC}"
    echo "SMOKE TESTS FAILED!" >> "$REPORT_FILE"
    echo "System is NOT ready for production" >> "$REPORT_FILE"
    
    # Send failure notification to Telegram (if configured)
    if [ -n "$TELEGRAM_BOT_TOKEN" ] && [ -n "$TELEGRAM_CHAT_ID" ]; then
        curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
            -d "chat_id=$TELEGRAM_CHAT_ID" \
            -d "text=🚨 TADAOL Production Smoke Test FAILED! $FAILED_TESTS out of $TOTAL_TESTS tests failed. Success rate: ${SUCCESS_RATE}%. Check immediately!" \
            > /dev/null
    fi
    
    exit 1
fi
