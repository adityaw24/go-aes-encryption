# Stress Test / Load Test Guide

## Overview

Tool untuk melakukan stress testing dan load testing pada AES Encryption Service. Tool ini mirip dengan Apache Bench (ab) atau wrk, dengan kemampuan mengukur performa dengan total request dan concurrency yang bisa dikonfigurasi.

## Features

✅ **Configurable Requests**: Set total number of requests
✅ **Concurrent Workers**: Configure concurrency level
✅ **Latency Statistics**: Min, Max, Average, p50, p95, p99
✅ **Throughput Measurement**: Requests per second
✅ **Error Tracking**: Status code distribution
✅ **Multiple Endpoints**: Health, encrypt, decrypt, generate-key
✅ **Framework Comparison**: Test semua frameworks sekaligus

## Quick Start

### 1. Build Stress Test Tool

```bash
cd stress-test
go build -o stress-test main.go
```

### 2. Start Server

```bash
# Standard HTTP
SERVER_TYPE=stdhttp PORT=8080 TLS_ENABLED=false go run main.go

# Echo
SERVER_TYPE=echo PORT=8080 TLS_ENABLED=false go run main.go

# Gin
SERVER_TYPE=gin PORT=8080 TLS_ENABLED=false go run main.go

# Beego
SERVER_TYPE=beego PORT=8080 TLS_ENABLED=false go run main.go
```

### 3. Run Stress Test

```bash
# Basic test - 1000 requests, 10 concurrent workers
./stress-test/stress-test -n 1000 -c 10 -endpoint health

# High load test - 50000 requests, 200 concurrent workers
./stress-test/stress-test -n 50000 -c 200 -endpoint encrypt

# Decrypt test
./stress-test/stress-test -n 10000 -c 100 -endpoint decrypt
```

## Usage

### Command Line Options

```
-n int
    Total number of requests (default: 1000)

-c int
    Number of concurrent workers (default: 10)

-endpoint string
    Endpoint to test: health, encrypt, decrypt, generate-key (default: "health")

-url string
    Target URL (default: "http://localhost:8080/health")
    Note: When using -endpoint, the URL is auto-constructed

-method string
    HTTP method: GET, POST (default: "GET")

-data string
    Custom request body (JSON format)
```

### Examples

#### 1. Test Health Endpoint

```bash
./stress-test/stress-test \
    -n 10000 \
    -c 50 \
    -endpoint health
```

#### 2. Test Encrypt Endpoint (High Load)

```bash
./stress-test/stress-test \
    -n 100000 \
    -c 500 \
    -endpoint encrypt
```

#### 3. Test Decrypt Endpoint

```bash
./stress-test/stress-test \
    -n 20000 \
    -c 100 \
    -endpoint decrypt
```

#### 4. Test Generate Key Endpoint

```bash
./stress-test/stress-test \
    -n 5000 \
    -c 50 \
    -endpoint generate-key
```

#### 5. Custom Request Body

```bash
./stress-test/stress-test \
    -n 1000 \
    -c 10 \
    -url http://localhost:8080/encrypt \
    -method POST \
    -data '{"plaintext":"Custom message","key":"yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}'
```

## Using Scripts

### Test Single Framework

```bash
# Using run-stress-test.sh
./scripts/run-stress-test.sh -n 10000 -c 100 -e encrypt -p 8080

# Options:
#   -n, --requests      Number of total requests (default: 10000)
#   -c, --concurrency   Number of concurrent workers (default: 100)
#   -e, --endpoint      Endpoint: health, encrypt, decrypt, generate-key (default: encrypt)
#   -p, --port          Server port (default: 8080)
```

### Test All Frameworks

```bash
# Compare all frameworks
./scripts/stress-test-all-frameworks.sh -n 10000 -c 100 -e encrypt

# This will:
# 1. Test Standard HTTP
# 2. Test Echo Framework
# 3. Test Gin Framework
# 4. Test Beego Framework
# 5. Save results to stress-test-results-YYYYMMDD-HHMMSS.txt
```

## Output Interpretation

### Example Output

```
───── Stress Test Results ─────

Total Requests:    10000
Successful:        10000 (100.00%)
Failed:            0 (0.00%)
Total Duration:    2.5s
Requests/sec:      4000.00

Latency Statistics:
  Min:             1.2ms
  Max:             85.3ms
  Average:         12.5ms
  Median (p50):    10.2ms
  p95:             28.4ms
  p99:             45.7ms

──────────────────────────────────────────
```

### Metrics Explanation

| Metric | Description |
|--------|-------------|
| **Total Requests** | Jumlah total request yang dikirim |
| **Successful** | Request yang mendapat HTTP 2xx response |
| **Failed** | Request yang error atau mendapat HTTP 4xx/5xx |
| **Total Duration** | Waktu total untuk menyelesaikan semua request |
| **Requests/sec** | Throughput (requests per second) |
| **Min** | Latency terendah |
| **Max** | Latency tertinggi |
| **Average** | Rata-rata latency |
| **Median (p50)** | 50% request di bawah nilai ini |
| **p95** | 95% request di bawah nilai ini |
| **p99** | 99% request di bawah nilai ini |

