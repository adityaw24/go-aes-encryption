package echo

import (
	"crypto/tls"
	"log"
	"net/http"
	"os"

	"go-aes-encryption/handler"

	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"
)

// Server represents the Echo server
type Server struct {
	port     string
	echo     *echo.Echo
	tlsMode  bool
	certFile string
	keyFile  string
}

// NewServer creates a new Echo server instance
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

	e := echo.New()
	e.HideBanner = true

	return &Server{
		port:     port,
		echo:     e,
		tlsMode:  tlsMode == "true",
		certFile: certFile,
		keyFile:  keyFile,
	}
}

// SetupRoutes configures all the routes
func (s *Server) SetupRoutes() {
	// Middleware
	s.echo.Use(middleware.Logger())
	s.echo.Use(middleware.Recover())
	s.echo.Use(middleware.CORS())

	// Routes - wrapping our existing handlers for Echo
	s.echo.GET("/health", WrapHandler(handler.HealthHandler))
	s.echo.POST("/encrypt", WrapHandler(handler.EncryptHandler))
	s.echo.POST("/decrypt", WrapHandler(handler.DecryptHandler))
	s.echo.POST("/generate-key", WrapHandler(handler.GenerateKeyHandler))

	log.Println("[ECHO] Routes configured successfully")
}

// WrapHandler wraps our http.HandlerFunc to work with Echo
func WrapHandler(h http.HandlerFunc) echo.HandlerFunc {
	return func(c echo.Context) error {
		h(c.Response().Writer, c.Request())
		return nil
	}
}

// Start starts the Echo server with HTTP/2 (TLS) or HTTP/1.1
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

		s.echo.TLSServer.TLSConfig = tlsConfig

		log.Printf("[ECHO] Server starting with HTTP/2 (TLS) on port %s...", s.port)
		log.Printf("[ECHO] Health check: https://localhost:%s/health", s.port)
		log.Printf("[ECHO] Using TLS cert: %s", s.certFile)

		return s.echo.StartTLS(":"+s.port, s.certFile, s.keyFile)
	}

	// HTTP/1.1 mode (no TLS)
	log.Printf("[ECHO] Server starting with HTTP/1.1 on port %s...", s.port)
	log.Printf("[ECHO] Health check: http://localhost:%s/health", s.port)

	return s.echo.Start(":" + s.port)
}
