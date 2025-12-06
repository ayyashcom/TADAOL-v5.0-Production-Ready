#!/bin/bash

# TADAOL API Tests - Newman Automation Script
# This script runs comprehensive API tests using Newman
# Author: TADAOL v5.0 Testing Team
# Version: 1.0

set -e  # Exit on any error

# Configuration
COLLECTION_FILE="tests/postman/TADAOL-API-Complete-Collection.json"
ENVIRONMENT_FILE="tests/newman/environments/production.postman_environment.json"
REPORTS_DIR="reports/api-tests"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT_NAME="tadaol-api-test-${TIMESTAMP}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print banner
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  TADAOL API Tests - Newman Runner${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if Newman is installed
if ! command -v newman &> /dev/null; then
    echo -e "${RED}❌ Newman is not installed. Please install it first:${NC}"
    echo -e "${YELLOW}npm install -g newman${NC}"
    exit 1
fi

# Check if collection file exists
if [ ! -f "$COLLECTION_FILE" ]; then
    echo -e "${RED}❌ Collection file not found: $COLLECTION_FILE${NC}"
    exit 1
fi

# Create reports directory
mkdir -p "$REPORTS_DIR"

echo -e "${GREEN}🚀 Starting TADAOL API Tests...${NC}"
echo -e "${BLUE}Collection: ${COLLECTION_FILE}${NC}"
echo -e "${BLUE}Reports Directory: ${REPORTS_DIR}${NC}"
echo ""

# Run Newman tests with multiple reporters
echo -e "${YELLOW}📊 Running API Tests...${NC}"

newman run "$COLLECTION_FILE" \
    --environment "$ENVIRONMENT_FILE" \
    --reporters cli,junit,html,json \
    --reporter-junit-export "${REPORTS_DIR}/${REPORT_NAME}-junit.xml" \
    --reporter-html-export "${REPORTS_DIR}/${REPORT_NAME}.html" \
    --reporter-json-export "${REPORTS_DIR}/${REPORT_NAME}.json" \
    --bail \
    --color on

# Check exit status
if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✅ All API tests passed successfully!${NC}"
    echo -e "${GREEN}📄 Reports generated:${NC}"
    echo -e "${BLUE}   HTML: ${REPORTS_DIR}/${REPORT_NAME}.html${NC}"
    echo -e "${BLUE}   JSON: ${REPORTS_DIR}/${REPORT_NAME}.json${NC}"
    echo -e "${BLUE}   JUnit: ${REPORTS_DIR}/${REPORT_NAME}-junit.xml${NC}"
else
    echo ""
    echo -e "${RED}❌ Some API tests failed!${NC}"
    echo -e "${YELLOW}📄 Check the reports for details:${NC}"
    echo -e "${BLUE}   HTML: ${REPORTS_DIR}/${REPORT_NAME}.html${NC}"
    echo -e "${BLUE}   JSON: ${REPORTS_DIR}/${REPORT_NAME}.json${NC}"
    exit 1
fi

# Generate summary
echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Test Summary${NC}"
echo -e "${BLUE}========================================${NC}"

if [ -f "${REPORTS_DIR}/${REPORT_NAME}.json" ]; then
    # Extract test statistics from JSON report
    TOTAL_TESTS=$(cat "${REPORTS_DIR}/${REPORT_NAME}.json" | jq '.run.stats.tests.total // 0')
    PASSED_TESTS=$(cat "${REPORTS_DIR}/${REPORT_NAME}.json" | jq '.run.stats.tests.passed // 0')
    FAILED_TESTS=$(cat "${REPORTS_DIR}/${REPORT_NAME}.json" | jq '.run.stats.tests.failed // 0')
    
    echo -e "${GREEN}Total Tests: ${TOTAL_TESTS}${NC}"
    echo -e "${GREEN}Passed: ${PASSED_TESTS}${NC}"
    echo -e "${RED}Failed: ${FAILED_TESTS}${NC}"
    
    if [ "$FAILED_TESTS" -eq 0 ]; then
        SUCCESS_RATE="100"
    else
        SUCCESS_RATE=$(echo "scale=2; ($PASSED_TESTS * 100) / $TOTAL_TESTS" | bc -l 2>/dev/null || echo "0")
    fi
    
    echo -e "${BLUE}Success Rate: ${SUCCESS_RATE}%${NC}"
    
    # Check if we meet the 90% coverage requirement
    if (( $(echo "$SUCCESS_RATE >= 90" | bc -l) )); then
        echo -e "${GREEN}✅ API Coverage Requirement Met (≥90%)${NC}"
    else
        echo -e "${RED}❌ API Coverage Requirement Not Met (<90%)${NC}"
        exit 1
    fi
fi

echo ""
echo -e "${GREEN}🎉 API Testing completed successfully!${NC}"
