#!/bin/bash

# AES Encryption Service - Benchmark Script
# Compares performance of Standard HTTP, Echo, and Chi implementations

echo "=========================================="
echo "AES Encryption Service - Benchmark"
echo "=========================================="
echo ""
echo "Running comprehensive benchmarks..."
echo "This may take several minutes..."
echo ""

# Create benchmark results directory
mkdir -p benchmark/results

# Run benchmarks and save to file
BENCHMARK_FILE="benchmark/results/benchmark_$(date +%Y%m%d_%H%M%S).txt"

echo "Running benchmarks..." | tee "$BENCHMARK_FILE"
echo "Date: $(date)" | tee -a "$BENCHMARK_FILE"
echo "Go version: $(go version)" | tee -a "$BENCHMARK_FILE"
echo "" | tee -a "$BENCHMARK_FILE"

# Run all benchmarks with memory allocation stats
cd /Users/aditya/project/go-aes-encryption
go test -bench=. -benchmem -benchtime=3s ./benchmark/... | tee -a "$BENCHMARK_FILE"

echo "" | tee -a "$BENCHMARK_FILE"
echo "=========================================="
echo "Benchmark Results Summary"
echo "=========================================="

# Create comparison script
cat > /tmp/benchmark_compare.awk << 'EOF'
BEGIN {
    print "\n=== Performance Comparison ==="
    print sprintf("%-40s %15s %15s %15s", "Benchmark", "StdHTTP", "Echo", "Chi")
    print "--------------------------------------------------------------------------------"
}

/BenchmarkHealthCheck-/ {
    if ($1 ~ /StdHTTP/) { std_health = $3; std_health_ns = $4 }
    if ($1 ~ /Echo/) { echo_health = $3; echo_health_ns = $4 }
    if ($1 ~ /Chi/) { chi_health = $3; chi_health_ns = $4 }
}

/BenchmarkGenerateKey-/ {
    if ($1 ~ /StdHTTP/) { std_genkey = $3; std_genkey_ns = $4 }
    if ($1 ~ /Echo/) { echo_genkey = $3; echo_genkey_ns = $4 }
    if ($1 ~ /Chi/) { chi_genkey = $3; chi_genkey_ns = $4 }
}

/BenchmarkEncrypt-/ && !/Parallel/ {
    if ($1 ~ /StdHTTP/) { std_enc = $3; std_enc_ns = $4 }
    if ($1 ~ /Echo/) { echo_enc = $3; echo_enc_ns = $4 }
    if ($1 ~ /Chi/) { chi_enc = $3; chi_enc_ns = $4 }
}

/BenchmarkDecrypt-/ && !/Parallel/ {
    if ($1 ~ /StdHTTP/) { std_dec = $3; std_dec_ns = $4 }
    if ($1 ~ /Echo/) { echo_dec = $3; echo_dec_ns = $4 }
    if ($1 ~ /Chi/) { chi_dec = $3; chi_dec_ns = $4 }
}

/BenchmarkHealthCheckParallel-/ {
    if ($1 ~ /StdHTTP/) { std_health_par = $3; std_health_par_ns = $4 }
    if ($1 ~ /Echo/) { echo_health_par = $3; echo_health_par_ns = $4 }
    if ($1 ~ /Chi/) { chi_health_par = $3; chi_health_par_ns = $4 }
}

/BenchmarkEncryptParallel-/ {
    if ($1 ~ /StdHTTP/) { std_enc_par = $3; std_enc_par_ns = $4 }
    if ($1 ~ /Echo/) { echo_enc_par = $3; echo_enc_par_ns = $4 }
    if ($1 ~ /Chi/) { chi_enc_par = $3; chi_enc_par_ns = $4 }
}

END {
    print sprintf("%-40s %15s %15s %15s", "Health Check", std_health_ns, echo_health_ns, chi_health_ns)
    print sprintf("%-40s %15s %15s %15s", "Generate Key", std_genkey_ns, echo_genkey_ns, chi_genkey_ns)
    print sprintf("%-40s %15s %15s %15s", "Encrypt", std_enc_ns, echo_enc_ns, chi_enc_ns)
    print sprintf("%-40s %15s %15s %15s", "Decrypt", std_dec_ns, echo_dec_ns, chi_dec_ns)
    print sprintf("%-40s %15s %15s %15s", "Health Check (Parallel)", std_health_par_ns, echo_health_par_ns, chi_health_par_ns)
    print sprintf("%-40s %15s %15s %15s", "Encrypt (Parallel)", std_enc_par_ns, echo_enc_par_ns, chi_enc_par_ns)
    print ""
    print "Note: Lower numbers (ns/op) are better"
}
EOF

# Run comparison
awk -f /tmp/benchmark_compare.awk "$BENCHMARK_FILE" | tee -a "$BENCHMARK_FILE"

echo ""
echo "=========================================="
echo "Benchmark Complete!"
echo "=========================================="
echo "Full results saved to: $BENCHMARK_FILE"
echo ""
echo "Quick Summary:"
grep -A 20 "=== Performance Comparison ===" "$BENCHMARK_FILE" || echo "See full results in $BENCHMARK_FILE"

# Clean up
rm -f /tmp/benchmark_compare.awk
