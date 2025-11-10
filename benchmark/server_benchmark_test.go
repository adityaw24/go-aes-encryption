package benchmark

import (
	"bytes"
	"net/http"
	"net/http/httptest"
	"testing"

	"go-aes-encryption/handler"
	beegoserver "go-aes-encryption/server/beego"
	echoserver "go-aes-encryption/server/echo"
	ginserver "go-aes-encryption/server/gin"

	beego "github.com/beego/beego/v2/server/web"
	"github.com/gin-gonic/gin"
	"github.com/labstack/echo/v4"
	echomiddleware "github.com/labstack/echo/v4/middleware"
)

// Benchmark helper functions
func makeRequest(b *testing.B, handler http.Handler, method, path string, body []byte) {
	req := httptest.NewRequest(method, path, bytes.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	handler.ServeHTTP(w, req)

	if w.Code != http.StatusOK {
		b.Errorf("Expected status 200, got %d: %s", w.Code, w.Body.String())
	}
}

// getValidCiphertext generates a valid ciphertext for decrypt benchmarks
func getValidCiphertext() string {
	// This is a pre-encrypted ciphertext for the plaintext "Hello, this is a test message for benchmarking!"
	// using the key "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="
	// Generated once to avoid overhead in benchmarks
	return "FBMl2Hj6P3Nb+RjbpLWALelYmS//PFxrMk81DdCwAy0aphDSR8yzO8spAdI2pM1VecakGlUMfNuohkODKzAAXQ=="
}

// Setup functions for each server type
func setupStdHTTP() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("/health", handler.HealthHandler)
	mux.HandleFunc("/encrypt", handler.EncryptHandler)
	mux.HandleFunc("/decrypt", handler.DecryptHandler)
	mux.HandleFunc("/generate-key", handler.GenerateKeyHandler)
	return mux
}

func setupEcho() http.Handler {
	e := echo.New()
	e.HideBanner = true
	// Disable middleware for benchmarking
	e.Use(echomiddleware.Recover())

	e.GET("/health", echoserver.WrapHandler(handler.HealthHandler))
	e.POST("/encrypt", echoserver.WrapHandler(handler.EncryptHandler))
	e.POST("/decrypt", echoserver.WrapHandler(handler.DecryptHandler))
	e.POST("/generate-key", echoserver.WrapHandler(handler.GenerateKeyHandler))

	return e
}

func setupBeego() http.Handler {
	// Disable Beego's default logging for benchmarking
	beego.BConfig.Log.AccessLogs = false
	beego.BConfig.RunMode = "prod"

	// Register routes (Beego will handle duplicates)
	beego.Router("/health", &beegoserver.HealthController{})
	beego.Router("/encrypt", &beegoserver.EncryptController{})
	beego.Router("/decrypt", &beegoserver.DecryptController{})
	beego.Router("/generate-key", &beegoserver.GenerateKeyController{})

	return beego.BeeApp.Handlers
}

func setupGin() http.Handler {
	gin.SetMode(gin.ReleaseMode)
	g := gin.New()
	// Disable middleware for benchmarking
	g.Use(gin.Recovery())

	g.GET("/health", ginserver.WrapHandler(handler.HealthHandler))
	g.POST("/encrypt", ginserver.WrapHandler(handler.EncryptHandler))
	g.POST("/decrypt", ginserver.WrapHandler(handler.DecryptHandler))
	g.POST("/generate-key", ginserver.WrapHandler(handler.GenerateKeyHandler))

	return g
}

// Benchmark Health Check endpoint
func BenchmarkHealthCheck_StdHTTP(b *testing.B) {
	handler := setupStdHTTP()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "GET", "/health", nil)
	}
}

func BenchmarkHealthCheck_Echo(b *testing.B) {
	handler := setupEcho()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "GET", "/health", nil)
	}
}

func BenchmarkHealthCheck_Beego(b *testing.B) {
	handler := setupBeego()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "GET", "/health", nil)
	}
}

func BenchmarkHealthCheck_Gin(b *testing.B) {
	handler := setupGin()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "GET", "/health", nil)
	}
}

// Benchmark Generate Key endpoint
func BenchmarkGenerateKey_StdHTTP(b *testing.B) {
	handler := setupStdHTTP()
	body := []byte(`{"key_length": 32}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/generate-key", body)
	}
}

func BenchmarkGenerateKey_Echo(b *testing.B) {
	handler := setupEcho()
	body := []byte(`{"key_length": 32}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/generate-key", body)
	}
}

func BenchmarkGenerateKey_Beego(b *testing.B) {
	handler := setupBeego()
	body := []byte(`{"key_length": 32}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/generate-key", body)
	}
}

func BenchmarkGenerateKey_Gin(b *testing.B) {
	handler := setupGin()
	body := []byte(`{"key_length": 32}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/generate-key", body)
	}
}

