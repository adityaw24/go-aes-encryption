#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
REQUESTS=10000
CONCURRENCY=100
ENDPOINT="encrypt"
PORT=8080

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
        -p|--port)
            PORT="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -n, --requests      Number of total requests (default: 10000)"
            echo "  -c, --concurrency   Number of concurrent workers (default: 100)"
            echo "  -e, --endpoint      Endpoint to test: health, encrypt, decrypt, generate-key (default: encrypt)"
            echo "  -p, --port          Server port (default: 8080)"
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

echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     AES Encryption Service Stress Test     ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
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

# Check if server is running
echo -e "${GREEN}Checking if server is running on port $PORT...${NC}"
if ! curl -s "http://localhost:$PORT/health" > /dev/null 2>&1; then
    echo -e "${RED}Server is not running on port $PORT${NC}"
    echo -e "${YELLOW}Please start the server first:${NC}"
    echo -e "  ${BLUE}SERVER_TYPE=stdhttp PORT=$PORT go run main.go${NC}"
    exit 1
fi

echo -e "${GREEN}Server is running!${NC}"
echo ""

# Run stress test
./stress-test/stress-test \
    -n $REQUESTS \
    -c $CONCURRENCY \
    -endpoint $ENDPOINT \
    -url "http://localhost:$PORT"

echo ""
echo -e "${GREEN}✓ Stress test completed!${NC}"
