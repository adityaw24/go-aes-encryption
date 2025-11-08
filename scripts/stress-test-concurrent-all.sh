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
REQUESTS_PER_ENDPOINT=5000
CONCURRENCY=50
PORT=5050

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--requests)
            REQUESTS_PER_ENDPOINT="$2"
            shift 2
            ;;
        -c|--concurrency)
            CONCURRENCY="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Stress test ALL endpoints concurrently on ALL frameworks"
            echo ""
            echo "Options:"
            echo "  -n, --requests      Requests per endpoint (default: 5000)"
            echo "  -c, --concurrency   Concurrent workers per endpoint (default: 50)"
            echo "  -h, --help          Show this help message"
            echo ""
            echo "This will test 4 endpoints concurrently:"
            echo "  - /health"
            echo "  - /encrypt"
            echo "  - /decrypt"
            echo "  - /generate-key"
            echo ""
            echo "Examples:"
            echo "  $0 -n 10000 -c 100"
            echo "  $0 -n 5000 -c 50"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use -h or --help for usage information"
            exit 1
            ;;
    esac
done

TOTAL_REQUESTS=$((REQUESTS_PER_ENDPOINT * 4))

echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  Multi-Endpoint Concurrent Stress Test - All Frameworks         ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Configuration:${NC}"
echo -e "  Requests per Endpoint:  ${YELLOW}$REQUESTS_PER_ENDPOINT${NC}"
echo -e "  Total Requests:         ${YELLOW}$TOTAL_REQUESTS${NC} ${BLUE}(4 endpoints × $REQUESTS_PER_ENDPOINT)${NC}"
echo -e "  Concurrency per Endpoint: ${YELLOW}$CONCURRENCY${NC}"
echo -e "  Total Concurrent Workers: ${YELLOW}$((CONCURRENCY * 4))${NC}"
echo -e "  Port:                   ${YELLOW}$PORT${NC}"
echo ""
echo -e "${MAGENTA}Endpoints being tested:${NC}"
echo -e "  1. ${CYAN}/health${NC}       - Health check endpoint"
echo -e "  2. ${CYAN}/encrypt${NC}      - Encryption endpoint"
echo -e "  3. ${CYAN}/decrypt${NC}      - Decryption endpoint"
echo -e "  4. ${CYAN}/generate-key${NC} - Key generation endpoint"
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

# Results directory
RESULTS_DIR="stress-test-results"
mkdir -p "$RESULTS_DIR"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
RESULTS_FILE="$RESULTS_DIR/concurrent-all-$TIMESTAMP.txt"

# Summary file
SUMMARY_FILE="$RESULTS_DIR/summary-$TIMESTAMP.txt"

echo "" > "$RESULTS_FILE"
echo "═══════════════════════════════════════════════════════════════════" > "$SUMMARY_FILE"
echo "  Multi-Endpoint Concurrent Stress Test - Summary" >> "$SUMMARY_FILE"
echo "  Generated: $(date)" >> "$SUMMARY_FILE"
echo "═══════════════════════════════════════════════════════════════════" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"
echo "Configuration:" >> "$SUMMARY_FILE"
echo "  - Requests per endpoint: $REQUESTS_PER_ENDPOINT" >> "$SUMMARY_FILE"
echo "  - Concurrency per endpoint: $CONCURRENCY" >> "$SUMMARY_FILE"
echo "  - Total requests: $TOTAL_REQUESTS" >> "$SUMMARY_FILE"
echo "  - Total concurrent workers: $((CONCURRENCY * 4))" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"
echo "───────────────────────────────────────────────────────────────────" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"

# Function to run stress test for an endpoint
run_endpoint_test() {
    local endpoint=$1
    local framework=$2
    local output_file=$3

    ./stress-test/stress-test \
        -n $REQUESTS_PER_ENDPOINT \
        -c $CONCURRENCY \
        -endpoint $endpoint \
        -url "http://localhost:$PORT" > "$output_file" 2>&1
}

