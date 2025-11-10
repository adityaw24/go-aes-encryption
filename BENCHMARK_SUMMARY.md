# AES Encryption Service - Framework Benchmark Summary

## Overview

This document provides a performance comparison of four HTTP server implementations:
- **Standard Library** (net/http)
- **Echo Framework** (github.com/labstack/echo/v4)
- **Beego Framework** (github.com/beego/beego/v2)
- **Gin Framework** (github.com/gin-gonic/gin)

## Test Environment

- **Platform**: darwin/amd64
- **CPU**: VirtualApple @ 2.50GHz
- **Go Version**: 1.24.3
- **Test Duration**: 3 seconds per benchmark
- **Concurrency**: 8 goroutines
- **Last Updated**: November 10, 2025

## Implementation Details

### 1. Standard Library (net/http)
```go
Location: server/stdhttp/server.go
Features:
- Pure Go standard library
- HTTP/2 support via TLS
- Zero external dependencies
- ServeMux for routing
```

### 2. Echo Framework
```go
Location: server/echo/server.go
Features:
- Fast HTTP router
- Built-in middleware
- HTTP/2 support
- JSON handling optimization
```

### 3. Beego Framework
```go
Location: server/beego/server.go
Features:
- Full-featured MVC framework
- Built-in ORM and session management
- HTTP/2 support
- Production-ready features
```

### 4. Gin Framework
```go
Location: server/gin/server.go
Features:
- Fast HTTP framework
- JSON performance optimization
- HTTP/2 support
- Minimal memory allocation
```

## Benchmark Results

### Health Check Endpoint (Sequential)

| Implementation | ns/op | B/op | allocs/op | Winner |
|---------------|-------|------|-----------|--------|
| **Standard HTTP** | **2,411** | 7,127 | 31 | 🏆 |
| Echo          | 2,507 | 7,196 | 32        | |
| Gin           | 2,565 | 7,132 | 31        | |
| Beego         | 3,312 | 7,760 | 37        | |

**Winner: Standard HTTP** - 4.0% faster than Echo, 6.4% faster than Gin, 37.4% faster than Beego

### Generate Key Endpoint (AES-256)

| Implementation | ns/op | B/op | allocs/op | Winner |
|---------------|-------|------|-----------|--------|
| **Gin**       | **3,141** | 7,717 | 33 | 🏆 |
| Standard HTTP | 3,173 | 7,713 | 33        | |
| Echo          | 3,342 | 7,781 | 34        | |
| Beego         | 4,457 | 8,554 | 43        | |

**Winner: Gin** - 1.0% faster than Standard HTTP, 6.4% faster than Echo, 41.9% faster than Beego

### Encrypt Endpoint

| Implementation | ns/op | B/op | allocs/op | Winner |
|---------------|-------|------|-----------|--------|
| **Standard HTTP** | **4,388** | 9,196 | 42 | 🏆 |
| Echo          | 4,712 | 9,266 | 43        | |
| Gin           | 4,776 | 9,202 | 42        | |
| Beego         | 5,509 | 10,039 | 52        | |

**Winner: Standard HTTP** - 7.4% faster than Echo, 8.8% faster than Gin, 25.5% faster than Beego

### Decrypt Endpoint

| Implementation | ns/op | B/op | allocs/op | Winner |
|---------------|-------|------|-----------|--------|
| **Echo**      | **3,912** | 9,080 | 39 | 🏆 |
| Gin           | 3,997 | 9,017 | 38        | |
| Standard HTTP | 4,002 | 9,011 | 38        | |
| Beego         | 5,603 | 9,853 | 48        | |

**Winner: Echo** - 2.2% faster than Gin, 2.3% faster than Standard HTTP, 43.2% faster than Beego

### Health Check (Parallel - 8 goroutines)

