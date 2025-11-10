#!/bin/bash

# =============================================================================
# Unified Performance Testing Script
# =============================================================================
# This script combines all stress testing capabilities:
# 1. Single endpoint test
# 2. Multi-endpoint concurrent test (single framework)
# 3. Multi-endpoint concurrent test (all frameworks)
# 4. Auto-updates PERFORMANCE_RESULTS.md with latest results
# =============================================================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Default values
MODE="all"  # Options: single-endpoint, single-framework, all
REQUESTS=3000
CONCURRENCY=30
ENDPOINT="encrypt"
FRAMEWORK="echo"
PORT=5050
UPDATE_DOCS=true

# Help function
show_help() {
    cat << EOF
${CYAN}╔════════════════════════════════════════════════════════════════╗${NC}
${CYAN}║       Unified Performance Testing & Documentation Tool        ║${NC}
${CYAN}╚════════════════════════════════════════════════════════════════╝${NC}

${GREEN}Usage:${NC} $0 [MODE] [OPTIONS]

${YELLOW}Test Modes:${NC}
  --single-endpoint      Test one endpoint on one framework
  --single-framework     Test all endpoints on one framework (concurrent)
  --all                  Test all endpoints on all frameworks (default)

${YELLOW}Options:${NC}
  -n, --requests N       Requests per endpoint (default: 3000)
  -c, --concurrency N    Concurrent workers per endpoint (default: 30)
  -e, --endpoint E       Endpoint for single-endpoint mode
                         Options: health, encrypt, decrypt, generate-key
  -f, --framework F      Framework to test
                         Options: stdhttp, echo, gin, beego (default: echo)
  -p, --port N           Server port (default: 5050)
  --no-update           Skip updating PERFORMANCE_RESULTS.md
  -h, --help            Show this help

${YELLOW}Examples:${NC}
  ${GREEN}# Test all frameworks (comprehensive, updates docs)${NC}
  $0 --all -n 5000 -c 50

  ${GREEN}# Test single framework${NC}
  $0 --single-framework -f gin -n 3000 -c 30

  ${GREEN}# Test single endpoint${NC}
  $0 --single-endpoint -f echo -e encrypt -n 10000 -c 100

  ${GREEN}# Quick test without updating docs${NC}
  $0 --single-framework -f echo -n 1000 -c 10 --no-update

EOF
    exit 0
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --single-endpoint) MODE="single-endpoint"; shift ;;
        --single-framework) MODE="single-framework"; shift ;;
        --all) MODE="all"; shift ;;
        -n|--requests) REQUESTS="$2"; shift 2 ;;
        -c|--concurrency) CONCURRENCY="$2"; shift 2 ;;
        -e|--endpoint) ENDPOINT="$2"; shift 2 ;;
        -f|--framework) FRAMEWORK="$2"; shift 2 ;;
        -p|--port) PORT="$2"; shift 2 ;;
        --no-update) UPDATE_DOCS=false; shift ;;
        -h|--help) show_help ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            echo "Use -h or --help for usage information"
            exit 1
            ;;
    esac
done

# Framework name mapping
get_framework_name() {
    case $1 in
        stdhttp) echo "Standard HTTP" ;;
        echo) echo "Echo Framework" ;;
        gin) echo "Gin Framework" ;;
        beego) echo "Beego Framework" ;;
        *) echo "Unknown"; return 1 ;;
    esac
}

# Build stress test tool
build_stress_tool() {
    echo -e "${GREEN}Building stress test tool...${NC}"
    cd stress-test
    go build -o stress-test main.go
    if [ $? -ne 0 ]; then
        echo -e "${RED}Failed to build stress test tool${NC}"
        exit 1
    fi
    cd ..
}

# Start server
start_server() {
    local fw=$1
    local port=$2

    echo -e "${GREEN}Starting $(get_framework_name $fw) server...${NC}"
    SERVER_TYPE=$fw PORT=$port TLS_ENABLED=false go run main.go > /dev/null 2>&1 &
    SERVER_PID=$!

    echo -e "${YELLOW}Waiting for server to be ready...${NC}"
    for i in {1..30}; do
        if curl -s "http://localhost:$port/health" > /dev/null 2>&1; then
            echo -e "${GREEN}✓ Server is ready!${NC}"
            return 0
        fi
        sleep 1
    done

    echo -e "${RED}✗ Server failed to start${NC}"
    return 1
}

# Stop server
stop_server() {
    if [ ! -z "$SERVER_PID" ]; then
        echo -e "${YELLOW}Stopping server...${NC}"
        kill $SERVER_PID 2>/dev/null
        sleep 2
    fi
}