# Test each framework
for i in "${!FRAMEWORKS[@]}"; do
    FRAMEWORK="${FRAMEWORKS[$i]}"
    FRAMEWORK_NAME="${FRAMEWORK_NAMES[$i]}"

    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${MAGENTA}Testing: $FRAMEWORK_NAME${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    # Stop any running server
    pkill -f "go run main.go" 2>/dev/null
    sleep 2

    # Start server in background
    echo -e "${GREEN}Starting $FRAMEWORK_NAME server...${NC}"
    SERVER_TYPE=$FRAMEWORK PORT=$PORT TLS_ENABLED=false go run main.go > /dev/null 2>&1 &
    SERVER_PID=$!

    # Wait for server to start
    echo -e "${YELLOW}Waiting for server to be ready...${NC}"
    for j in {1..30}; do
        if curl -s "http://localhost:$PORT/health" > /dev/null 2>&1; then
            echo -e "${GREEN}✓ Server is ready!${NC}"
            break
        fi
        sleep 1
        if [ $j -eq 30 ]; then
            echo -e "${RED}✗ Server failed to start${NC}"
            kill $SERVER_PID 2>/dev/null
            continue 2
        fi
    done

    sleep 2

    # Create temp directory for this framework
    FRAMEWORK_RESULTS_DIR="$RESULTS_DIR/temp_$FRAMEWORK"
    mkdir -p "$FRAMEWORK_RESULTS_DIR"

    # Start all endpoint tests concurrently
    echo -e "${CYAN}Running concurrent tests on all endpoints...${NC}"
    echo -e "${YELLOW}Endpoints running simultaneously:${NC}"
    echo -e "  • /health"
    echo -e "  • /encrypt"
    echo -e "  • /decrypt"
    echo -e "  • /generate-key"
    echo ""

    # Record start time
    START_TIME=$(date +%s)

    # Run all tests in parallel
    run_endpoint_test "health" "$FRAMEWORK" "$FRAMEWORK_RESULTS_DIR/health.txt" &
    PID_HEALTH=$!

    run_endpoint_test "encrypt" "$FRAMEWORK" "$FRAMEWORK_RESULTS_DIR/encrypt.txt" &
    PID_ENCRYPT=$!

    run_endpoint_test "decrypt" "$FRAMEWORK" "$FRAMEWORK_RESULTS_DIR/decrypt.txt" &
    PID_DECRYPT=$!

    run_endpoint_test "generate-key" "$FRAMEWORK" "$FRAMEWORK_RESULTS_DIR/generate-key.txt" &
    PID_GENKEY=$!

    # Show progress
    echo -e "${BLUE}⏳ Running tests...${NC}"

    # Wait for all tests to complete
    wait $PID_HEALTH
    echo -e "${GREEN}  ✓ Health endpoint completed${NC}"

    wait $PID_ENCRYPT
    echo -e "${GREEN}  ✓ Encrypt endpoint completed${NC}"

    wait $PID_DECRYPT
    echo -e "${GREEN}  ✓ Decrypt endpoint completed${NC}"

    wait $PID_GENKEY
    echo -e "${GREEN}  ✓ Generate-key endpoint completed${NC}"

    # Record end time
    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))

    echo ""
    echo -e "${CYAN}All endpoints completed in ${YELLOW}${DURATION}s${NC}"
    echo ""

    # Save results to main file
    echo "═══════════════════════════════════════════════════════════════════" >> "$RESULTS_FILE"
    echo "Framework: $FRAMEWORK_NAME" >> "$RESULTS_FILE"
    echo "Total Duration: ${DURATION}s" >> "$RESULTS_FILE"
    echo "═══════════════════════════════════════════════════════════════════" >> "$RESULTS_FILE"
    echo "" >> "$RESULTS_FILE"

    # Add to summary
    echo "Framework: $FRAMEWORK_NAME" >> "$SUMMARY_FILE"
    echo "  Total Duration: ${DURATION}s" >> "$SUMMARY_FILE"

    # Process each endpoint result
    for endpoint in health encrypt decrypt generate-key; do
        ENDPOINT_FILE="$FRAMEWORK_RESULTS_DIR/$endpoint.txt"

        if [ -f "$ENDPOINT_FILE" ]; then
            echo "─────────────────────────────────────────────────────────────" >> "$RESULTS_FILE"
            echo "Endpoint: /$endpoint" >> "$RESULTS_FILE"
            echo "─────────────────────────────────────────────────────────────" >> "$RESULTS_FILE"
            cat "$ENDPOINT_FILE" >> "$RESULTS_FILE"
            echo "" >> "$RESULTS_FILE"

            # Extract key metrics for summary
            REQ_SEC=$(grep "Requests/sec:" "$ENDPOINT_FILE" | awk '{print $2}')
            P95=$(grep "p95:" "$ENDPOINT_FILE" | awk '{print $2}')

            echo "  /$endpoint: $REQ_SEC req/s (p95: $P95)" >> "$SUMMARY_FILE"
        fi
    done

    echo "" >> "$SUMMARY_FILE"
    echo "───────────────────────────────────────────────────────────────────" >> "$SUMMARY_FILE"
    echo "" >> "$SUMMARY_FILE"

    # Display summary for this framework
    echo -e "${CYAN}Results for $FRAMEWORK_NAME:${NC}"
    echo ""

    for endpoint in health encrypt decrypt generate-key; do
        ENDPOINT_FILE="$FRAMEWORK_RESULTS_DIR/$endpoint.txt"
        if [ -f "$ENDPOINT_FILE" ]; then
            REQ_SEC=$(grep "Requests/sec:" "$ENDPOINT_FILE" | awk '{print $2}')
            SUCCESS=$(grep "Successful:" "$ENDPOINT_FILE" | awk '{print $2}')
            P50=$(grep "Median (p50):" "$ENDPOINT_FILE" | awk '{print $3}')
            P95=$(grep "p95:" "$ENDPOINT_FILE" | awk '{print $2}')

            echo -e "  ${YELLOW}/$endpoint${NC}"
            echo -e "    Throughput: ${GREEN}$REQ_SEC req/s${NC}"
            echo -e "    Success:    ${GREEN}$SUCCESS${NC}"
            echo -e "    p50:        ${BLUE}$P50${NC}"
            echo -e "    p95:        ${BLUE}$P95${NC}"
            echo ""
        fi
    done

    # Clean up temp directory
    # rm -rf "$FRAMEWORK_RESULTS_DIR"

    # Stop server
    echo -e "${YELLOW}Stopping server...${NC}"
    kill $SERVER_PID 2>/dev/null
    sleep 2

    # Add delay between frameworks
    if [ $i -lt $((${#FRAMEWORKS[@]} - 1)) ]; then
        echo -e "${YELLOW}Waiting 5 seconds before next framework...${NC}"
        sleep 5
    fi
done

# Finish summary
echo "═══════════════════════════════════════════════════════════════════" >> "$SUMMARY_FILE"
echo "End of Report" >> "$SUMMARY_FILE"
echo "═══════════════════════════════════════════════════════════════════" >> "$SUMMARY_FILE"

echo -e "\n${CYAN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║              All Framework Tests Completed!                      ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Results saved to:${NC}"
echo -e "  ${YELLOW}Detailed: $RESULTS_FILE${NC}"
echo -e "  ${YELLOW}Summary:  $SUMMARY_FILE${NC}"
echo ""
echo -e "${BLUE}To view results:${NC}"
echo -e "  ${YELLOW}cat $SUMMARY_FILE${NC}"
echo -e "  ${YELLOW}cat $RESULTS_FILE${NC}"
echo ""

# Display summary
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}                           SUMMARY                                 ${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════${NC}"
cat "$SUMMARY_FILE"
