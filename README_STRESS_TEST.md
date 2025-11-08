# Stress Testing - Quick Reference

## 🎯 Available Stress Test Scripts

| Script | Purpose | Use Case |
|--------|---------|----------|
| `stress-test/stress-test` | Single endpoint test | Basic load testing |
| `scripts/run-stress-test.sh` | Single endpoint + auto-server | Quick single framework test |
| `scripts/stress-test-all-frameworks.sh` | Single endpoint, all frameworks | Framework comparison |
| `scripts/stress-test-concurrent-single.sh` | **All endpoints concurrent, single framework** | **Realistic load testing** |
| `scripts/stress-test-concurrent-all.sh` | **All endpoints concurrent, all frameworks** | **Full comparison** |

## 🚀 Quick Commands

### 1. Test Single Endpoint (Simple)

```bash
# Start server
SERVER_TYPE=echo PORT=8080 TLS_ENABLED=false go run main.go &

# Run test
./stress-test/stress-test -n 10000 -c 100 -endpoint encrypt
```

### 2. Test All Endpoints Concurrent (Recommended) ⭐

```bash
# Test Echo framework dengan semua endpoints concurrent
./scripts/stress-test-concurrent-single.sh -n 5000 -c 50 -f echo

# Test Gin framework
./scripts/stress-test-concurrent-single.sh -n 10000 -c 100 -f gin
```

### 3. Compare All Frameworks (Full Comparison) 🏆

```bash
# Test semua frameworks dengan semua endpoints concurrent
./scripts/stress-test-concurrent-all.sh -n 5000 -c 50
```

## 📊 What Gets Tested?

### Single Endpoint Mode:
- **1 endpoint** at a time
- Focused performance testing
- Best for: Endpoint-specific optimization

### Concurrent Multi-Endpoint Mode (Recommended): ⭐
- **4 endpoints** simultaneously:
  - `/health` (Light workload)
  - `/encrypt` (Heavy CPU)
  - `/decrypt` (Heavy CPU)
  - `/generate-key` (Medium CPU)
- Realistic production simulation
- Best for: **Real-world capacity planning**

## 💡 Which One to Use?

### Use Single Endpoint Test When:
- ✅ Testing specific endpoint optimization
- ✅ Finding maximum throughput of one endpoint
- ✅ Debugging single endpoint issues
- ✅ Quick sanity check

### Use Concurrent Multi-Endpoint Test When: ⭐⭐⭐
- ✅ **Simulating real production load**
- ✅ **Finding system bottlenecks**
- ✅ **Capacity planning**
- ✅ **Framework comparison under realistic load**
- ✅ **Testing resource contention**

## 📈 Example Workflows

### Workflow 1: Quick Framework Comparison

```bash
# Test semua frameworks, single endpoint
./scripts/stress-test-all-frameworks.sh -n 10000 -c 100 -e encrypt
```

### Workflow 2: Production Readiness Test (Recommended) ⭐

```bash
# Test dengan realistic concurrent load
./scripts/stress-test-concurrent-single.sh -n 10000 -c 100 -f echo

# Analyze results
cat stress-test-results/concurrent-echo-*.txt
```

### Workflow 3: Full Comparison (Best)  🏆

```bash
# Test semua frameworks dengan concurrent multi-endpoint
./scripts/stress-test-concurrent-all.sh -n 10000 -c 100

# View summary
cat stress-test-results/summary-*.txt
```

### Workflow 4: Progressive Load Test

```bash
FRAMEWORK="echo"

# Light load
./scripts/stress-test-concurrent-single.sh -n 1000 -c 10 -f $FRAMEWORK

# Medium load
./scripts/stress-test-concurrent-single.sh -n 5000 -c 50 -f $FRAMEWORK

# Heavy load
./scripts/stress-test-concurrent-single.sh -n 10000 -c 100 -f $FRAMEWORK

# Extreme load
./scripts/stress-test-concurrent-single.sh -n 20000 -c 200 -f $FRAMEWORK
```

## 🎯 Load Recommendations

### Light Load (Baseline)
```bash
-n 1000 -c 10
# Total: 4,000 requests with 40 workers (concurrent mode)
```

### Medium Load (Production-like)
```bash
-n 5000 -c 50
# Total: 20,000 requests with 200 workers (concurrent mode)
```

### Heavy Load (Stress Test)
```bash
-n 10000 -c 100
# Total: 40,000 requests with 400 workers (concurrent mode)
```

### Extreme Load (Capacity Test)
```bash
-n 20000 -c 200
# Total: 80,000 requests with 800 workers (concurrent mode)
```

## 📁 Documentation

| File | Description |
|------|-------------|
| `STRESS_TEST_GUIDE.md` | Complete guide for single-endpoint testing |
| `CONCURRENT_STRESS_TEST.md` | **Complete guide for concurrent multi-endpoint testing** ⭐ |
| `README_STRESS_TEST.md` | This quick reference |

## ⚡ Quick Reference Table

### Concurrent Multi-Endpoint Testing:

| Command | Requests/Endpoint | Concurrency/Endpoint | Total Requests | Total Workers |
|---------|-------------------|----------------------|----------------|---------------|
| `-n 1000 -c 10` | 1,000 | 10 | 4,000 | 40 |
| `-n 5000 -c 50` | 5,000 | 50 | 20,000 | 200 |
| `-n 10000 -c 100` | 10,000 | 100 | 40,000 | 400 |
| `-n 20000 -c 200` | 20,000 | 200 | 80,000 | 800 |

## 🎓 Tips

### 1. Always Start Small
```bash
# Start with light load first
./scripts/stress-test-concurrent-single.sh -n 1000 -c 10 -f echo

# Then scale up gradually
./scripts/stress-test-concurrent-single.sh -n 5000 -c 50 -f echo
```

### 2. Monitor System Resources

```bash
# Terminal 1: Run stress test
./scripts/stress-test-concurrent-single.sh -n 10000 -c 100 -f echo

# Terminal 2: Monitor
top
# Watch CPU, memory usage
```

### 3. Compare Results

```bash
# Run concurrent test on all frameworks
./scripts/stress-test-concurrent-all.sh -n 5000 -c 50

# Results saved with timestamp
ls -lh stress-test-results/
```

## 🏆 Recommended Testing Strategy

### For Development:
```bash
# Quick sanity check
./stress-test/stress-test -n 1000 -c 10 -endpoint health
```

### For QA/Staging:
```bash
# Realistic load test
./scripts/stress-test-concurrent-single.sh -n 5000 -c 50 -f echo
```

### For Production Readiness:
```bash
# Full comparison dengan realistic concurrent load
./scripts/stress-test-concurrent-all.sh -n 10000 -c 100
```

### For Capacity Planning:
```bash
# Progressive load test to find breaking point
for n in 1000 5000 10000 20000 50000; do
    ./scripts/stress-test-concurrent-single.sh -n $n -c 100 -f echo
    sleep 10
done
```

## 🎯 Summary

**Best Practice**: Use concurrent multi-endpoint testing for realistic results!

```bash
# ONE COMMAND untuk production readiness:
./scripts/stress-test-concurrent-all.sh -n 10000 -c 100
```

This gives you:
- ✅ All 4 frameworks tested
- ✅ All 4 endpoints tested concurrently
- ✅ Realistic production simulation
- ✅ Complete comparison report
- ✅ Ready for capacity planning

🚀 **Total**: 160,000 requests dengan realistic concurrent workload!
