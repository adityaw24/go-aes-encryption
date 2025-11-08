package chi

import (
	"crypto/tls"
	"log"
	"net/http"
	"os"

	"go-aes-encryption/handler"

	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"
	"github.com/go-chi/cors"
)

// Server represents the Chi server
type Server struct {
	port     string
	router   *chi.Mux
	tlsMode  bool
	certFile string
	keyFile  string
}

// NewServer creates a new Chi server instance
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

	r := chi.NewRouter()

	return &Server{
		port:     port,
		router:   r,
		tlsMode:  tlsMode == "true",
		certFile: certFile,
		keyFile:  keyFile,
	}
}

// SetupRoutes configures all the routes
func (s *Server) SetupRoutes() {
	// Middleware
	s.router.Use(middleware.Logger)
	s.router.Use(middleware.Recoverer)
	s.router.Use(cors.Handler(cors.Options{
		AllowedOrigins:   []string{"*"},
		AllowedMethods:   []string{"GET", "POST", "OPTIONS"},
		AllowedHeaders:   []string{"Accept", "Authorization", "Content-Type"},
		ExposedHeaders:   []string{"Link"},
		AllowCredentials: false,
		MaxAge:           300,
	}))

	// Routes
	s.router.Get("/health", handler.HealthHandler)
	s.router.Post("/encrypt", handler.EncryptHandler)
	s.router.Post("/decrypt", handler.DecryptHandler)
	s.router.Post("/generate-key", handler.GenerateKeyHandler)

	log.Println("[CHI] Routes configured successfully")
}

// Start starts the Chi server with HTTP/2 (TLS) or HTTP/1.1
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

		log.Printf("[CHI] Server starting with HTTP/2 (TLS) on port %s...", s.port)
		log.Printf("[CHI] Health check: https://localhost:%s/health", s.port)
		log.Printf("[CHI] Using TLS cert: %s", s.certFile)

		return server.ListenAndServeTLS(s.certFile, s.keyFile)
	}

	// HTTP/1.1 mode (no TLS)
	log.Printf("[CHI] Server starting with HTTP/1.1 on port %s...", s.port)
	log.Printf("[CHI] Health check: http://localhost:%s/health", s.port)

	return http.ListenAndServe(":"+s.port, s.router)
}
