package stdhttp

import (
	"crypto/tls"
	"log"
	"net/http"
	"os"

	"go-aes-encryption/handler"
)

// Server represents the HTTP server
type Server struct {
	port     string
	mux      *http.ServeMux
	tlsMode  bool
	certFile string
	keyFile  string
}

// NewServer creates a new server instance
func NewServer() *Server {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080" // default port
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

	return &Server{
		port:     port,
		mux:      http.NewServeMux(),
		tlsMode:  tlsMode == "true",
		certFile: certFile,
		keyFile:  keyFile,
	}
}

// SetupRoutes configures all the routes
func (s *Server) SetupRoutes() {
	// Health check endpoint
	s.mux.HandleFunc("/health", handler.ChainMiddleware(
		handler.HealthHandler,
		handler.LoggingMiddleware,
		handler.CORSMiddleware,
	))

	// Encryption endpoint
	s.mux.HandleFunc("/encrypt", handler.ChainMiddleware(
		handler.EncryptHandler,
		handler.LoggingMiddleware,
		handler.CORSMiddleware,
	))

	// Decryption endpoint
	s.mux.HandleFunc("/decrypt", handler.ChainMiddleware(
		handler.DecryptHandler,
		handler.LoggingMiddleware,
		handler.CORSMiddleware,
	))

	// Key generation endpoint
	s.mux.HandleFunc("/generate-key", handler.ChainMiddleware(
		handler.GenerateKeyHandler,
		handler.LoggingMiddleware,
		handler.CORSMiddleware,
	))

	log.Println("[STDHTTP] Routes configured successfully")
}

// Start starts the HTTP/2 server with TLS or HTTP/1.1 server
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
			Handler:   s.mux,
			TLSConfig: tlsConfig,
		}

		log.Printf("[STDHTTP] Server starting with HTTP/2 (TLS) on port %s...", s.port)
		log.Printf("[STDHTTP] Health check: https://localhost:%s/health", s.port)
		log.Printf("[STDHTTP] Using TLS cert: %s", s.certFile)

		return server.ListenAndServeTLS(s.certFile, s.keyFile)
	}

	// HTTP/1.1 mode (no TLS)
	log.Printf("[STDHTTP] Server starting with HTTP/1.1 on port %s...", s.port)
	log.Printf("[STDHTTP] Health check: http://localhost:%s/health", s.port)

	return http.ListenAndServe(":"+s.port, s.mux)
}