# Run single endpoint test
run_single_endpoint() {
    local fw=$1
    local endpoint=$2
    local requests=$3
    local concurrency=$4
    local port=$5

    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${MAGENTA}Testing: $(get_framework_name $fw) - /$endpoint${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    pkill -f "go run main.go" 2>/dev/null
    sleep 2

    start_server $fw $port || return 1
    sleep 2

    ./stress-test/stress-test \
        -n $requests \
        -c $concurrency \
        -endpoint $endpoint \
        -url "http://localhost:$port"

    stop_server
}

# Run multi-endpoint concurrent test
run_multi_endpoint() {
    local fw=$1
    local requests=$2
    local concurrency=$3
    local port=$4
    local output_dir=$5

    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${MAGENTA}Testing: $(get_framework_name $fw)${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    pkill -f "go run main.go" 2>/dev/null
    sleep 2

    start_server $fw $port || return 1
    sleep 2

    echo -e "${CYAN}Running concurrent tests on all endpoints...${NC}"

    local temp_dir="$output_dir/temp_$fw"
    mkdir -p "$temp_dir"

    # Run all endpoints in parallel
    ./stress-test/stress-test -n $requests -c $concurrency -endpoint health -url "http://localhost:$port" > "$temp_dir/health.txt" 2>&1 &
    local PID_HEALTH=$!

    ./stress-test/stress-test -n $requests -c $concurrency -endpoint encrypt -url "http://localhost:$port" > "$temp_dir/encrypt.txt" 2>&1 &
    local PID_ENCRYPT=$!

    ./stress-test/stress-test -n $requests -c $concurrency -endpoint decrypt -url "http://localhost:$port" > "$temp_dir/decrypt.txt" 2>&1 &
    local PID_DECRYPT=$!

    ./stress-test/stress-test -n $requests -c $concurrency -endpoint generate-key -url "http://localhost:$port" > "$temp_dir/generate-key.txt" 2>&1 &
    local PID_GENKEY=$!

    # Wait for completion
    wait $PID_HEALTH && echo -e "${GREEN}  ✓ Health endpoint completed${NC}"
    wait $PID_ENCRYPT && echo -e "${GREEN}  ✓ Encrypt endpoint completed${NC}"
    wait $PID_DECRYPT && echo -e "${GREEN}  ✓ Decrypt endpoint completed${NC}"
    wait $PID_GENKEY && echo -e "${GREEN}  ✓ Generate-key endpoint completed${NC}"

    # Display results
    echo -e "\n${CYAN}Results for $(get_framework_name $fw):${NC}\n"
    for endpoint in health encrypt decrypt generate-key; do
        local file="$temp_dir/$endpoint.txt"
        if [ -f "$file" ]; then
            local throughput=$(grep "Requests/sec:" "$file" | awk '{print $2}')
            local p95=$(grep "p95:" "$file" | awk '{print $2}')
            echo -e "  ${YELLOW}/$endpoint${NC}"
            echo -e "    Throughput: ${GREEN}$throughput req/s${NC}"
            echo -e "    p95:        ${BLUE}$p95${NC}"
        fi
    done

    stop_server
}

# Update PERFORMANCE_RESULTS.md
update_performance_doc() {
    local results_file=$1

    if [ ! -f "$results_file" ]; then
        echo -e "${YELLOW}No results file to update documentation${NC}"
        return
    fi

    echo -e "\n${CYAN}Updating PERFORMANCE_RESULTS.md...${NC}"

    # Extract key metrics
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")

    # Create update section
    cat > /tmp/perf_update.txt << EOF

---

## 🔄 Latest Update: $timestamp

### Test Configuration
- **Requests per Endpoint**: $REQUESTS
- **Concurrency per Endpoint**: $CONCURRENCY workers
- **Total Concurrent Workers**: $((CONCURRENCY * 4))

### Results Summary

EOF

    # Add results from summary file
    if [ -f "$results_file" ]; then
        tail -n +3 "$results_file" >> /tmp/perf_update.txt
    fi

    # Backup original
    cp PERFORMANCE_RESULTS.md PERFORMANCE_RESULTS.md.bak

    # Insert update before the "Generated" section
    awk '
        /^---$/ && !inserted && /Generated/ {
            system("cat /tmp/perf_update.txt")
            inserted=1
        }
        {print}
    ' PERFORMANCE_RESULTS.md.bak > PERFORMANCE_RESULTS.md

    rm -f /tmp/perf_update.txt

    echo -e "${GREEN}✓ PERFORMANCE_RESULTS.md updated${NC}"
}

# =============================================================================
# Main Execution
# =============================================================================

echo -e "${CYAN}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║          Unified Performance Testing Tool                      ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Build tool
build_stress_tool

# Create results directory
RESULTS_DIR="stress-test-results"
mkdir -p "$RESULTS_DIR"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

case $MODE in
    single-endpoint)
        echo -e "${GREEN}Mode: Single Endpoint Test${NC}"
        echo -e "  Framework: $(get_framework_name $FRAMEWORK)"
        echo -e "  Endpoint: /$ENDPOINT"
        echo -e "  Requests: $REQUESTS"
        echo -e "  Concurrency: $CONCURRENCY"
        echo ""

        run_single_endpoint $FRAMEWORK $ENDPOINT $REQUESTS $CONCURRENCY $PORT
        ;;

    single-framework)
        echo -e "${GREEN}Mode: Multi-Endpoint Test (Single Framework)${NC}"
        echo -e "  Framework: $(get_framework_name $FRAMEWORK)"
        echo -e "  Requests per endpoint: $REQUESTS"
        echo -e "  Concurrency per endpoint: $CONCURRENCY"
        echo -e "  Total requests: $((REQUESTS * 4))"
        echo ""

        RESULTS_FILE="$RESULTS_DIR/single-fw-$FRAMEWORK-$TIMESTAMP.txt"
        run_multi_endpoint $FRAMEWORK $REQUESTS $CONCURRENCY $PORT $RESULTS_DIR | tee "$RESULTS_FILE"

        if [ "$UPDATE_DOCS" = true ]; then
            update_performance_doc "$RESULTS_FILE"
        fi
        ;;

    all)
        echo -e "${GREEN}Mode: Multi-Endpoint Test (All Frameworks)${NC}"
        echo -e "  Requests per endpoint: $REQUESTS"
        echo -e "  Concurrency per endpoint: $CONCURRENCY"
        echo -e "  Total requests per framework: $((REQUESTS * 4))"
        echo ""

        SUMMARY_FILE="$RESULTS_DIR/summary-$TIMESTAMP.txt"
        DETAIL_FILE="$RESULTS_DIR/concurrent-all-$TIMESTAMP.txt"

        # Create summary header
        cat > "$SUMMARY_FILE" << EOF
