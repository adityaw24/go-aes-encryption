#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Default values
REQUESTS=10000
CONCURRENCY=100
ENDPOINT="encrypt"
PORT=5050

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--requests)
            REQUESTS="$2"
            shift 2
            ;;
        -c|--concurrency)
            CONCURRENCY="$2"
            shift 2
            ;;
        -e|--endpoint)
            ENDPOINT="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -n, --requests      Number of total requests (default: 10000)"
            echo "  -c, --concurrency   Number of concurrent workers (default: 100)"
            echo "  -e, --endpoint      Endpoint to test: health, encrypt, decrypt, generate-key (default: encrypt)"
            echo "  -h, --help          Show this help message"
            echo ""
            echo "Examples:"
            echo "  $0 -n 50000 -c 200 -e encrypt"
            echo "  $0 -n 10000 -c 50 -e health"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use -h or --help for usage information"
            exit 1
            ;;
    esac
done

echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  AES Encryption - Framework Stress Test Comparison  ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Configuration:${NC}"
echo -e "  Total Requests:  ${YELLOW}$REQUESTS${NC}"
echo -e "  Concurrency:     ${YELLOW}$CONCURRENCY${NC}"
echo -e "  Endpoint:        ${YELLOW}$ENDPOINT${NC}"
echo -e "  Port:            ${YELLOW}$PORT${NC}"
echo ""

# Build stress test tool
echo -e "${GREEN}Building stress test tool...${NC}"
cd stress-test
go build -o stress-test main.go
if [ $? -ne 0 ]; then
    echo -e "${RED}Failed to build stress test tool${NC}"
    exit 1
fi
cd ..

# Array of frameworks to test
FRAMEWORKS=("stdhttp" "echo" "gin" "beego")
FRAMEWORK_NAMES=("Standard HTTP" "Echo Framework" "Gin Framework" "Beego Framework")

# Results file
RESULTS_FILE="stress-test-results-$(date +%Y%m%d-%H%M%S).txt"

echo "" > "$RESULTS_FILE"

# Test each framework
for i in "${!FRAMEWORKS[@]}"; do
    FRAMEWORK="${FRAMEWORKS[$i]}"
    FRAMEWORK_NAME="${FRAMEWORK_NAMES[$i]}"

    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${MAGENTA}Testing: $FRAMEWORK_NAME${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    # Stop any running server
    pkill -f "go run main.go" 2>/dev/null
    sleep 2

    # Start server in background
    echo -e "${GREEN}Starting $FRAMEWORK_NAME server...${NC}"
    SERVER_TYPE=$FRAMEWORK PORT=$PORT go run main.go > /dev/null 2>&1 &
    SERVER_PID=$!

    # Wait for server to start
    echo -e "${YELLOW}Waiting for server to be ready...${NC}"
    for i in {1..30}; do
        if curl -s "http://localhost:$PORT/health" > /dev/null 2>&1; then
            echo -e "${GREEN}✓ Server is ready!${NC}"
            break
        fi
        sleep 1
        if [ $i -eq 30 ]; then
            echo -e "${RED}✗ Server failed to start${NC}"
            kill $SERVER_PID 2>/dev/null
            continue 2
        fi
    done

    sleep 2

    # Run stress test
    echo -e "${CYAN}Running stress test...${NC}\n"

    # Save results to file
    echo "═══════════════════════════════════════════════════════" >> "$RESULTS_FILE"
    echo "Framework: $FRAMEWORK_NAME" >> "$RESULTS_FILE"
    echo "═══════════════════════════════════════════════════════" >> "$RESULTS_FILE"

    ./stress-test/stress-test \
        -n $REQUESTS \
        -c $CONCURRENCY \
        -endpoint $ENDPOINT \
        -url "http://localhost:$PORT" | tee -a "$RESULTS_FILE"

    echo "" >> "$RESULTS_FILE"

    # Stop server
    echo -e "\n${YELLOW}Stopping server...${NC}"
    kill $SERVER_PID 2>/dev/null
    sleep 2

    # Add delay between tests
    if [ $i -lt $((${#FRAMEWORKS[@]} - 1)) ]; then
        echo -e "${YELLOW}Waiting 3 seconds before next test...${NC}"
        sleep 3
    fi
done

echo -e "\n${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║            All Framework Tests Completed!            ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Results saved to: ${YELLOW}$RESULTS_FILE${NC}"
echo ""
echo -e "${BLUE}To view results:${NC}"
echo -e "  ${YELLOW}cat $RESULTS_FILE${NC}"
echo ""
