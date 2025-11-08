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
FRAMEWORK="echo"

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
        -f|--framework)
            FRAMEWORK="$2"
            shift 2
            ;;
        -p|--port)
            PORT="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Stress test ALL endpoints concurrently on ONE framework"
            echo ""
            echo "Options:"
            echo "  -n, --requests      Requests per endpoint (default: 5000)"
            echo "  -c, --concurrency   Concurrent workers per endpoint (default: 50)"
            echo "  -f, --framework     Framework to test: stdhttp, echo, gin, beego (default: echo)"
            echo "  -p, --port          Server port (default: 5050)"
            echo "  -h, --help          Show this help message"
            echo ""
            echo "This will test 4 endpoints concurrently:"
            echo "  - /health"
            echo "  - /encrypt"
            echo "  - /decrypt"
            echo "  - /generate-key"
            echo ""
            echo "Examples:"
            echo "  $0 -n 10000 -c 100 -f echo"
            echo "  $0 -n 5000 -c 50 -f gin"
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

# Framework name mapping
case $FRAMEWORK in
    stdhttp) FRAMEWORK_NAME="Standard HTTP" ;;
    echo) FRAMEWORK_NAME="Echo Framework" ;;
    gin) FRAMEWORK_NAME="Gin Framework" ;;
    beego) FRAMEWORK_NAME="Beego Framework" ;;
    *)
        echo -e "${RED}Unknown framework: $FRAMEWORK${NC}"
        echo "Valid options: stdhttp, echo, gin, beego"
        exit 1
        ;;
esac

echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║          Multi-Endpoint Concurrent Stress Test                   ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Configuration:${NC}"
echo -e "  Framework:              ${MAGENTA}$FRAMEWORK_NAME${NC}"
echo -e "  Requests per Endpoint:  ${YELLOW}$REQUESTS_PER_ENDPOINT${NC}"
echo -e "  Total Requests:         ${YELLOW}$TOTAL_REQUESTS${NC} ${BLUE}(4 endpoints × $REQUESTS_PER_ENDPOINT)${NC}"
echo -e "  Concurrency per Endpoint: ${YELLOW}$CONCURRENCY${NC}"
echo -e "  Total Concurrent Workers: ${YELLOW}$((CONCURRENCY * 4))${NC}"
echo -e "  Port:                   ${YELLOW}$PORT${NC}"
echo ""
echo -e "${MAGENTA}Endpoints being tested simultaneously:${NC}"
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

# Check if server is running
echo -e "${GREEN}Checking if server is running on port $PORT...${NC}"
if ! curl -s "http://localhost:$PORT/health" > /dev/null 2>&1; then
    echo -e "${YELLOW}Server is not running. Starting $FRAMEWORK_NAME server...${NC}"
    SERVER_TYPE=$FRAMEWORK PORT=$PORT TLS_ENABLED=false go run main.go > /dev/null 2>&1 &
    SERVER_PID=$!
    STARTED_SERVER=true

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
            exit 1
        fi
    done
else
    echo -e "${GREEN}✓ Server is already running${NC}"
    STARTED_SERVER=false
fi

sleep 2

# Create results directory
RESULTS_DIR="stress-test-results"
mkdir -p "$RESULTS_DIR"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
TEMP_DIR="$RESULTS_DIR/temp_concurrent_$TIMESTAMP"
mkdir -p "$TEMP_DIR"

# Function to run stress test for an endpoint
run_endpoint_test() {
    local endpoint=$1
    local output_file=$2

    ./stress-test/stress-test \
        -n $REQUESTS_PER_ENDPOINT \
        -c $CONCURRENCY \
        -endpoint $endpoint \
        -url "http://localhost:$PORT" > "$output_file" 2>&1
}

echo -e "${CYAN}Starting concurrent tests on all endpoints...${NC}"
echo ""

# Record start time
START_TIME=$(date +%s)

# Run all tests in parallel with progress indicators
echo -e "${BLUE}⏳ Launching tests...${NC}"

run_endpoint_test "health" "$TEMP_DIR/health.txt" &
PID_HEALTH=$!
echo -e "${YELLOW}  • /health started (PID: $PID_HEALTH)${NC}"

run_endpoint_test "encrypt" "$TEMP_DIR/encrypt.txt" &
PID_ENCRYPT=$!
echo -e "${YELLOW}  • /encrypt started (PID: $PID_ENCRYPT)${NC}"

run_endpoint_test "decrypt" "$TEMP_DIR/decrypt.txt" &
PID_DECRYPT=$!
echo -e "${YELLOW}  • /decrypt started (PID: $PID_DECRYPT)${NC}"

