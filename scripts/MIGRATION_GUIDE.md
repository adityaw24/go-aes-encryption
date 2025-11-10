# Stress Test Scripts Migration Guide

## Overview

All stress test scripts have been consolidated into a single unified script: `run-performance-tests.sh`

This guide shows how to migrate from the old individual scripts to the new unified script.

---

## Old vs New Script Mapping

### 1. Single Endpoint Testing

**OLD:** `run-stress-test.sh`
```bash
./scripts/run-stress-test.sh -n 10000 -c 100 -e encrypt -f echo
```

**NEW:** `run-performance-tests.sh --single-endpoint`
```bash
./scripts/run-performance-tests.sh --single-endpoint -n 10000 -c 100 -e encrypt -f echo
```

---

### 2. All Frameworks (Single Endpoint)

**OLD:** `stress-test-all-frameworks.sh`
```bash
./scripts/stress-test-all-frameworks.sh -n 10000 -c 100 -e encrypt
```

**NEW:** Not directly supported - use `--all` mode instead (tests all endpoints on all frameworks)
```bash
./scripts/run-performance-tests.sh --all -n 10000 -c 100
```

---

### 3. Single Framework (All Endpoints Concurrent)

**OLD:** `stress-test-concurrent-single.sh`
```bash
./scripts/stress-test-concurrent-single.sh -n 5000 -c 50
# Note: framework was hardcoded in old script
```

**NEW:** `run-performance-tests.sh --single-framework`
```bash
./scripts/run-performance-tests.sh --single-framework -f echo -n 5000 -c 50
```

---

### 4. All Frameworks (All Endpoints Concurrent)

**OLD:** `stress-test-concurrent-all.sh`
```bash
./scripts/stress-test-concurrent-all.sh -n 5000 -c 50
```

**NEW:** `run-performance-tests.sh --all` (default mode)
```bash
./scripts/run-performance-tests.sh --all -n 5000 -c 50
# Or simply:
./scripts/run-performance-tests.sh -n 5000 -c 50
```

---

## New Features

The unified script includes several improvements:

### 1. Automatic Documentation Updates
```bash
# Automatically updates PERFORMANCE_RESULTS.md at the end
./scripts/run-performance-tests.sh --all -n 5000 -c 50

# Skip documentation update if needed
./scripts/run-performance-tests.sh --all -n 5000 -c 50 --no-update
```

### 2. Framework Selection
```bash
# Test specific framework (old scripts had limited options)
./scripts/run-performance-tests.sh --single-framework -f stdhttp
./scripts/run-performance-tests.sh --single-framework -f echo
./scripts/run-performance-tests.sh --single-framework -f gin
./scripts/run-performance-tests.sh --single-framework -f beego
```

### 3. Flexible Port Configuration
```bash
# Use custom port (old scripts had hardcoded or limited port support)
./scripts/run-performance-tests.sh --single-endpoint -f echo -e encrypt -p 8080
```

### 4. Comprehensive Help
```bash
./scripts/run-performance-tests.sh --help
```

---

## Common Use Cases

### Quick Test (Development)
```bash
# Fast test on single framework
./scripts/run-performance-tests.sh --single-framework -f echo -n 1000 -c 10 --no-update
```

### Full Performance Test (CI/Production)
```bash
# Comprehensive test with documentation update
./scripts/run-performance-tests.sh --all -n 5000 -c 50
```

### Endpoint-Specific Analysis
```bash
# Deep dive into specific endpoint performance
./scripts/run-performance-tests.sh --single-endpoint -f echo -e encrypt -n 10000 -c 100
```

### Framework Comparison
```bash
# Compare specific endpoint across all frameworks
for fw in stdhttp echo gin beego; do
  ./scripts/run-performance-tests.sh --single-endpoint -f $fw -e encrypt -n 5000 -c 50
done
```

---

## Migration Checklist

- [ ] Review current usage of old scripts
- [ ] Update CI/CD pipelines to use new unified script
- [ ] Update documentation/README files
- [ ] Test new script with your typical workload
- [ ] Archive or remove old scripts (optional)

---

## Old Scripts Status

The following scripts are now **deprecated** but still available:

1. `run-stress-test.sh` - Use `--single-endpoint` mode instead
2. `stress-test-all-frameworks.sh` - Use `--all` mode instead
3. `stress-test-concurrent-single.sh` - Use `--single-framework` mode instead
4. `stress-test-concurrent-all.sh` - Use `--all` mode instead

These old scripts can be safely removed once you've migrated to the new unified script.

---

## Troubleshooting

### Issue: Script not executable
```bash
chmod +x scripts/run-performance-tests.sh
```

### Issue: Server fails to start
- Check if port is already in use
- Ensure no other server instances are running
- Try different port with `-p` flag

### Issue: Documentation not updating
- Ensure `PERFORMANCE_RESULTS.md` exists in root
- Check file permissions
- Review script output for errors

---

## Support

For questions or issues:
1. Run `./scripts/run-performance-tests.sh --help`
2. Check script output for detailed error messages
3. Review `PERFORMANCE_RESULTS.md` for latest results
