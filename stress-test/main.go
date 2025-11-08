package main

import (
	"bytes"
	"encoding/json"
	"flag"
	"fmt"
	"io"
	"net/http"
	"sort"
	"sync"
	"sync/atomic"
	"time"
)

type Result struct {
	StatusCode int
	Duration   time.Duration
	Error      error
}

type Stats struct {
	TotalRequests   int64
	SuccessRequests int64
	FailedRequests  int64
	TotalDuration   time.Duration
	Latencies       []time.Duration
	ErrorsByCode    map[int]int64
	mu              sync.Mutex
}

func (s *Stats) AddResult(r Result) {
	s.mu.Lock()
	defer s.mu.Unlock()

	atomic.AddInt64(&s.TotalRequests, 1)

	if r.Error != nil {
		atomic.AddInt64(&s.FailedRequests, 1)
		return
	}

	s.Latencies = append(s.Latencies, r.Duration)

	if r.StatusCode >= 200 && r.StatusCode < 300 {
		atomic.AddInt64(&s.SuccessRequests, 1)
	} else {
		atomic.AddInt64(&s.FailedRequests, 1)
		if s.ErrorsByCode == nil {
			s.ErrorsByCode = make(map[int]int64)
		}
		s.ErrorsByCode[r.StatusCode]++
	}
}

func (s *Stats) Calculate() {
	sort.Slice(s.Latencies, func(i, j int) bool {
		return s.Latencies[i] < s.Latencies[j]
	})
}

func (s *Stats) PrintReport(totalDuration time.Duration) {
	s.Calculate()

	fmt.Println("\n" + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + " Stress Test Results " + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}))
	fmt.Println()

	// Summary
	fmt.Printf("Total Requests:    %d\n", s.TotalRequests)
	fmt.Printf("Successful:        %d (%.2f%%)\n", s.SuccessRequests, float64(s.SuccessRequests)/float64(s.TotalRequests)*100)
	fmt.Printf("Failed:            %d (%.2f%%)\n", s.FailedRequests, float64(s.FailedRequests)/float64(s.TotalRequests)*100)
	fmt.Printf("Total Duration:    %v\n", totalDuration)
	fmt.Printf("Requests/sec:      %.2f\n\n", float64(s.TotalRequests)/totalDuration.Seconds())

	if len(s.Latencies) > 0 {
		// Latency stats
		min := s.Latencies[0]
		max := s.Latencies[len(s.Latencies)-1]
		var sum time.Duration
		for _, lat := range s.Latencies {
			sum += lat
		}
		avg := sum / time.Duration(len(s.Latencies))

		p50 := s.Latencies[len(s.Latencies)*50/100]
		p95 := s.Latencies[len(s.Latencies)*95/100]
		p99 := s.Latencies[len(s.Latencies)*99/100]

		fmt.Println("Latency Statistics:")
		fmt.Printf("  Min:             %v\n", min)
		fmt.Printf("  Max:             %v\n", max)
		fmt.Printf("  Average:         %v\n", avg)
		fmt.Printf("  Median (p50):    %v\n", p50)
		fmt.Printf("  p95:             %v\n", p95)
		fmt.Printf("  p99:             %v\n", p99)
		fmt.Println()
	}

	if len(s.ErrorsByCode) > 0 {
		fmt.Println("Errors by Status Code:")
		for code, count := range s.ErrorsByCode {
			fmt.Printf("  %d: %d\n", code, count)
		}
		fmt.Println()
	}

	fmt.Println(string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}) + string([]byte{0xE2, 0x94, 0x80}))
}

func makeRequest(url string, method string, body []byte) Result {
	start := time.Now()

	var req *http.Request
	var err error

	if len(body) > 0 {
		req, err = http.NewRequest(method, url, bytes.NewReader(body))
	} else {
		req, err = http.NewRequest(method, url, nil)
	}

	if err != nil {
		return Result{Error: err, Duration: time.Since(start)}
	}

	req.Header.Set("Content-Type", "application/json")

	client := &http.Client{
		Timeout: 10 * time.Second,
	}

	resp, err := client.Do(req)
	duration := time.Since(start)

	if err != nil {
		return Result{Error: err, Duration: duration}
	}
	defer resp.Body.Close()

	// Read and discard body
	io.Copy(io.Discard, resp.Body)

	return Result{
		StatusCode: resp.StatusCode,
		Duration:   duration,
	}
}

func worker(id int, requests int, url string, method string, body []byte, stats *Stats, wg *sync.WaitGroup) {
	defer wg.Done()

	for i := 0; i < requests; i++ {
		result := makeRequest(url, method, body)
		stats.AddResult(result)
	}
}

func runStressTest(url string, method string, totalRequests int, concurrency int, body []byte) {
	stats := &Stats{}

	fmt.Printf("\nStarting stress test...\n")
	fmt.Printf("URL: %s\n", url)
	fmt.Printf("Method: %s\n", method)
	fmt.Printf("Total Requests: %d\n", totalRequests)
	fmt.Printf("Concurrency: %d\n", concurrency)
	if len(body) > 0 {
		fmt.Printf("Body: %s\n", string(body))
	}
	fmt.Println("\nRunning...")

	requestsPerWorker := totalRequests / concurrency
	remainder := totalRequests % concurrency

	var wg sync.WaitGroup
	start := time.Now()

	for i := 0; i < concurrency; i++ {
		requests := requestsPerWorker
		if i < remainder {
			requests++
		}

		wg.Add(1)
		go worker(i, requests, url, method, body, stats, &wg)
	}

	wg.Wait()
	totalDuration := time.Since(start)

	stats.PrintReport(totalDuration)
}

func main() {
	url := flag.String("url", "http://localhost:8080/health", "Target URL")
	method := flag.String("method", "GET", "HTTP method (GET, POST)")
	requests := flag.Int("n", 1000, "Total number of requests")
	concurrency := flag.Int("c", 10, "Number of concurrent workers")
	bodyData := flag.String("data", "", "Request body (JSON)")
	endpoint := flag.String("endpoint", "health", "Endpoint to test (health, encrypt, decrypt, generate-key)")
	flag.Parse()

	// Prepare request body based on endpoint
	var body []byte
	var finalURL string
	var finalMethod string

	if *bodyData != "" {
		body = []byte(*bodyData)
		finalURL = *url
		finalMethod = *method
	} else {
		// Auto-configure based on endpoint
		port := "8080" // default port
		baseURL := "http://localhost:" + port

		switch *endpoint {
		case "health":
			finalURL = baseURL + "/health"
			finalMethod = "GET"
		case "encrypt":
			finalURL = baseURL + "/encrypt"
			finalMethod = "POST"
			reqBody := map[string]string{
				"plaintext": "Hello, this is a test message for benchmarking!",
				"key":       "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY=",
			}
			body, _ = json.Marshal(reqBody)
		case "decrypt":
			finalURL = baseURL + "/decrypt"
			finalMethod = "POST"
			reqBody := map[string]string{
				"ciphertext": "FBMl2Hj6P3Nb+RjbpLWALelYmS//PFxrMk81DdCwAy0aphDSR8yzO8spAdI2pM1VecakGlUMfNuohkODKzAAXQ==",
				"key":         "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY=",
			}
			body, _ = json.Marshal(reqBody)
		case "generate-key":
			finalURL = baseURL + "/generate-key"
			finalMethod = "POST"
			reqBody := map[string]int{
				"key_length": 32,
			}
			body, _ = json.Marshal(reqBody)
		default:
			finalURL = *url
			finalMethod = *method
		}
	}

	runStressTest(finalURL, finalMethod, *requests, *concurrency, body)
}