═══════════════════════════════════════════════════════════════════
  Multi-Endpoint Concurrent Stress Test - Summary
  Generated: $(date)
═══════════════════════════════════════════════════════════════════

Configuration:
  - Requests per endpoint: $REQUESTS
  - Concurrency per endpoint: $CONCURRENCY
  - Total requests: $((REQUESTS * 4))
  - Total concurrent workers: $((CONCURRENCY * 4))

───────────────────────────────────────────────────────────────────

EOF

        # Test each framework
        for fw in stdhttp echo gin beego; do
            START=$(date +%s)

            run_multi_endpoint $fw $REQUESTS $CONCURRENCY $PORT $RESULTS_DIR | tee -a "$DETAIL_FILE"

            END=$(date +%s)
            DURATION=$((END - START))

            # Add to summary
            echo "Framework: $(get_framework_name $fw)" >> "$SUMMARY_FILE"
            echo "  Total Duration: ${DURATION}s" >> "$SUMMARY_FILE"

            # Extract metrics
            temp_dir="$RESULTS_DIR/temp_$fw"
            for endpoint in health encrypt decrypt generate-key; do
                if [ -f "$temp_dir/$endpoint.txt" ]; then
                    throughput=$(grep "Requests/sec:" "$temp_dir/$endpoint.txt" | awk '{print $2}')
                    p95=$(grep "p95:" "$temp_dir/$endpoint.txt" | awk '{print $2}')
                    echo "  /$endpoint: $throughput req/s (p95: $p95)" >> "$SUMMARY_FILE"
                fi
            done

            echo "" >> "$SUMMARY_FILE"
            echo "───────────────────────────────────────────────────────────────────" >> "$SUMMARY_FILE"
            echo "" >> "$SUMMARY_FILE"

            sleep 3
        done

        # Close summary
        echo "═══════════════════════════════════════════════════════════════════" >> "$SUMMARY_FILE"
        echo "End of Report" >> "$SUMMARY_FILE"
        echo "═══════════════════════════════════════════════════════════════════" >> "$SUMMARY_FILE"

        echo -e "\n${CYAN}╔════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║              All Framework Tests Completed!                    ║${NC}"
        echo -e "${CYAN}╚════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}Results saved to:${NC}"
        echo -e "  ${YELLOW}Summary:  $SUMMARY_FILE${NC}"
        echo -e "  ${YELLOW}Detailed: $DETAIL_FILE${NC}"
        echo ""

        # Display summary
        echo -e "${CYAN}═══════════════════════════════════════════════════════════════════${NC}"
        echo -e "${CYAN}                           SUMMARY                                 ${NC}"
        echo -e "${CYAN}═══════════════════════════════════════════════════════════════════${NC}"
        cat "$SUMMARY_FILE"

        if [ "$UPDATE_DOCS" = true ]; then
            update_performance_doc "$SUMMARY_FILE"
        fi
        ;;
esac

echo ""
echo -e "${GREEN}✓ Performance testing complete!${NC}"
echo ""

if [ "$UPDATE_DOCS" = true ]; then
    echo -e "${CYAN}Documentation updated: PERFORMANCE_RESULTS.md${NC}"
fi

echo -e "${BLUE}To view results:${NC}"
echo -e "  ${YELLOW}cat PERFORMANCE_RESULTS.md${NC}"
echo -e "  ${YELLOW}cat $RESULTS_DIR/summary-$TIMESTAMP.txt${NC}"
echo ""