## Recommended Test Scenarios

### Scenario 1: Light Load Test
```bash
# Test basic functionality with low load
./stress-test/stress-test -n 1000 -c 10 -endpoint health
```

### Scenario 2: Medium Load Test
```bash
# Test typical production load
./stress-test/stress-test -n 10000 -c 50 -endpoint encrypt
```

### Scenario 3: Heavy Load Test
```bash
# Test high load capacity
./stress-test/stress-test -n 50000 -c 200 -endpoint encrypt
```

### Scenario 4: Extreme Load Test
```bash
# Test maximum capacity
./stress-test/stress-test -n 100000 -c 500 -endpoint encrypt
```

### Scenario 5: Sustained Load Test
```bash
# Test long-running stability (adjust -n based on desired duration)
./stress-test/stress-test -n 1000000 -c 100 -endpoint health
```

## Performance Tuning Tips

### 1. Increase System Limits (macOS/Linux)

```bash
# Increase file descriptor limit
ulimit -n 10000

# Check current limit
ulimit -n
```

### 2. Optimize Go Server

```bash
# Build with optimizations
go build -ldflags="-s -w" -o server main.go

# Set GOMAXPROCS
GOMAXPROCS=8 ./server
```

### 3. Network Optimization

```bash
# Disable TLS for maximum throughput (testing only!)
TLS_ENABLED=false go run main.go

# Use localhost (faster than 127.0.0.1)
-url http://localhost:8080
```

## Benchmark Comparison

### Expected Results (Example)

| Framework | Req/sec (Health) | Req/sec (Encrypt) | p99 Latency |
|-----------|------------------|-------------------|-------------|
| Echo      | 15,000 - 20,000  | 8,000 - 10,000    | 15-25ms     |
| Gin       | 14,000 - 19,000  | 7,500 - 9,500     | 16-26ms     |
| Std HTTP  | 13,000 - 18,000  | 7,000 - 9,000     | 17-27ms     |
| Beego     | 10,000 - 15,000  | 5,000 - 7,000     | 25-35ms     |

*Note: Actual results vary based on hardware, OS, and configuration*

## Troubleshooting

### Issue: Too many open files

```bash
# Solution: Increase file descriptor limit
ulimit -n 10000
```

### Issue: Address already in use

```bash
# Solution: Kill existing server
pkill -f "go run main.go"

# Or use different port
PORT=8081 go run main.go
```

### Issue: Connection refused

```bash
# Solution: Check if server is running
curl http://localhost:8080/health

# Start server if not running
go run main.go
```

### Issue: High error rate

```bash
# Possible causes:
# 1. Server overloaded - reduce concurrency (-c)
# 2. Invalid request body - check endpoint configuration
# 3. Server timeout - increase timeout in stress test code
```

## Advanced Usage

### Custom Endpoint Testing

```bash
# Create custom JSON payload
cat > payload.json << EOF
{
  "plaintext": "Secret message",
  "key": "your-base64-encoded-key"
}
EOF

# Run with custom payload
./stress-test/stress-test \
    -n 5000 \
    -c 50 \
    -url http://localhost:8080/encrypt \
    -method POST \
    -data @payload.json
```

### Multiple Concurrent Tests

```bash
# Terminal 1
./stress-test/stress-test -n 50000 -c 100 -endpoint encrypt &

# Terminal 2
./stress-test/stress-test -n 50000 -c 100 -endpoint decrypt &

# Terminal 3
./stress-test/stress-test -n 50000 -c 100 -endpoint health &

# Wait for all to finish
wait
```

## CI/CD Integration

### Example GitHub Actions

```yaml
name: Stress Test
on: [push]

jobs:
  stress-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: actions/setup-go@v2
        with:
          go-version: '1.23'

      - name: Build stress test tool
        run: |
          cd stress-test
          go build -o stress-test main.go

      - name: Start server
        run: |
          SERVER_TYPE=echo PORT=8080 TLS_ENABLED=false go run main.go &
          sleep 5

      - name: Run stress test
        run: |
          ./stress-test/stress-test -n 10000 -c 100 -endpoint encrypt

      - name: Check performance threshold
        run: |
          # Add logic to check if RPS > threshold
          # Fail build if performance degrades
```

## Best Practices

1. **Start Small**: Begin with low request numbers to validate configuration
2. **Gradual Increase**: Slowly increase load to find breaking point
3. **Monitor Resources**: Watch CPU, memory, and network usage
4. **Test Realistic Scenarios**: Use production-like payload sizes
5. **Warm-up Period**: Run short test before main test to warm up server
6. **Cool-down Period**: Wait between tests to avoid interference
7. **Document Results**: Save and compare results over time
8. **Test Different Endpoints**: Not all endpoints have same performance
9. **Consider Network**: Local testing may not reflect real-world latency
10. **Use Consistent Hardware**: Compare apples to apples

## Additional Resources

- [Go Performance Tips](https://go.dev/doc/effective_go#concurrency)
- [HTTP Load Testing Tools Comparison](https://k6.io/blog/comparing-best-open-source-load-testing-tools/)
- [System Performance Tuning](https://www.kernel.org/doc/Documentation/sysctl/net.txt)