| Implementation | ns/op | B/op | allocs/op | Winner |
|---------------|-------|------|-----------|--------|
| **Standard HTTP** | **2,273** | 7,133 | 31 | 🏆 |
| Echo          | 2,521 | 7,206 | 32        | |
| Gin           | 2,820 | 7,143 | 31        | |
| Beego         | 3,054 | 7,788 | 37        | |

**Winner: Standard HTTP** - 10.9% faster than Echo, 24.1% faster than Gin, 34.4% faster than Beego

### Encrypt (Parallel - 8 goroutines)

| Implementation | ns/op | B/op | allocs/op | Winner |
|---------------|-------|------|-----------|--------|
| **Standard HTTP** | **3,626** | 9,199 | 42 | 🏆 |
| Gin           | 3,650 | 9,213 | 42        | |
| Beego         | 4,269 | 10,058 | 52        | |
| Echo          | 4,441 | 9,274 | 43        | |

**Winner: Standard HTTP** - 0.7% faster than Gin, 17.7% faster than Beego, 22.5% faster than Echo

### Decrypt (Parallel - 8 goroutines)

| Implementation | ns/op | B/op | allocs/op | Winner |
|---------------|-------|------|-----------|--------|
| **Standard HTTP** | **2,976** | 9,014 | 38 | 🏆 |
| Echo          | 3,095 | 9,090 | 39        | |
| Gin           | 3,168 | 9,029 | 38        | |
| Beego         | 4,289 | 9,882 | 48        | |

**Winner: Standard HTTP** - 4.0% faster than Echo, 6.5% faster than Gin, 44.1% faster than Beego

### Memory Allocation Benchmark

| Implementation | ns/op | B/op | allocs/op | Winner |
|---------------|-------|------|-----------|--------|
| **Gin**       | **4,338** | 8,930 | 42 | 🥇 Balanced |
| Echo          | 4,362 | 8,994 | 43        | 🥈 Speed |
| Standard HTTP | 4,364 | **8,924** | **42**        | 🥉 Memory |
| Beego         | 5,415 | 9,769 | 52        | |

**Winner: Gin** (best speed-memory balance) / **Standard HTTP** (lowest memory) / **Echo** (competitive)

## How to Run Benchmarks

```bash
# Run all benchmarks
./scripts/run-benchmarks.sh

# Run specific benchmark
go test -bench=BenchmarkHealthCheck -benchmem ./benchmark/...

# Run with CPU profiling
go test -bench=. -benchmem -cpuprofile=cpu.prof ./benchmark/...

# Run with memory profiling
go test -bench=. -benchmem -memprofile=mem.prof ./benchmark/...
```

## Switching Between Implementations

Update `.env` file:
```bash
# Use Standard Library
SERVER_TYPE=stdhttp

# Use Echo
SERVER_TYPE=echo

# Use Beego
SERVER_TYPE=beego

# Use Gin
SERVER_TYPE=gin
```

Then run:
```bash
go run main.go
```

## Overall Performance Summary

### Wins by Framework:
- **Standard HTTP**: 5 wins 🥇 (Health Check Sequential, Encrypt, Health Check Parallel, Encrypt Parallel, Decrypt Parallel)
- **Gin**: 2 wins 🥈 (Generate Key, Memory Allocation Balance)
- **Echo**: 1 win 🥉 (Decrypt)
- **Beego**: 0 wins (Slower than others)

### Performance Rankings:

#### Speed (lower ns/op is better):
1. 🥇 **Standard HTTP** - Best overall performance (won 5/8 benchmarks, 62.5% win rate)
2. 🥈 **Gin** - Excellent performance, especially at key generation (won 2/8 benchmarks, 25% win rate)
3. 🥉 **Echo** - Very competitive, best at decryption (won 1/8 benchmarks, 12.5% win rate)
4. **Beego** - 17-44% slower than others (0/8 benchmarks)

#### Memory Efficiency (lower B/op is better):
1. 🥇 **Standard HTTP** - 8,924 B/op (most efficient)
2. 🥈 **Gin** - 8,930 B/op (+0.07%)
3. 🥉 **Echo** - 8,994 B/op (+0.8%)
4. **Beego** - 9,769 B/op (+9.5%)