// Benchmark Encrypt endpoint
func BenchmarkEncrypt_StdHTTP(b *testing.B) {
	handler := setupStdHTTP()
	body := []byte(`{"plaintext": "Hello, this is a test message for benchmarking!", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/encrypt", body)
	}
}

func BenchmarkEncrypt_Echo(b *testing.B) {
	handler := setupEcho()
	body := []byte(`{"plaintext": "Hello, this is a test message for benchmarking!", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/encrypt", body)
	}
}

func BenchmarkEncrypt_Beego(b *testing.B) {
	handler := setupBeego()
	body := []byte(`{"plaintext": "Hello, this is a test message for benchmarking!", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/encrypt", body)
	}
}

func BenchmarkEncrypt_Gin(b *testing.B) {
	handler := setupGin()
	body := []byte(`{"plaintext": "Hello, this is a test message for benchmarking!", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/encrypt", body)
	}
}

// Benchmark Decrypt endpoint
func BenchmarkDecrypt_StdHTTP(b *testing.B) {
	handler := setupStdHTTP()
	// Use valid pre-encrypted ciphertext
	ciphertext := getValidCiphertext()
	body := []byte(`{"ciphertext": "` + ciphertext + `", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/decrypt", body)
	}
}

func BenchmarkDecrypt_Echo(b *testing.B) {
	handler := setupEcho()
	ciphertext := getValidCiphertext()
	body := []byte(`{"ciphertext": "` + ciphertext + `", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/decrypt", body)
	}
}

func BenchmarkDecrypt_Beego(b *testing.B) {
	handler := setupBeego()
	ciphertext := getValidCiphertext()
	body := []byte(`{"ciphertext": "` + ciphertext + `", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/decrypt", body)
	}
}

func BenchmarkDecrypt_Gin(b *testing.B) {
	handler := setupGin()
	ciphertext := getValidCiphertext()
	body := []byte(`{"ciphertext": "` + ciphertext + `", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/decrypt", body)
	}
}

// Benchmark with concurrent requests
func BenchmarkHealthCheckParallel_StdHTTP(b *testing.B) {
	handler := setupStdHTTP()
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "GET", "/health", nil)
		}
	})
}

func BenchmarkHealthCheckParallel_Echo(b *testing.B) {
	handler := setupEcho()
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "GET", "/health", nil)
		}
	})
}

func BenchmarkHealthCheckParallel_Beego(b *testing.B) {
	handler := setupBeego()
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "GET", "/health", nil)
		}
	})
}

func BenchmarkHealthCheckParallel_Gin(b *testing.B) {
	handler := setupGin()
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "GET", "/health", nil)
		}
	})
}

// Benchmark with concurrent encrypt operations
func BenchmarkEncryptParallel_StdHTTP(b *testing.B) {
	handler := setupStdHTTP()
	body := []byte(`{"plaintext": "Hello, this is a test message for benchmarking!", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "POST", "/encrypt", body)
		}
	})
}

func BenchmarkEncryptParallel_Echo(b *testing.B) {
	handler := setupEcho()
	body := []byte(`{"plaintext": "Hello, this is a test message for benchmarking!", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "POST", "/encrypt", body)
		}
	})
}

func BenchmarkEncryptParallel_Beego(b *testing.B) {
	handler := setupBeego()
	body := []byte(`{"plaintext": "Hello, this is a test message for benchmarking!", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "POST", "/encrypt", body)
		}
	})
}

func BenchmarkEncryptParallel_Gin(b *testing.B) {
	handler := setupGin()
	body := []byte(`{"plaintext": "Hello, this is a test message for benchmarking!", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "POST", "/encrypt", body)
		}
	})
}

// Benchmark with concurrent decrypt operations
func BenchmarkDecryptParallel_StdHTTP(b *testing.B) {
	handler := setupStdHTTP()
	ciphertext := getValidCiphertext()
	body := []byte(`{"ciphertext": "` + ciphertext + `", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "POST", "/decrypt", body)
		}
	})
}

func BenchmarkDecryptParallel_Echo(b *testing.B) {
	handler := setupEcho()
	ciphertext := getValidCiphertext()
	body := []byte(`{"ciphertext": "` + ciphertext + `", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "POST", "/decrypt", body)
		}
	})
}

func BenchmarkDecryptParallel_Beego(b *testing.B) {
	handler := setupBeego()
	ciphertext := getValidCiphertext()
	body := []byte(`{"ciphertext": "` + ciphertext + `", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "POST", "/decrypt", body)
		}
	})
}

func BenchmarkDecryptParallel_Gin(b *testing.B) {
	handler := setupGin()
	ciphertext := getValidCiphertext()
	body := []byte(`{"ciphertext": "` + ciphertext + `", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			makeRequest(b, handler, "POST", "/decrypt", body)
		}
	})
}

// Memory allocation benchmarks
func BenchmarkMemoryAlloc_StdHTTP(b *testing.B) {
	handler := setupStdHTTP()
	body := []byte(`{"plaintext": "Test message", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ReportAllocs()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/encrypt", body)
	}
}

func BenchmarkMemoryAlloc_Echo(b *testing.B) {
	handler := setupEcho()
	body := []byte(`{"plaintext": "Test message", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ReportAllocs()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/encrypt", body)
	}
}

func BenchmarkMemoryAlloc_Beego(b *testing.B) {
	handler := setupBeego()
	body := []byte(`{"plaintext": "Test message", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ReportAllocs()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/encrypt", body)
	}
}

func BenchmarkMemoryAlloc_Gin(b *testing.B) {
	handler := setupGin()
	body := []byte(`{"plaintext": "Test message", "key": "yehBmNGGlcbmjFb2Sp4GHtZ5rU9BvppB4V8jOPH9iiY="}`)
	b.ReportAllocs()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		makeRequest(b, handler, "POST", "/encrypt", body)
	}
}
