package main

import (
	"log"
	"os"

	beegoserver "go-aes-encryption/server/beego"
	echoserver "go-aes-encryption/server/echo"
	ginserver "go-aes-encryption/server/gin"
	stdserver "go-aes-encryption/server/stdhttp"

	"github.com/joho/godotenv"
)

type Server interface {
	Start() error
}

func main() {
	// Load environment variables from .env file
	err := godotenv.Load()
	if err != nil {
		log.Println("Warning: .env file not found, using default values")
	}

	// Get server type from environment variable (default: stdhttp)
	serverType := os.Getenv("SERVER_TYPE")
	if serverType == "" {
		serverType = "stdhttp"
	}

	var srv Server

	// Create server based on type
	switch serverType {
	case "echo":
		log.Println("Using Echo framework")
		srv = echoserver.NewServer()
	case "beego":
		log.Println("Using Beego framework")
		srv = beegoserver.NewServer()
	case "gin":
		log.Println("Using Gin framework")
		srv = ginserver.NewServer()
	case "stdhttp", "standard":
		log.Println("Using Standard library net/http")
		srv = stdserver.NewServer()
	default:
		log.Fatalf("Unknown server type: %s. Valid options: stdhttp, echo, beego, gin", serverType)
	}

	// Start the server
	log.Fatal(srv.Start())
}