#### Allocations (lower allocs/op is better):
1. 🥇 **Standard HTTP** - 42 allocs/op
2. 🥇 **Gin** - 42 allocs/op (tied)
3. 🥈 **Echo** - 43 allocs/op
4. 🥉 **Beego** - 52 allocs/op

## Key Insights

### 1. Performance Differences Are Minimal
- **Maximum difference: < 25%** across most benchmarks
- All implementations are **production-ready**
- Real-world network latency (10-100ms) will dominate framework overhead (2-5µs)
- Choose based on **maintainability and features**, not raw speed alone

### 2. Standard HTTP is the Clear Winner
- ✅ **Won 5 out of 8 benchmarks** (most wins, 62.5% win rate)
- ✅ **Best performance in parallel workloads** (won both encrypt and decrypt parallel tests)
- ✅ **Fastest at health checks** (4.0-34.4% faster than others)
- ✅ **Fastest at encryption** (7.4-25.5% faster in sequential, 0.7-22.5% faster in parallel)
- ✅ **Fastest at parallel decryption** (4.0-44.1% faster than others)
- ✅ **Lowest memory footprint** (8,924 B/op, important for containers/microservices)
- ✅ **Zero external dependencies** (easier maintenance, smaller binary)
- ✅ Most **consistent performance** across all operations

### 3. Gin is Strong Contender
- ✅ **Won 2 out of 8 benchmarks** (25% win rate)
- ✅ **Fastest at key generation** (1.0-41.9% faster than others)
- ✅ **Best speed-memory balance** in memory allocation test
- ✅ **Tied with StdHTTP** for lowest allocations (42 allocs/op)
- ✅ **Second-lowest memory footprint** (8,930 B/op, only 0.07% more than StdHTTP)
- ✅ Performance within **0.7-10%** of Standard HTTP
- ✅ Excellent for **high-performance** applications needing framework features

### 4. Echo is Competitive but Not Leading
- ✅ **Won 1 out of 8 benchmarks** (12.5% win rate)
- ✅ **Best at sequential decryption** (2.2-43.2% faster than others)
- ⚠️ Slower at most other operations (4.0-22.5% slower than Standard HTTP)
- ⚠️ Slightly higher memory usage (8,994 B/op, 0.8% more than StdHTTP)
- ✅ Still good balance of **speed and developer features**
- ✅ Competitive for most workloads

### 5. Beego is Feature-Rich but Slower
- ⚠️ **Won 0 out of 8 benchmarks** (0% win rate)
- ⚠️ **17-44% slower** than top performers
- ⚠️ **Higher memory usage** (9,769 B/op, 9.5% more than StdHTTP)
- ⚠️ **Most allocations** (52 allocs/op, 24% more than top frameworks)
- ✅ Good for **MVC applications** where performance is not critical
- ✅ Best when you need **full-featured framework** with ORM, sessions, etc.

## Recommendations

### Use **Standard HTTP** (net/http) if:
- ✅ **Maximum performance** is critical (won 62.5% of benchmarks)
- ✅ **Zero dependencies** is a priority (smaller binary, easier updates)
- ✅ **Minimal memory footprint** required (containers, cloud functions)
- ✅ **Best concurrent performance** needed (won both parallel encrypt and decrypt tests)
- ✅ **Fastest health checks** required (4.0-37.4% faster)
- ✅ **Fastest encryption** needed (7.4-25.5% faster)
- ✅ **Fastest parallel decryption** needed (4.0-44.1% faster)
- ✅ **Long-term stability** is critical (backed by Go team)
- ✅ Deploying to **resource-constrained environments**

**Best for**: Production microservices, serverless, high-concurrency applications, performance-critical services

