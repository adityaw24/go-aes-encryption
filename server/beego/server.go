package beego

import (
	"crypto/tls"
	"log"
	"net/http"
	"os"
	"strconv"

	"go-aes-encryption/handler"

	beego "github.com/beego/beego/v2/server/web"
)

// Server represents the Beego server
type Server struct {
	port     string
	tlsMode  bool
	certFile string
	keyFile  string
}

// NewServer creates a new Beego server instance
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

	return &Server{
		port:     port,
		tlsMode:  tlsMode == "true",
		certFile: certFile,
		keyFile:  keyFile,
	}
}

// BeegoController wraps our handlers for Beego
type BeegoController struct {
	beego.Controller
}

// HealthController handles health check
type HealthController struct {
	beego.Controller
}

func (c *HealthController) Get() {
	handler.HealthHandler(c.Ctx.ResponseWriter, c.Ctx.Request)
}

// EncryptController handles encryption
type EncryptController struct {
	beego.Controller
}

func (c *EncryptController) Post() {
	handler.EncryptHandler(c.Ctx.ResponseWriter, c.Ctx.Request)
}

// DecryptController handles decryption
type DecryptController struct {
	beego.Controller
}

func (c *DecryptController) Post() {
	handler.DecryptHandler(c.Ctx.ResponseWriter, c.Ctx.Request)
}

// GenerateKeyController handles key generation
type GenerateKeyController struct {
	beego.Controller
}

func (c *GenerateKeyController) Post() {
	handler.GenerateKeyHandler(c.Ctx.ResponseWriter, c.Ctx.Request)
}

// SetupRoutes configures all the routes
func (s *Server) SetupRoutes() {
	// Disable Beego's default logging for benchmarking
	beego.BConfig.Log.AccessLogs = false
	beego.BConfig.RunMode = "prod"

	// Register routes
	beego.Router("/health", &HealthController{})
	beego.Router("/encrypt", &EncryptController{})
	beego.Router("/decrypt", &DecryptController{})
	beego.Router("/generate-key", &GenerateKeyController{})

	log.Println("[BEEGO] Routes configured successfully")
}

// Start starts the Beego server with HTTP/2 (TLS) or HTTP/1.1
func (s *Server) Start() error {
	s.SetupRoutes()

	// Set Beego to use our port
	beego.BConfig.Listen.HTTPPort, _ = parsePort(s.port)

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

		beego.BConfig.Listen.EnableHTTPS = true
		beego.BConfig.Listen.HTTPSPort = beego.BConfig.Listen.HTTPPort
		beego.BConfig.Listen.HTTPSCertFile = s.certFile
		beego.BConfig.Listen.HTTPSKeyFile = s.keyFile

		log.Printf("[BEEGO] Server starting with HTTP/2 (TLS) on port %s...", s.port)
		log.Printf("[BEEGO] Health check: https://localhost:%s/health", s.port)
		log.Printf("[BEEGO] Using TLS cert: %s", s.certFile)

		// Create custom server with TLS config
		srv := &http.Server{
			Addr:      ":" + s.port,
			TLSConfig: tlsConfig,
		}

		beego.BeeApp.Server = srv
		beego.RunWithMiddleWares(":" + s.port)
		return nil
	}

	// HTTP/1.1 mode (no TLS)
	log.Printf("[BEEGO] Server starting with HTTP/1.1 on port %s...", s.port)
	log.Printf("[BEEGO] Health check: http://localhost:%s/health", s.port)

	beego.BConfig.Listen.EnableHTTP = true
	beego.Run(":" + s.port)
	return nil
}

// parsePort converts string port to int
func parsePort(port string) (int, error) {
	p, err := strconv.Atoi(port)
	if err != nil {
		return 8080, err
	}
	return p, nil
}
