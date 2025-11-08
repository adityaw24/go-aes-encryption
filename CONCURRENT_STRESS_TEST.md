# Concurrent Multi-Endpoint Stress Test Guide

## Overview

Guide lengkap untuk melakukan **concurrent stress testing** pada **multiple endpoints** sekaligus. Ini mensimulasikan kondisi production yang realistis dimana berbagai endpoint di-hit secara bersamaan oleh multiple users.

## 🎯 Use Cases

### Kenapa Concurrent Multi-Endpoint Testing?

1. **Realistic Production Load**: Di production, users hit berbagai endpoints sekaligus
2. **Find Bottlenecks**: Identify resource contention between endpoints
3. **Capacity Planning**: Understand system behavior under mixed workload
4. **Resource Competition**: See how endpoints compete for CPU, memory, I/O
5. **Load Balancing**: Test load distribution across endpoints

## 🚀 Quick Start

### Option 1: Test Single Framework (Semua Endpoints Concurrent)

```bash
# Test Echo framework dengan 4 endpoints concurrent
./scripts/stress-test-concurrent-single.sh -n 5000 -c 50 -f echo

# Test Gin framework
./scripts/stress-test-concurrent-single.sh -n 10000 -c 100 -f gin

# Test dengan custom port
./scripts/stress-test-concurrent-single.sh -n 5000 -c 50 -f stdhttp -p 8080
```

### Option 2: Test Semua Frameworks (Semua Endpoints Concurrent)

```bash
# Test semua frameworks dengan semua endpoints concurrent
./scripts/stress-test-concurrent-all.sh -n 5000 -c 50

# Heavy load test
./scripts/stress-test-concurrent-all.sh -n 20000 -c 200
```

## 📊 What Gets Tested?

### 4 Endpoints Tested Concurrently:

| Endpoint | Method | Description | Workload Type |
|----------|--------|-------------|---------------|
| `/health` | GET | Health check | Light (minimal CPU) |
| `/encrypt` | POST | Encryption | Heavy CPU (crypto) |
| `/decrypt` | POST | Decryption | Heavy CPU (crypto) |
| `/generate-key` | POST | Key generation | Medium CPU (random) |

### Test Configuration:

- **Per Endpoint**: `n` requests dengan `c` concurrent workers
- **Total Requests**: `n × 4` requests (4 endpoints)
- **Total Concurrent Workers**: `c × 4` workers
- **Mixed Workload**: Light + Heavy operations bersamaan

## 🔧 Command Line Options

### stress-test-concurrent-single.sh

Test **satu framework** dengan **semua endpoints concurrent**:

```bash
./scripts/stress-test-concurrent-single.sh [OPTIONS]

Options:
  -n, --requests      Requests per endpoint (default: 5000)
  -c, --concurrency   Workers per endpoint (default: 50)
  -f, --framework     Framework: stdhttp, echo, gin, beego (default: echo)
  -p, --port          Server port (default: 5050)
  -h, --help          Show help
```

### stress-test-concurrent-all.sh

Test **semua frameworks** dengan **semua endpoints concurrent**:

```bash
./scripts/stress-test-concurrent-all.sh [OPTIONS]

Options:
  -n, --requests      Requests per endpoint (default: 5000)
  -c, --concurrency   Workers per endpoint (default: 50)
  -h, --help          Show help
```

## 📈 Example Usage

### Scenario 1: Light Concurrent Load

```bash
# Test dengan load ringan
./scripts/stress-test-concurrent-single.sh \
    -n 1000 \
    -c 10 \
    -f echo

# Output:
# Total Requests: 4,000 (1000 × 4 endpoints)
# Total Workers: 40 (10 × 4 endpoints)
```

### Scenario 2: Medium Concurrent Load

```bash
# Test dengan load sedang (production-like)
./scripts/stress-test-concurrent-single.sh \
    -n 5000 \
    -c 50 \
    -f gin

# Output:
# Total Requests: 20,000 (5000 × 4 endpoints)
# Total Workers: 200 (50 × 4 endpoints)
```

### Scenario 3: Heavy Concurrent Load

```bash
# Test dengan load berat
./scripts/stress-test-concurrent-single.sh \
    -n 10000 \
    -c 100 \
    -f echo

# Output:
# Total Requests: 40,000 (10000 × 4 endpoints)
# Total Workers: 400 (100 × 4 endpoints)
```

### Scenario 4: Compare All Frameworks

