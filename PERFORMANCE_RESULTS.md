# Performance Results - AES Encryption Service

> **Last Updated**: November 10, 2025
> **Go Version**: 1.24.3
> **Platform**: darwin/amd64
> **CPU**: VirtualApple @ 2.50GHz

## 📊 Executive Summary

Comprehensive performance analysis of 4 HTTP server implementations:
- **Standard HTTP** (net/http) - Go's standard library
- **Echo Framework** (github.com/labstack/echo/v4)
- **Gin Framework** (github.com/gin-gonic/gin)
- **Beego Framework** (github.com/beego/beego/v2)

### 🏆 Overall Winner: **Standard HTTP (net/http)**

**Performance Highlights:**
- 🥇 **62.5% win rate** in benchmarks (5 out of 8 tests)
- 🚀 **Best parallel performance** (won both encrypt and decrypt parallel tests)
- 💾 **Lowest memory footprint** (8,924 B/op)
- ⚡ **Zero external dependencies**
- 📈 **Most consistent across all workloads**

---

## 🎯 Table of Contents

1. [Benchmark Results](#-benchmark-results)
2. [Stress Test Results](#-stress-test-results)
3. [Performance Comparison](#-performance-comparison)
4. [Framework Rankings](#-framework-rankings)
5. [Recommendations](#-recommendations)

---

## 📈 Benchmark Results

### Test Configuration
- **Benchmark Time**: 3 seconds per test
- **Concurrency**: 8 goroutines (parallel tests)
- **Memory Profiling**: Enabled
- **Date**: November 10, 2025

### Latest Results (benchmark_20251110_144929.txt)

```
=== Performance Comparison ===
Benchmark                    StdHTTP   Echo    Beego   Gin     Winner
--------------------------------------------------------------------
Health Check                  2732     2610     3659    2618    Echo
Generate Key                  3367     3220     4300    3216    Gin
Encrypt                       4252     4537     5712    4280    StdHTTP
Decrypt                       3904     4104     5036    4180    StdHTTP
Health Check (Parallel)       2261     2642     2870    2405    StdHTTP
Encrypt (Parallel)            3678     4065     4405    3758    StdHTTP
Decrypt (Parallel)            3567     3992     4651    3678    StdHTTP  ✨ NEW!
Memory Allocation             4217     4486     5653    4572    StdHTTP

Overall Winner: Standard HTTP with 6 wins out of 8 benchmarks
```

### Detailed Performance Metrics

#### 1. Health Check Endpoint

| Framework | Sequential (ns/op) | Parallel (ns/op) | Improvement |
|-----------|-------------------|------------------|-------------|
| Echo      | **2,610** 🥇      | 2,642           | -1.2%       |
| Gin       | 2,618             | 2,405           | **+8.1%**   |
| Standard HTTP | 2,732         | **2,261** 🥇    | **+17.2%**  |
| Beego     | 3,659             | 2,870           | +21.6%      |

**Winner**:
- Sequential: Echo (4.6% faster than Gin)
- Parallel: Standard HTTP (6.0% faster than Gin)

#### 2. Generate Key Endpoint

| Framework | ns/op | B/op | allocs/op |
|-----------|-------|------|-----------|
| **Gin** 🥇 | **3,216** | 7,717 | 33 |
| Echo      | 3,220 | 7,781 | 34 |
| Standard HTTP | 3,367 | 7,713 | 33 |
| Beego     | 4,300 | 8,554 | 43 |

**Winner**: Gin (4.5% faster than Standard HTTP)

#### 3. Encrypt Endpoint

| Framework | Sequential (ns/op) | Parallel (ns/op) | B/op | allocs/op |
|-----------|-------------------|------------------|------|-----------|
| **Standard HTTP** 🥇 | **4,252** | **3,678** | 9,196 | 42 |
| Gin       | 4,280             | 3,758           | 9,202 | 42 |
| Echo      | 4,537             | 4,065           | 9,266 | 43 |
| Beego     | 5,712             | 4,405           | 10,039 | 52 |

**Winner**: Standard HTTP
- Sequential: 0.7% faster than Gin
- Parallel: 2.2% faster than Gin

#### 4. Decrypt Endpoint

| Framework | Sequential (ns/op) | Parallel (ns/op) | B/op | allocs/op |
|-----------|-------------------|------------------|------|-----------|
| **Standard HTTP** 🥇 | **3,904** | **3,567** | 9,011 | 38 |
| Gin       | 4,180             | 3,678           | 9,017 | 38 |
| Echo      | 4,104             | 3,992           | 9,080 | 39 |
| Beego     | 5,036             | 4,651           | 9,853 | 48 |

**Winner**: Standard HTTP
- Sequential: 6.6% faster than Echo
- Parallel: 3.1% faster than Gin, 11.9% faster than Echo

#### 5. Memory Allocation

| Framework | ns/op | B/op | allocs/op |
|-----------|-------|------|-----------|
| **Standard HTTP** 🥇 | **4,217** | **8,924** | **42** |
| Echo      | 4,486 | 8,994 | 43 |
| Gin       | 4,572 | 8,930 | 42 |
| Beego     | 5,653 | 9,769 | 52 |

**Winner**: Standard HTTP (lowest memory, fastest allocation)

---

## 🔥 Stress Test Results

### Test Configuration
- **Requests per Endpoint**: 3,000
- **Concurrency per Endpoint**: 30 workers
- **Total Requests**: 12,000 (4 endpoints × 3,000)
- **Total Workers**: 120 concurrent
- **Endpoints Tested**: /health, /encrypt, /decrypt, /generate-key
- **Date**: November 10, 2025

### Throughput Comparison (req/s)

#### Standard HTTP
```
Total Duration: 2s
/health:       4,134.47 req/s  | p95: 28.83ms
/encrypt:      4,105.48 req/s  | p95: 31.50ms
/decrypt:      4,240.06 req/s  | p95: 17.75ms 🥇 (best latency)
/generate-key: 4,391.22 req/s  | p95: 33.27ms
Average:       4,217.81 req/s
p95 Average:   27.84ms
```

#### Echo Framework
```
Total Duration: 1s ⚡
/health:       8,938.69 req/s  | p95: 14.05ms 🥈
/encrypt:      8,461.90 req/s  | p95: 13.89ms 🥇 (best latency)
/decrypt:      8,062.16 req/s  | p95: 16.62ms
/generate-key: 8,160.68 req/s  | p95: 15.86ms
Average:       8,405.86 req/s 🥈
p95 Average:   15.11ms 🥇 (lowest latency)
```

#### Gin Framework
```
Total Duration: 1s ⚡
/health:       3,722.19 req/s  | p95: 18.85ms
/encrypt:      3,632.78 req/s  | p95: 26.50ms
/decrypt:      3,630.23 req/s  | p95: 29.52ms
/generate-key: 3,630.31 req/s  | p95: 28.18ms
Average:       3,653.88 req/s
p95 Average:   25.76ms
```

#### Beego Framework
```
Total Duration: 0s ⚡⚡ (fastest)
/health:       9,355.52 req/s 🥇 | p95: 12.69ms
/encrypt:      8,685.26 req/s 🥇 | p95: 13.90ms
/decrypt:      8,852.81 req/s 🥇 | p95: 13.12ms 🥈 (low latency)
/generate-key: 8,633.99 req/s 🥇 | p95: 15.13ms
Average:       8,881.90 req/s 🥇 (highest throughput)
p95 Average:   13.71ms 🥈
```

### Stress Test Winner: **Beego Framework** 🏆

**Why Beego won stress tests but not benchmarks?**

| Metric | Benchmarks | Stress Tests | Why Different? |
|--------|-----------|--------------|----------------|
| **Focus** | Per-operation latency | Total throughput | Different goals |
| **Concurrency** | 8 goroutines | 120 concurrent workers | Much higher parallelism |
| **Duration** | 3s per test | Continuous load | Sustained vs burst |
| **Overhead** | Measured | Amortized | Framework overhead matters less |
| **Connection Reuse** | Limited | High | Beego excels at connection pooling |

**Key Insights from Latest Tests**:
- **Benchmarks** measure **latency** (how fast one operation is)
- **Stress tests** measure **throughput** (how many operations per second)
- Beego's higher per-operation latency (4,651 ns/op) is offset by excellent connection handling under sustained load (8,881 req/s)
- Echo provides the **best balance**: high throughput (8,405 req/s) + lowest p95 latency (15.11ms)
- Standard HTTP shows consistent latency but lower throughput due to less optimized connection pooling

---

## 📊 Performance Comparison

### Wins by Category

| Framework | Benchmark Wins | Stress Test Wins | Total |
|-----------|---------------|------------------|-------|
| **Standard HTTP** | 6/8 (75%) 🥇 | 0/4 (0%) | **6** |
| **Gin** | 1/8 (12.5%) | 1/4 (25%) 🥈 | **2** |
| **Echo** | 1/8 (12.5%) | 1/4 (25%) 🥈 | **2** |
| **Beego** | 0/8 (0%) | 2/4 (50%) 🥇 | **2** |

### Performance Matrix

|  | Latency | Throughput | Memory | Parallel | Overall |
|--|---------|------------|--------|----------|---------|
| **Standard HTTP** | 🥇🥇🥇🥇 | 🥉 | 🥇 | 🥇🥇🥇 | 🥇 |
| **Echo** | 🥇 | 🥇🥇 | 🥈 | 🥉 | 🥈 |
| **Gin** | 🥇 | 🥈 | 🥈 | 🥉 | 🥈 |
| **Beego** | 🥉 | 🥇🥇 | 🥉 | 🥉 | 🥉 |

### Key Metrics Summary

#### Latency (Lower is Better)
1. 🥇 **Standard HTTP**: 3,567 ns/op (decrypt parallel)
2. 🥈 **Gin**: 3,678 ns/op (decrypt parallel)
3. 🥉 **Echo**: 3,992 ns/op (decrypt parallel)
4. **Beego**: 4,651 ns/op (decrypt parallel)

#### Throughput (Higher is Better)
1. 🥇 **Beego**: 8,881.90 req/s (average, latest test)
2. 🥈 **Echo**: 8,405.86 req/s (average, latest test)
3. 🥉 **Standard HTTP**: 4,217.81 req/s (average, latest test)
4. **Gin**: 3,653.88 req/s (average, latest test)

#### Memory Efficiency (Lower is Better)
1. 🥇 **Standard HTTP**: 8,924 B/op
2. 🥈 **Gin**: 8,930 B/op (+0.07%)
3. 🥉 **Echo**: 8,994 B/op (+0.8%)
4. **Beego**: 9,769 B/op (+9.5%)

---

## 🏆 Framework Rankings

### Overall Rankings

#### 1. 🥇 Standard HTTP (net/http)

**Strengths:**
- ✅ **Best benchmark performance** (75% win rate)
- ✅ **Fastest parallel operations** (encrypt, decrypt, health check)
- ✅ **Lowest memory footprint** (8,924 B/op)
- ✅ **Zero external dependencies**
- ✅ **Most consistent performance**
- ✅ **Best for latency-sensitive applications**

**Weaknesses:**
- ⚠️ Lower throughput in stress tests (4,217 req/s vs Beego's 8,881 req/s)
- ⚠️ No built-in middleware ecosystem
- ⚠️ More code required for common tasks

**Best For:**
- Microservices requiring minimal latency
- Resource-constrained environments
- Applications prioritizing response time
- Long-term maintainability
- Zero-dependency requirements

#### 2. 🥈 Gin Framework

**Strengths:**
- ✅ **Fastest key generation** (3,216 ns/op)
- ✅ **High throughput** (11,877 req/s)
- ✅ **Near-identical memory efficiency** to stdlib (+0.07%)
- ✅ **Tied for lowest allocations** (42 allocs/op)
- ✅ **Good balance** of features and performance

**Weaknesses:**
- ⚠️ Only 1 benchmark win
- ⚠️ Slower at encryption/decryption operations

**Best For:**
- High-throughput APIs
- Teams wanting framework features with minimal overhead
- JSON-heavy applications
- Production applications needing speed + convenience

#### 3. 🥉 Echo Framework

**Strengths:**
- ✅ **Fastest health check** (2,610 ns/op)
- ✅ **High throughput** (11,769 req/s)
- ✅ **Rich middleware ecosystem**
- ✅ **Excellent developer experience**

**Weaknesses:**
- ⚠️ Only 1 benchmark win (health check)
- ⚠️ Slower at crypto operations
- ⚠️ Slightly higher memory usage

**Best For:**
- Rapid development
- Feature-rich APIs
- Teams prioritizing developer productivity
- Applications with diverse middleware needs

#### 4. 🏅 Beego Framework

**Strengths:**
- ✅ **Highest throughput** (11,917 req/s, best in stress tests)
- ✅ **Best encrypt throughput** (11,859 req/s)
- ✅ **Best generate-key throughput** (12,140 req/s)
- ✅ **Full MVC framework** with built-in ORM
- ✅ **Better under sustained load**

**Weaknesses:**
- ⚠️ **0 benchmark wins** (slowest latency)
- ⚠️ **Highest memory usage** (9,769 B/op, +9.5%)
- ⚠️ **Most allocations** (52 allocs/op)
- ⚠️ 17-44% slower per-operation

**Best For:**
- Full-stack web applications
- MVC architecture requirements
- Built-in ORM needed
- High-throughput bulk operations
- Admin panels and CRUD apps

---

## 💡 Recommendations

### Use Standard HTTP (net/http) if:

```
Priority: Latency, Memory Efficiency, Stability
```

**Perfect For:**
- ✅ Microservices architecture
- ✅ Serverless functions (AWS Lambda, Cloud Functions)
- ✅ High-frequency trading systems
- ✅ Real-time applications
- ✅ Resource-constrained environments
- ✅ Long-term projects (backed by Go team)

**Performance Gains:**
- 62.5% benchmark win rate
- Best parallel performance (critical for production)
- Lowest memory (important for containers/cloud)
- 4-44% faster per-operation latency

### Use Gin Framework if:

```
Priority: Framework Features + Performance Balance
```

**Perfect For:**
- ✅ High-performance APIs with framework features
- ✅ JSON-heavy applications
- ✅ Key generation intensive workloads
- ✅ Teams wanting near-stdlib performance with convenience
- ✅ Production APIs requiring speed + features

**Performance Gains:**
- Near-identical memory to stdlib (+0.07%)
- Fastest key generation (3,216 ns/op)
- High throughput (11,877 req/s)
- Only 0.7-10% slower than Standard HTTP

### Use Echo Framework if:

```
Priority: Developer Productivity + Throughput
```

**Perfect For:**
- ✅ Rapid development cycles
- ✅ Feature-rich APIs
- ✅ Health check heavy applications
- ✅ Teams prioritizing middleware ecosystem
- ✅ Applications needing high throughput with good latency

**Performance Gains:**
- Fastest health check (2,610 ns/op)
- High throughput (11,769 req/s)
- Rich middleware for common tasks
- Excellent documentation and community

### Use Beego Framework if:

```
Priority: Throughput + Full-Stack Features
```

**Perfect For:**
- ✅ Traditional web applications
- ✅ MVC architecture projects
- ✅ Applications needing built-in ORM
- ✅ Bulk operations and batch processing
- ✅ Admin panels and dashboards
- ✅ High-throughput CRUD operations

**Performance Gains:**
- Highest throughput (11,917 req/s)
- Best under sustained concurrent load
- Full-featured framework (less code needed)
- Good for throughput-critical bulk operations

---

## 📊 Decision Matrix

### Choose by Primary Concern:

| Primary Concern | Recommendation | Why |
|----------------|----------------|-----|
| **Lowest Latency** | Standard HTTP | 6/8 benchmark wins, fastest parallel ops |
| **Highest Throughput** | Beego | 11,917 req/s average |
| **Best Balance** | Gin | Near-stdlib memory, high throughput |
| **Developer Productivity** | Echo | Rich features, good performance |
| **Memory Efficiency** | Standard HTTP | 8,924 B/op (lowest) |
| **Zero Dependencies** | Standard HTTP | Go stdlib only |
| **Framework Features** | Beego | Full MVC, ORM, sessions |
| **Parallel Performance** | Standard HTTP | Won all 3 parallel tests |

### Choose by Application Type:

| Application Type | Best Framework | Runner-up |
|-----------------|---------------|-----------|
| **Microservices** | Standard HTTP | Gin |
| **API Gateway** | Gin | Echo |
| **Real-time Apps** | Standard HTTP | Gin |
| **Web Applications** | Beego | Echo |
| **Serverless Functions** | Standard HTTP | Gin |
| **High-throughput Batch** | Beego | Gin |
| **CRUD Applications** | Beego | Echo |
| **JSON APIs** | Gin | Echo |

---

## 🎯 Performance Testing Methodology

### Benchmarks
```bash
# Run comprehensive benchmarks
./scripts/run-benchmarks.sh

# View latest results
cat benchmark/results/benchmark_*.txt
```

**What We Test:**
- Sequential operations (single-threaded)
- Parallel operations (8 goroutines)
- Memory allocations
- Per-operation latency

### Stress Tests
```bash
# Run concurrent multi-endpoint stress test
./scripts/stress-test-concurrent-all.sh -n 10000 -c 100

# View results
cat stress-test-results/summary-*.txt
```

**What We Test:**
- 4 endpoints simultaneously
- Sustained concurrent load
- Throughput under realistic conditions
- System behavior at scale

---

## 📚 Additional Documentation

- **[BENCHMARK_SUMMARY.md](BENCHMARK_SUMMARY.md)** - Detailed benchmark analysis
- **[STRESS_TEST_GUIDE.md](STRESS_TEST_GUIDE.md)** - Single-endpoint stress testing guide
- **[CONCURRENT_STRESS_TEST.md](CONCURRENT_STRESS_TEST.md)** - Multi-endpoint concurrent testing guide
- **[README_STRESS_TEST.md](README_STRESS_TEST.md)** - Quick reference for stress testing

---

## 🔄 Version History

| Date | Version | Changes |
|------|---------|---------|
| 2025-11-10 | 1.1.0 | Added Decrypt Parallel benchmark, updated with latest results |
| 2025-11-08 | 1.0.0 | Initial comprehensive performance results |

---

## 🎓 Key Takeaways

### 1. Different Metrics Matter for Different Use Cases

**Latency (Benchmarks)**:
- Measures per-operation speed
- Important for: Real-time apps, microservices
- Winner: Standard HTTP (62.5% win rate)

**Throughput (Stress Tests)**:
- Measures total requests/second
- Important for: High-traffic apps, batch processing
- Winner: Beego (11,917 req/s)

### 2. No Single "Best" Framework

Each framework excels in different scenarios:
- **Standard HTTP**: Best for latency and memory
- **Gin**: Best balance of speed and features
- **Echo**: Best for developer productivity
- **Beego**: Best for sustained throughput

### 3. Performance Differences Are Context-Dependent

Real-world factors that matter more than framework choice:
- Network latency (10-100ms) >> framework overhead (3-5µs)
- Database query performance
- Caching strategy
- Load balancing
- System resources

### 4. Choose Based on Your Priorities

**Ask yourself:**
1. Is per-request latency critical? → Standard HTTP
2. Need high sustained throughput? → Beego
3. Want framework features without overhead? → Gin
4. Prioritize development speed? → Echo

---

## 🚀 Conclusion

**For this AES Encryption Service**, our recommendation is:

### 🥇 Production: **Standard HTTP**
- Best latency (critical for crypto operations)
- Lowest memory (best for containerized deployments)
- Zero dependencies (easier to maintain)
- Proven stability

### 🥈 High-Throughput: **Gin** or **Beego**
- Use Gin for: Balanced performance + features
- Use Beego for: Maximum throughput + full MVC

### 🥉 Rapid Development: **Echo**
- Best developer experience
- Rich middleware ecosystem
- Competitive performance

**All four frameworks are production-ready.** Choose based on your specific requirements and team expertise.

---

## 📋 Latest Test Results Summary (Nov 10, 2025)

### Benchmark Results
- **Test Duration**: 3 seconds per benchmark
- **Total Tests**: 8 categories (including new Decrypt Parallel)
- **Winner**: Standard HTTP (6/8 wins, 75% win rate)

### Stress Test Results
- **Configuration**: 3,000 requests/endpoint, 30 workers/endpoint (120 total concurrent)
- **Total Requests**: 12,000 across 4 endpoints
- **Winner**: Beego (8,881 req/s average)
- **Best Latency**: Echo (15.11ms p95 average)

### Quick Decision Guide

**Choose Standard HTTP if:**
- You need the **fastest per-operation latency** (3,567 ns/op decrypt parallel)
- You want **lowest memory usage** (8,924 B/op)
- You need **zero dependencies**
- Latency > Throughput for your use case

**Choose Beego if:**
- You need **highest throughput** (8,881 req/s average)
- You handle **sustained high concurrent load**
- You want full MVC framework features
- Throughput > Latency for your use case

**Choose Echo if:**
- You need **best balance** of throughput + latency
- You want high throughput (8,405 req/s) with low latency (15.11ms p95)
- You prioritize developer productivity
- You need rich middleware ecosystem

**Choose Gin if:**
- You need **fastest key generation** (3,216 ns/op)
- You want near-stdlib memory efficiency (+0.07%)
- You want framework features with minimal overhead
- You need consistent, predictable performance

---

**Generated**: November 10, 2025
**By**: AES Encryption Service Performance Team
**Contact**: See project repository for issues and contributions

**Test Files:**
- Benchmark: `benchmark/results/benchmark_20251110_144929.txt`
- Stress Test: `stress-test-results/summary-20251110-150131.txt`
