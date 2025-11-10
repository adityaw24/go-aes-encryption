#!/bin/bash

# AES Encryption Service - Benchmark Script
# Compares performance of Standard HTTP, Echo, Beego, and Gin implementations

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
    print sprintf("%-40s %12s %12s %12s %12s %12s", "Benchmark", "StdHTTP", "Echo", "Beego", "Gin", "Winner")
    print "----------------------------------------------------------------------------------------------------"
}

# Parse benchmark results (field 2 is iterations, field 3 is ns/op value, field 4 is "ns/op")
/^BenchmarkHealthCheck_/ && !/Parallel/ {
    if ($1 ~ /_StdHTTP-/) { std_health_ns = $3 }
    if ($1 ~ /_Echo-/) { echo_health_ns = $3 }
    if ($1 ~ /_Beego-/) { beego_health_ns = $3 }
    if ($1 ~ /_Gin-/) { gin_health_ns = $3 }
}

/^BenchmarkGenerateKey_/ {
    if ($1 ~ /_StdHTTP-/) { std_genkey_ns = $3 }
    if ($1 ~ /_Echo-/) { echo_genkey_ns = $3 }
    if ($1 ~ /_Beego-/) { beego_genkey_ns = $3 }
    if ($1 ~ /_Gin-/) { gin_genkey_ns = $3 }
}

/^BenchmarkEncrypt_/ && !/Parallel/ {
    if ($1 ~ /_StdHTTP-/) { std_enc_ns = $3 }
    if ($1 ~ /_Echo-/) { echo_enc_ns = $3 }
    if ($1 ~ /_Beego-/) { beego_enc_ns = $3 }
    if ($1 ~ /_Gin-/) { gin_enc_ns = $3 }
}

/^BenchmarkDecrypt_/ && !/Parallel/ {
    if ($1 ~ /_StdHTTP-/) { std_dec_ns = $3 }
    if ($1 ~ /_Echo-/) { echo_dec_ns = $3 }
    if ($1 ~ /_Beego-/) { beego_dec_ns = $3 }
    if ($1 ~ /_Gin-/) { gin_dec_ns = $3 }
}

/^BenchmarkHealthCheckParallel_/ {
    if ($1 ~ /_StdHTTP-/) { std_health_par_ns = $3 }
    if ($1 ~ /_Echo-/) { echo_health_par_ns = $3 }
    if ($1 ~ /_Beego-/) { beego_health_par_ns = $3 }
    if ($1 ~ /_Gin-/) { gin_health_par_ns = $3 }
}

/^BenchmarkEncryptParallel_/ {
    if ($1 ~ /_StdHTTP-/) { std_enc_par_ns = $3 }
    if ($1 ~ /_Echo-/) { echo_enc_par_ns = $3 }
    if ($1 ~ /_Beego-/) { beego_enc_par_ns = $3 }
    if ($1 ~ /_Gin-/) { gin_enc_par_ns = $3 }
}

/^BenchmarkDecryptParallel_/ {
    if ($1 ~ /_StdHTTP-/) { std_dec_par_ns = $3 }
    if ($1 ~ /_Echo-/) { echo_dec_par_ns = $3 }
    if ($1 ~ /_Beego-/) { beego_dec_par_ns = $3 }
    if ($1 ~ /_Gin-/) { gin_dec_par_ns = $3 }
}

/^BenchmarkMemoryAlloc_/ {
    if ($1 ~ /_StdHTTP-/) { std_mem_ns = $3 }
    if ($1 ~ /_Echo-/) { echo_mem_ns = $3 }
    if ($1 ~ /_Beego-/) { beego_mem_ns = $3 }
    if ($1 ~ /_Gin-/) { gin_mem_ns = $3 }
}

function find_winner(std, echo, beego, gin) {
    min_val = std + 0
    winner = "StdHTTP"

    if (echo + 0 < min_val && echo + 0 > 0) { min_val = echo + 0; winner = "Echo" }
    if (beego + 0 < min_val && beego + 0 > 0) { min_val = beego + 0; winner = "Beego" }
    if (gin + 0 < min_val && gin + 0 > 0) { min_val = gin + 0; winner = "Gin" }

    return winner
}