```bash
# Compare semua frameworks dengan load concurrent
./scripts/stress-test-concurrent-all.sh \
    -n 10000 \
    -c 100

# Akan test:
# - Standard HTTP
# - Echo Framework
# - Gin Framework
# - Beego Framework
#
# Total: 160,000 requests (40,000 per framework)
```

## 📊 Sample Output

### During Test:

```
╔══════════════════════════════════════════════════════════════════╗
║          Multi-Endpoint Concurrent Stress Test                   ║
╚══════════════════════════════════════════════════════════════════╝

Configuration:
  Framework:              Echo Framework
  Requests per Endpoint:  5000
  Total Requests:         20000 (4 endpoints × 5000)
  Concurrency per Endpoint: 50
  Total Concurrent Workers: 200
  Port:                   5050

Endpoints being tested simultaneously:
  1. /health       - Health check endpoint
  2. /encrypt      - Encryption endpoint
  3. /decrypt      - Decryption endpoint
  4. /generate-key - Key generation endpoint

⏳ Launching tests...
  • /health started (PID: 12345)
  • /encrypt started (PID: 12346)
  • /decrypt started (PID: 12347)
  • /generate-key started (PID: 12348)

Running all tests concurrently...

  ✓ Health endpoint completed
  ✓ Encrypt endpoint completed
  ✓ Decrypt endpoint completed
  ✓ Generate-key endpoint completed

╔══════════════════════════════════════════════════════════════════╗
║  All endpoints completed in 25s                                  ║
╚══════════════════════════════════════════════════════════════════╝
```

### Results Summary:

```
═══════════════════════════════════════════════════════════════════
                    RESULTS - Echo Framework
═══════════════════════════════════════════════════════════════════

Endpoint: /health
  Throughput:    3500.50 req/s
  Success Rate:  5000 / 5000
  Average:       12.5ms
  p50:           10.2ms
  p95:           28.4ms
  p99:           45.7ms

Endpoint: /encrypt
  Throughput:    1200.30 req/s
  Success Rate:  5000 / 5000
  Average:       35.8ms
  p50:           32.1ms
  p95:           68.5ms
  p99:           95.3ms

Endpoint: /decrypt
  Throughput:    1150.75 req/s
  Success Rate:  5000 / 5000
  Average:       38.2ms
  p50:           34.5ms
  p95:           72.1ms
  p99:           98.7ms

Endpoint: /generate-key
  Throughput:    2200.40 req/s
  Success Rate:  5000 / 5000
  Average:       18.3ms
  p50:           15.7ms
  p95:           42.3ms
  p99:           58.9ms

═══════════════════════════════════════════════════════════════════
```

## 🔍 Analyzing Results

### Key Metrics to Watch:

#### 1. Throughput Distribution
```
/health:       3500 req/s  (Light workload - baseline)
/generate-key: 2200 req/s  (Medium workload)
/encrypt:      1200 req/s  (Heavy workload)
/decrypt:      1150 req/s  (Heavy workload)
```

**Analysis**: Heavy crypto operations (encrypt/decrypt) have lower throughput than simple operations (health). This is expected.

#### 2. Latency Impact

| Endpoint | Solo p95 | Concurrent p95 | Impact |
|----------|----------|----------------|--------|
| /health | 15ms | 28ms | +86% |
| /encrypt | 55ms | 68ms | +24% |
| /decrypt | 58ms | 72ms | +24% |
| /generate-key | 35ms | 42ms | +20% |

**Analysis**: Lighter endpoints (health) see bigger latency impact under concurrent load due to resource competition.

#### 3. Resource Contention

Watch for:
- ✅ **Good**: All endpoints maintain > 95% success rate
- ⚠️ **Warning**: Any endpoint < 95% success rate
- ❌ **Bad**: Any endpoint with high error rates

### Success Rate Interpretation:

```
100%     - Excellent ✅
95-99%   - Good ✅
90-95%   - Warning ⚠️
< 90%    - Problem ❌
```

## 💡 Best Practices

### 1. Start Small, Scale Up

```bash
# Step 1: Light load
./scripts/stress-test-concurrent-single.sh -n 1000 -c 10 -f echo

# Step 2: Medium load
./scripts/stress-test-concurrent-single.sh -n 5000 -c 50 -f echo

# Step 3: Heavy load
./scripts/stress-test-concurrent-single.sh -n 10000 -c 100 -f echo
```

### 2. Monitor System Resources

```bash
# In separate terminal, monitor:

# CPU usage
top

# Memory usage
free -h

# Network connections
netstat -an | grep 5050 | wc -l

# Open files
lsof -p <server_pid> | wc -l
```