run_endpoint_test "generate-key" "$TEMP_DIR/generate-key.txt" &
PID_GENKEY=$!
echo -e "${YELLOW}  • /generate-key started (PID: $PID_GENKEY)${NC}"

echo ""
echo -e "${CYAN}Running all tests concurrently...${NC}"
echo ""

# Wait for all tests to complete with progress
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
echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  All endpoints completed in ${YELLOW}${DURATION}s${NC}${CYAN}                               ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Display results
echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════════${NC}"
echo -e "${MAGENTA}                    RESULTS - $FRAMEWORK_NAME${NC}"
echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════════${NC}"
echo ""

for endpoint in health encrypt decrypt generate-key; do
    ENDPOINT_FILE="$TEMP_DIR/$endpoint.txt"

    if [ -f "$ENDPOINT_FILE" ]; then
        REQ_SEC=$(grep "Requests/sec:" "$ENDPOINT_FILE" | awk '{print $2}')
        SUCCESS=$(grep "Successful:" "$ENDPOINT_FILE" | awk '{print $2}')
        TOTAL=$(grep "Total Requests:" "$ENDPOINT_FILE" | awk '{print $3}')
        P50=$(grep "Median (p50):" "$ENDPOINT_FILE" | awk '{print $3}')
        P95=$(grep "p95:" "$ENDPOINT_FILE" | awk '{print $2}')
        P99=$(grep "p99:" "$ENDPOINT_FILE" | awk '{print $2}')
        AVG=$(grep "Average:" "$ENDPOINT_FILE" | awk '{print $2}')

        echo -e "${CYAN}Endpoint: /$endpoint${NC}"
        echo -e "  Throughput:    ${GREEN}$REQ_SEC req/s${NC}"
        echo -e "  Success Rate:  ${GREEN}$SUCCESS / $TOTAL${NC}"
        echo -e "  Average:       ${BLUE}$AVG${NC}"
        echo -e "  p50:           ${BLUE}$P50${NC}"
        echo -e "  p95:           ${BLUE}$P95${NC}"
        echo -e "  p99:           ${BLUE}$P99${NC}"
        echo ""
    fi
done

echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════════${NC}"
echo ""

# Save summary
SUMMARY_FILE="$RESULTS_DIR/concurrent-$FRAMEWORK-$TIMESTAMP.txt"
echo "═══════════════════════════════════════════════════════════════════" > "$SUMMARY_FILE"
echo "  Multi-Endpoint Concurrent Stress Test" >> "$SUMMARY_FILE"
echo "  Framework: $FRAMEWORK_NAME" >> "$SUMMARY_FILE"
echo "  Generated: $(date)" >> "$SUMMARY_FILE"
echo "═══════════════════════════════════════════════════════════════════" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"
echo "Configuration:" >> "$SUMMARY_FILE"
echo "  - Requests per endpoint: $REQUESTS_PER_ENDPOINT" >> "$SUMMARY_FILE"
echo "  - Concurrency per endpoint: $CONCURRENCY" >> "$SUMMARY_FILE"
echo "  - Total requests: $TOTAL_REQUESTS" >> "$SUMMARY_FILE"
echo "  - Total concurrent workers: $((CONCURRENCY * 4))" >> "$SUMMARY_FILE"
echo "  - Total duration: ${DURATION}s" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"
echo "───────────────────────────────────────────────────────────────────" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"

for endpoint in health encrypt decrypt generate-key; do
    ENDPOINT_FILE="$TEMP_DIR/$endpoint.txt"
    if [ -f "$ENDPOINT_FILE" ]; then
        echo "Endpoint: /$endpoint" >> "$SUMMARY_FILE"
        cat "$ENDPOINT_FILE" >> "$SUMMARY_FILE"
        echo "" >> "$SUMMARY_FILE"
        echo "───────────────────────────────────────────────────────────────────" >> "$SUMMARY_FILE"
        echo "" >> "$SUMMARY_FILE"
    fi
done

echo -e "${GREEN}Results saved to: ${YELLOW}$SUMMARY_FILE${NC}"
echo ""

# Clean up
# rm -rf "$TEMP_DIR"

# Stop server if we started it
if [ "$STARTED_SERVER" = true ]; then
    echo -e "${YELLOW}Stopping server...${NC}"
    kill $SERVER_PID 2>/dev/null
fi

echo -e "${GREEN}✓ Test completed successfully!${NC}"
