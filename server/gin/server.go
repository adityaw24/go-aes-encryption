package gin

import (
	"crypto/tls"
	"log"
	"net/http"
	"os"

	"go-aes-encryption/handler"

	"github.com/gin-gonic/gin"
)

// Server represents the Gin server
type Server struct {
	port     string
	router   *gin.Engine
	tlsMode  bool
	certFile string
	keyFile  string
}

// NewServer creates a new Gin server instance
func NewServer() *Server {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	// Check if TLS mode is enabled
	tlsMode := os.Getenv("TLS_ENABLED")
	certFile := os.Getenv("TLS_CERT_FILE")
	keyFile := os.Getenv("TLS_KEY_FILE")

	// Set defaults for TLS files if TLS is enabled
	if tlsMode == "true" {
		if certFile == "" {
			certFile = "certs/server.crt"
		}
		if keyFile == "" {
			keyFile = "certs/server.key"
		}
	}

	// Set Gin mode
	gin.SetMode(gin.ReleaseMode)

	r := gin.New()
	// Use only Recovery middleware for benchmarking
	r.Use(gin.Recovery())

	return &Server{
		port:     port,
		router:   r,
		tlsMode:  tlsMode == "true",
		certFile: certFile,
		keyFile:  keyFile,
	}
}

// WrapHandler wraps our http.HandlerFunc to work with Gin
func WrapHandler(h http.HandlerFunc) gin.HandlerFunc {
	return func(c *gin.Context) {
		h(c.Writer, c.Request)
	}
}

// SetupRoutes configures all the routes
func (s *Server) SetupRoutes() {
	// Routes - wrapping our existing handlers for Gin
	s.router.GET("/health", WrapHandler(handler.HealthHandler))
	s.router.POST("/encrypt", WrapHandler(handler.EncryptHandler))
	s.router.POST("/decrypt", WrapHandler(handler.DecryptHandler))
	s.router.POST("/generate-key", WrapHandler(handler.GenerateKeyHandler))

	log.Println("[GIN] Routes configured successfully")
}

// Start starts the Gin server with HTTP/2 (TLS) or HTTP/1.1
func (s *Server) Start() error {
	s.SetupRoutes()

	if s.tlsMode {
		// Configure TLS for HTTP/2
		tlsConfig := &tls.Config{
			MinVersion:               tls.VersionTLS12,
			CurvePreferences:         []tls.CurveID{tls.CurveP521, tls.CurveP384, tls.CurveP256},
			PreferServerCipherSuites: true,
			CipherSuites: []uint16{
				tls.TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384,
				tls.TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,
				tls.TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305,
				tls.TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,
				tls.TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,
				tls.TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305,
			},
		}

		server := &http.Server{
			Addr:      ":" + s.port,
			Handler:   s.router,
			TLSConfig: tlsConfig,
		}

		log.Printf("[GIN] Server starting with HTTP/2 (TLS) on port %s...", s.port)
		log.Printf("[GIN] Health check: https://localhost:%s/health", s.port)
		log.Printf("[GIN] Using TLS cert: %s", s.certFile)

		return server.ListenAndServeTLS(s.certFile, s.keyFile)
	}

	// HTTP/1.1 mode (no TLS)
	log.Printf("[GIN] Server starting with HTTP/1.1 on port %s...", s.port)
	log.Printf("[GIN] Health check: http://localhost:%s/health", s.port)

	return s.router.Run(":" + s.port)
}