END {
    # Health Check
    winner = find_winner(std_health_ns, echo_health_ns, beego_health_ns, gin_health_ns)
    print sprintf("%-40s %12s %12s %12s %12s %12s", "Health Check", std_health_ns, echo_health_ns, beego_health_ns, gin_health_ns, winner)

    # Generate Key
    winner = find_winner(std_genkey_ns, echo_genkey_ns, beego_genkey_ns, gin_genkey_ns)
    print sprintf("%-40s %12s %12s %12s %12s %12s", "Generate Key", std_genkey_ns, echo_genkey_ns, beego_genkey_ns, gin_genkey_ns, winner)

    # Encrypt
    winner = find_winner(std_enc_ns, echo_enc_ns, beego_enc_ns, gin_enc_ns)
    print sprintf("%-40s %12s %12s %12s %12s %12s", "Encrypt", std_enc_ns, echo_enc_ns, beego_enc_ns, gin_enc_ns, winner)

    # Decrypt
    winner = find_winner(std_dec_ns, echo_dec_ns, beego_dec_ns, gin_dec_ns)
    print sprintf("%-40s %12s %12s %12s %12s %12s", "Decrypt", std_dec_ns, echo_dec_ns, beego_dec_ns, gin_dec_ns, winner)

    # Health Check Parallel
    winner = find_winner(std_health_par_ns, echo_health_par_ns, beego_health_par_ns, gin_health_par_ns)
    print sprintf("%-40s %12s %12s %12s %12s %12s", "Health Check (Parallel)", std_health_par_ns, echo_health_par_ns, beego_health_par_ns, gin_health_par_ns, winner)

    # Encrypt Parallel
    winner = find_winner(std_enc_par_ns, echo_enc_par_ns, beego_enc_par_ns, gin_enc_par_ns)
    print sprintf("%-40s %12s %12s %12s %12s %12s", "Encrypt (Parallel)", std_enc_par_ns, echo_enc_par_ns, beego_enc_par_ns, gin_enc_par_ns, winner)

    # Decrypt Parallel
    winner = find_winner(std_dec_par_ns, echo_dec_par_ns, beego_dec_par_ns, gin_dec_par_ns)
    print sprintf("%-40s %12s %12s %12s %12s %12s", "Decrypt (Parallel)", std_dec_par_ns, echo_dec_par_ns, beego_dec_par_ns, gin_dec_par_ns, winner)

    # Memory Allocation
    winner = find_winner(std_mem_ns, echo_mem_ns, beego_mem_ns, gin_mem_ns)
    print sprintf("%-40s %12s %12s %12s %12s %12s", "Memory Allocation", std_mem_ns, echo_mem_ns, beego_mem_ns, gin_mem_ns, winner)

    print ""
    print "Note: Lower numbers (ns/op) are better"
    print ""

    # Calculate wins
    std_wins = 0; echo_wins = 0; beego_wins = 0; gin_wins = 0

    if (find_winner(std_health_ns, echo_health_ns, beego_health_ns, gin_health_ns) == "StdHTTP") std_wins++
    if (find_winner(std_health_ns, echo_health_ns, beego_health_ns, gin_health_ns) == "Echo") echo_wins++
    if (find_winner(std_health_ns, echo_health_ns, beego_health_ns, gin_health_ns) == "Beego") beego_wins++
    if (find_winner(std_health_ns, echo_health_ns, beego_health_ns, gin_health_ns) == "Gin") gin_wins++

    if (find_winner(std_genkey_ns, echo_genkey_ns, beego_genkey_ns, gin_genkey_ns) == "StdHTTP") std_wins++
    if (find_winner(std_genkey_ns, echo_genkey_ns, beego_genkey_ns, gin_genkey_ns) == "Echo") echo_wins++
    if (find_winner(std_genkey_ns, echo_genkey_ns, beego_genkey_ns, gin_genkey_ns) == "Beego") beego_wins++
    if (find_winner(std_genkey_ns, echo_genkey_ns, beego_genkey_ns, gin_genkey_ns) == "Gin") gin_wins++

    if (find_winner(std_enc_ns, echo_enc_ns, beego_enc_ns, gin_enc_ns) == "StdHTTP") std_wins++
    if (find_winner(std_enc_ns, echo_enc_ns, beego_enc_ns, gin_enc_ns) == "Echo") echo_wins++
    if (find_winner(std_enc_ns, echo_enc_ns, beego_enc_ns, gin_enc_ns) == "Beego") beego_wins++
    if (find_winner(std_enc_ns, echo_enc_ns, beego_enc_ns, gin_enc_ns) == "Gin") gin_wins++

    if (find_winner(std_dec_ns, echo_dec_ns, beego_dec_ns, gin_dec_ns) == "StdHTTP") std_wins++
    if (find_winner(std_dec_ns, echo_dec_ns, beego_dec_ns, gin_dec_ns) == "Echo") echo_wins++
    if (find_winner(std_dec_ns, echo_dec_ns, beego_dec_ns, gin_dec_ns) == "Beego") beego_wins++
    if (find_winner(std_dec_ns, echo_dec_ns, beego_dec_ns, gin_dec_ns) == "Gin") gin_wins++

    if (find_winner(std_health_par_ns, echo_health_par_ns, beego_health_par_ns, gin_health_par_ns) == "StdHTTP") std_wins++
    if (find_winner(std_health_par_ns, echo_health_par_ns, beego_health_par_ns, gin_health_par_ns) == "Echo") echo_wins++
    if (find_winner(std_health_par_ns, echo_health_par_ns, beego_health_par_ns, gin_health_par_ns) == "Beego") beego_wins++
    if (find_winner(std_health_par_ns, echo_health_par_ns, beego_health_par_ns, gin_health_par_ns) == "Gin") gin_wins++

    if (find_winner(std_enc_par_ns, echo_enc_par_ns, beego_enc_par_ns, gin_enc_par_ns) == "StdHTTP") std_wins++
    if (find_winner(std_enc_par_ns, echo_enc_par_ns, beego_enc_par_ns, gin_enc_par_ns) == "Echo") echo_wins++
    if (find_winner(std_enc_par_ns, echo_enc_par_ns, beego_enc_par_ns, gin_enc_par_ns) == "Beego") beego_wins++
    if (find_winner(std_enc_par_ns, echo_enc_par_ns, beego_enc_par_ns, gin_enc_par_ns) == "Gin") gin_wins++

    if (find_winner(std_dec_par_ns, echo_dec_par_ns, beego_dec_par_ns, gin_dec_par_ns) == "StdHTTP") std_wins++
    if (find_winner(std_dec_par_ns, echo_dec_par_ns, beego_dec_par_ns, gin_dec_par_ns) == "Echo") echo_wins++
    if (find_winner(std_dec_par_ns, echo_dec_par_ns, beego_dec_par_ns, gin_dec_par_ns) == "Beego") beego_wins++
    if (find_winner(std_dec_par_ns, echo_dec_par_ns, beego_dec_par_ns, gin_dec_par_ns) == "Gin") gin_wins++

    if (find_winner(std_mem_ns, echo_mem_ns, beego_mem_ns, gin_mem_ns) == "StdHTTP") std_wins++
    if (find_winner(std_mem_ns, echo_mem_ns, beego_mem_ns, gin_mem_ns) == "Echo") echo_wins++
    if (find_winner(std_mem_ns, echo_mem_ns, beego_mem_ns, gin_mem_ns) == "Beego") beego_wins++
    if (find_winner(std_mem_ns, echo_mem_ns, beego_mem_ns, gin_mem_ns) == "Gin") gin_wins++

    print "=== Overall Winner Summary ==="
    print sprintf("Standard HTTP: %d wins", std_wins)
    print sprintf("Echo:          %d wins", echo_wins)
    print sprintf("Beego:         %d wins", beego_wins)
    print sprintf("Gin:           %d wins", gin_wins)
    print ""

    # Determine overall winner
    max_wins = std_wins
    overall_winner = "Standard HTTP"
    if (echo_wins > max_wins) { max_wins = echo_wins; overall_winner = "Echo" }
    if (beego_wins > max_wins) { max_wins = beego_wins; overall_winner = "Beego" }
    if (gin_wins > max_wins) { max_wins = gin_wins; overall_winner = "Gin" }

    print "Overall Winner: " overall_winner " with " max_wins " wins out of 8 benchmarks"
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