### Use **Gin Framework** if:
- ✅ Need **framework features with near-stdlib performance** (0.7-10% of StdHTTP)
- ✅ Want **fastest key generation** (1.0-41.9% faster than others)
- ✅ Want **minimal memory footprint** among frameworks (only 0.07% more than stdlib)
- ✅ **Tied for lowest allocations** with Standard HTTP (42 allocs/op)
- ✅ Need **fast JSON serialization** (Gin's specialty)
- ✅ Prefer **production-ready defaults** (release mode, optimized middleware)
- ✅ Team values **framework ergonomics** with minimal overhead

**Best for**: High-performance APIs, microservices, teams wanting speed + convenience

### Use **Echo Framework** if:
- ✅ **Decryption performance** is the critical workload (2.2-43.2% faster)
- ✅ Need **rich middleware ecosystem** (auth, logging, rate limiting)
- ✅ **Developer productivity** is priority (validation, binding, etc.)
- ✅ Want **built-in features** without extra packages
- ✅ Team prefers **framework conventions** over stdlib
- ✅ Performance within **4.0-22.5%** of Standard HTTP is acceptable

**Best for**: Rapid development, feature-rich APIs, decryption-heavy workloads, teams wanting batteries-included

### Use **Beego Framework** if:
- ✅ Need **full MVC framework** with batteries included
- ✅ Want **built-in ORM** for database operations
- ✅ Need **session management** and authentication out of the box
- ✅ Building **traditional web applications** with server-side rendering
- ✅ **Performance is not the top priority** (CRUD apps, admin panels)
- ✅ Team prefers **convention over configuration**

**Best for**: Full-stack web applications, admin dashboards, traditional MVC projects

## Final Verdict

### For This AES Encryption Service:

**Winner: Standard HTTP (net/http) 🥇**

**Standard HTTP** wins for:
1. **Best overall performance** (5 out of 8 benchmarks, 62.5% win rate)
2. **Fastest at health checks** (4.0-37.4% faster, crucial for monitoring)
3. **Fastest at encryption** (7.4-25.5% faster sequential, 0.7-22.5% faster parallel)
4. **Best parallel performance** (won both encrypt and decrypt parallel tests)
5. **Fastest parallel decryption** (4.0-44.1% faster than others)
6. **Absolute lowest memory** (8,924 B/op, best for containers)
7. **Lowest allocations** (tied at 42 allocs/op)
8. **Zero dependencies** (easier to maintain long-term)
9. **Production stability** backed by Go team

**Gin Framework** 🥈 is excellent for:
1. **Won 2 out of 8 benchmarks** (25% win rate)
2. **Fastest key generation** (1.0-41.9% faster than others)
3. **Best speed-memory balance** in allocation test
4. **Near-identical memory efficiency** to stdlib (+0.07%)
5. **Tied for lowest allocations** (42 allocs/op)
6. **Framework features with minimal overhead**
7. **Performance within 0.7-10%** of Standard HTTP

**Echo Framework** 🥉 is good for:
1. **Won 1 out of 8 benchmarks** (12.5% win rate)
2. **Fastest at sequential decryption** (2.2-43.2% faster than others)
3. **Rich middleware ecosystem** for rapid development
4. **Competitive performance** (within 4.0-22.5% of Standard HTTP)
5. **Excellent developer experience**

**Beego** is suitable for:
- Full-stack MVC applications
- Admin panels and CRUD apps
- When you need built-in ORM and session management
- Performance is not the top priority (0 wins, 17-44% slower)

**All four are production-ready.** Choose based on your priorities:
- **Maximum performance + zero dependencies** → Standard HTTP
- **Framework features + near-stdlib performance** → Gin
- **Sequential decryption performance + developer productivity** → Echo
- **Full MVC framework** → Beego

## Additional Resources

- [Standard Library HTTP Documentation](https://pkg.go.dev/net/http)
- [Echo Framework Documentation](https://echo.labstack.com/)
- [Beego Framework Documentation](https://beego.wiki/)
- [Gin Framework Documentation](https://gin-gonic.com/)