### 3. Compare Frameworks

```bash
# Run comparison untuk find best framework
./scripts/stress-test-concurrent-all.sh -n 5000 -c 50

# Check results directory
ls -lh stress-test-results/

# View summary
cat stress-test-results/summary-*.txt
```

## 🎯 Real-World Scenarios

### Scenario 1: E-commerce Application

Simulate shopping behavior:
- 50% health checks (monitoring)
- 30% encrypt (checkout, payment)
- 15% decrypt (viewing encrypted data)
- 5% generate-key (new user registration)

```bash
# Adjust requests per endpoint to match ratio
# Run separate tests with different -n values
```

### Scenario 2: API Gateway

Equal distribution:
- 25% per endpoint

```bash
./scripts/stress-test-concurrent-single.sh -n 10000 -c 100 -f echo
```

### Scenario 3: Spike Test

Gradually increase load:

```bash
# Phase 1: Warmup
./scripts/stress-test-concurrent-single.sh -n 1000 -c 10 -f echo

# Phase 2: Normal load
./scripts/stress-test-concurrent-single.sh -n 5000 -c 50 -f echo

# Phase 3: Peak load
./scripts/stress-test-concurrent-single.sh -n 10000 -c 100 -f echo

# Phase 4: Extreme load
./scripts/stress-test-concurrent-single.sh -n 20000 -c 200 -f echo
```

## 📁 Output Files

Results saved to `stress-test-results/` directory:

```
stress-test-results/
├── concurrent-echo-20251108-123456.txt     # Single framework detailed results
├── concurrent-all-20251108-123456.txt      # All frameworks detailed results
├── summary-20251108-123456.txt             # Summary of all tests
└── temp_*/                                 # Temporary per-endpoint results
```

### View Results:

```bash
# View summary
cat stress-test-results/summary-*.txt

# View detailed results
less stress-test-results/concurrent-*.txt

# Compare frameworks
grep "Requests/sec" stress-test-results/concurrent-all-*.txt
```

## 🐛 Troubleshooting

### Issue 1: Server Becomes Unresponsive

**Symptoms**: Tests hang, no responses
**Cause**: Too many concurrent workers
**Solution**:
```bash
# Reduce concurrency
./scripts/stress-test-concurrent-single.sh -n 5000 -c 25 -f echo

# Or reduce requests per endpoint
./scripts/stress-test-concurrent-single.sh -n 2500 -c 50 -f echo
```

### Issue 2: High Error Rate

**Symptoms**: Many 500 errors
**Cause**: Server overload
**Solution**:
```bash
# Increase timeouts in stress-test/main.go
# Or reduce load
./scripts/stress-test-concurrent-single.sh -n 3000 -c 30 -f echo
```

### Issue 3: Inconsistent Results

**Symptoms**: Results vary widely between runs
**Cause**: System resource competition
**Solution**:
```bash
# Close other applications
# Run multiple times and average
for i in {1..5}; do
    ./scripts/stress-test-concurrent-single.sh -n 5000 -c 50 -f echo
    sleep 10
done
```

## 🏆 Framework Comparison Tips

### Expected Concurrent Performance:

| Framework | Best At | Worst At |
|-----------|---------|----------|
| **Echo** | Balanced concurrent load | Memory efficiency |
| **Gin** | High concurrency | Complex operations |
| **StdHTTP** | Memory efficiency | Raw speed |
| **Beego** | Features | Raw performance |

### Decision Matrix:

```
High Concurrent Load + Speed Required  → Echo
High Concurrent Load + Low Memory     → Gin
Mixed Workload + Stability            → StdHTTP
Full Features + Moderate Load         → Beego
```

## 📚 Additional Resources

- [Go Concurrency Patterns](https://go.dev/blog/pipelines)
- [Load Testing Best Practices](https://k6.io/docs/testing-guides/running-distributed-tests/)
- [Performance Tuning Guide](https://go.dev/doc/diagnostics)

## 🎓 Summary

**Concurrent multi-endpoint stress testing** memberikan insight yang jauh lebih realistis dibanding single-endpoint testing karena:

1. ✅ Mensimulasikan real production load
2. ✅ Mengidentifikasi resource contention
3. ✅ Mengungkap bottlenecks tersembunyi
4. ✅ Memvalidasi capacity planning
5. ✅ Membandingkan frameworks secara fair

Gunakan scripts ini untuk mendapatkan **data yang akurat** sebelum deploy ke production! 🚀
