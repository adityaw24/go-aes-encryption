# Go AES Encryption Service

A simple and secure AES encryption REST API service for Go, supporting both CBC and GCM modes. This package is based on the reference implementation from takakrypt-crypto-services.

## Features

- **HTTP/2 Support** with TLS for improved performance and security
- REST API endpoints for encryption/decryption operations
- AES-128, AES-192, and AES-256 encryption support
- CBC (Cipher Block Chaining) mode with PKCS7 padding
- GCM (Galois/Counter Mode) for authenticated encryption
- Support for both string and byte array encryption
- Random key generation via API
- Base64 encoding for easy storage and transmission
- Environment variable support for key management
- HTTP middleware for logging and CORS
- Standard library only (no external web frameworks)
- Configurable HTTP/1.1 or HTTP/2 mode

## Installation

```bash
# Clone or create the project
cd go-aes-encryption

# Download dependencies
go mod download
```

## Quick Start

### Option 1: HTTP/2 with TLS (Recommended)

1. Download dependencies:

```bash
go mod download
```

2. Generate self-signed certificates for development:

```bash
./scripts/generate-certs.sh
```

3. Configure `.env` file:

```bash
PORT=5050
TLS_ENABLED=true
TLS_CERT_FILE=certs/server.crt
TLS_KEY_FILE=certs/server.key
AES_KEY=YourBase64EncodedKeyHere1234567890ABCDEFGHIJKLMNOP=
```

4. Start the server:

```bash
go run main.go
```

The server will start with HTTP/2 on `https://localhost:5050`

### Option 2: HTTP/1.1 without TLS

1. Download dependencies:

```bash
go mod download
```

2. Configure `.env` file:

```bash
PORT=8080
TLS_ENABLED=false
AES_KEY=YourBase64EncodedKeyHere1234567890ABCDEFGHIJKLMNOP=
```

3. Start the server:

```bash
go run main.go
```

The server will start with HTTP/1.1 on `http://localhost:8080`

## REST API Endpoints

### 1. Health Check

Check if the service is running.

**Endpoint:** `GET /health`

**Response:**
```json
{
  "status": "healthy",
  "service": "AES Encryption Service",
  "version": "1.0.0"
}
```

**Example:**
```bash
curl http://localhost:8080/health
```

### 2. Encrypt Data

Encrypt plaintext using AES encryption.

**Endpoint:** `POST /encrypt`

**Request Body:**
```json
{
  "plaintext": "Your secret message here",
  "key": "optional-base64-encoded-key"
}
```

Note: If `key` is not provided, it will use the `AES_KEY` from environment variables.

**Response:**
```json
{
  "ciphertext": "base64-encoded-encrypted-data",
  "success": true,
  "message": "Encryption successful"
}
```

**Example:**
```bash
curl -X POST http://localhost:8080/encrypt \
  -H "Content-Type: application/json" \
  -d '{"plaintext": "Hello, World!"}'
```

### 3. Decrypt Data

Decrypt ciphertext using AES decryption.

**Endpoint:** `POST /decrypt`

**Request Body:**
```json
{
  "ciphertext": "base64-encoded-encrypted-data",
  "key": "optional-base64-encoded-key"
}
```

Note: If `key` is not provided, it will use the `AES_KEY` from environment variables.

**Response:**
```json
{
  "plaintext": "Your decrypted message",
  "success": true,
  "message": "Decryption successful"
}
```

**Example:**
```bash
curl -X POST http://localhost:8080/decrypt \
  -H "Content-Type: application/json" \
  -d '{"ciphertext": "your-encrypted-data-here"}'
```

### 4. Generate Encryption Key

Generate a new random AES encryption key.

**Endpoint:** `POST /generate-key`

**Request Body:**
```json
{
  "key_length": 32
}
```

Note: Valid key lengths are:
- `16` for AES-128 (128-bit)
- `24` for AES-192 (192-bit)
- `32` for AES-256 (256-bit, recommended)

**Response:**
```json
{
  "key": "base64-encoded-generated-key",
  "success": true,
  "message": "Key generated successfully"
}
```

**Example:**
```bash
curl -X POST http://localhost:8080/generate-key \
  -H "Content-Type: application/json" \
  -d '{"key_length": 32}'
```

### Error Response Format

All endpoints return errors in the following format:

```json
{
  "success": false,
  "error": "Error message description"
}
```

## Programmatic Usage

### Basic String Encryption (CBC Mode)

```go
package main

import (
    "fmt"
    "log"
    "go-aes-encryption/crypto/aes"
)

func main() {
    // Generate a 32-byte (256-bit) key for AES-256
    key, err := aes.GenerateRandomKeyAES(32)
    if err != nil {
        log.Fatal(err)
    }

    // Encrypt
    plaintext := "Secret message"
    encrypted, err := aes.EncryptAES(plaintext, key)
    if err != nil {
        log.Fatal(err)
    }
    fmt.Println("Encrypted:", encrypted)

    // Decrypt
    decrypted, err := aes.DecryptAES(encrypted, key)
    if err != nil {
        log.Fatal(err)
    }
    fmt.Println("Decrypted:", decrypted)
}
```

### Byte Array Encryption (CBC Mode)

```go
// Generate key bytes
keyBytes, _ := aes.GenerateRandomKeyAESByte(32)

// Encrypt bytes
plainBytes := []byte("Secret data")
encrypted, err := aes.EncryptAESByte(plainBytes, keyBytes)
if err != nil {
    log.Fatal(err)
}

// Decrypt bytes
decrypted, err := aes.DecryptAESByte(encrypted, keyBytes)
if err != nil {
    log.Fatal(err)
}
```

### GCM Mode (Authenticated Encryption)

```go
// Generate key
keyBytes, _ := aes.GenerateKey(32)

// Encrypt with GCM
plaintext := []byte("Authenticated message")
encrypted, err := aes.EncryptGCM(keyBytes, plaintext)
if err != nil {
    log.Fatal(err)
}

// Decrypt with GCM
decrypted, err := aes.DecryptGCM(keyBytes, encrypted)
if err != nil {
    log.Fatal(err)
}
```

## API Reference

### Key Generation

- `GenerateRandomKeyAES(keyLength int) (string, error)` - Generates a base64 encoded key
- `GenerateRandomKeyAESByte(keyLength int) ([]byte, error)` - Generates a key as byte array
- `GenerateKey(keyLength int) ([]byte, error)` - Generates a key as byte array

**Key lengths:**
- 16 bytes (128-bit) for AES-128
- 24 bytes (192-bit) for AES-192
- 32 bytes (256-bit) for AES-256

### CBC Mode Encryption

- `EncryptAES(plaintext string, key string) (string, error)` - Encrypts string with base64 key
- `DecryptAES(ciphertext string, key string) (string, error)` - Decrypts string with base64 key
- `EncryptAESByte(plaintext []byte, key []byte) ([]byte, error)` - Encrypts bytes
- `DecryptAESByte(ciphertext []byte, key []byte) ([]byte, error)` - Decrypts bytes

### GCM Mode Encryption

- `EncryptGCM(key, plaintext []byte) ([]byte, error)` - Encrypts with GCM mode
- `DecryptGCM(key, ciphertext []byte) ([]byte, error)` - Decrypts with GCM mode

## Security Notes

1. **Key Storage**: Always store encryption keys in environment variables or secure key management systems. Never commit keys to version control.

2. **Key Length**: Use 256-bit keys (32 bytes) for maximum security (AES-256).

3. **CBC vs GCM**:
   - CBC mode requires PKCS7 padding and separate authentication
   - GCM mode provides authenticated encryption (recommended for new applications)

4. **IV/Nonce**: Each encryption automatically generates a random IV (CBC) or nonce (GCM) to ensure unique ciphertexts.

## Running the Server

```bash
# Install dependencies
go mod download

# Run the server
go run main.go
```

The server will start and display:
```
Server starting on port 8080...
Health check: http://localhost:8080/health
Encrypt endpoint: http://localhost:8080/encrypt
Decrypt endpoint: http://localhost:8080/decrypt
Generate key endpoint: http://localhost:8080/generate-key
```

## Project Structure

```
go-aes-encryption/
├── crypto/
│   └── aes/
│       └── aes.go              # AES encryption implementation
├── handler/
│   ├── aes_handler.go          # HTTP request handlers
│   └── middleware.go           # Logging and CORS middleware
├── server/
│   └── server.go               # HTTP/HTTP2 server setup and routes
├── scripts/
│   └── generate-certs.sh       # Generate self-signed TLS certificates
├── examples/
│   └── test-api.sh             # API testing script
├── certs/                       # TLS certificates (not in git)
│   ├── server.crt              # TLS certificate
│   └── server.key              # TLS private key
├── main.go                      # Application entry point
├── go.mod                       # Go module definition
├── go.sum                       # Go module checksums
├── .env                         # Environment variables (not in git)
├── .gitignore                   # Git ignore rules
└── README.md                    # This file
```

## Environment Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `PORT` | HTTP server port | `8080` | No |
| `TLS_ENABLED` | Enable HTTPS/HTTP2 (`true`) or HTTP/1.1 (`false`) | `false` | No |
| `TLS_CERT_FILE` | Path to TLS certificate file | `certs/server.crt` | If TLS enabled |
| `TLS_KEY_FILE` | Path to TLS private key file | `certs/server.key` | If TLS enabled |
| `AES_KEY` | Default AES encryption key (base64) | - | Yes* |

*Required if you want to encrypt/decrypt without providing a key in the request.

## HTTP/2 Support

This service supports HTTP/2 when TLS is enabled. HTTP/2 provides:

- **Multiplexing**: Multiple requests over a single connection
- **Header compression**: Reduced bandwidth usage
- **Server push**: Faster resource loading (if needed)
- **Binary protocol**: More efficient than HTTP/1.1 text protocol

### Testing HTTP/2

To verify HTTP/2 is working:

```bash
# Check protocol version
curl -I --http2 -k https://localhost:5050/health

# You should see: HTTP/2 200
```

### Generate Production Certificates

For production, use certificates from a trusted Certificate Authority (CA) like Let's Encrypt:

```bash
# Example using certbot (Let's Encrypt)
certbot certonly --standalone -d yourdomain.com

# Then update .env:
TLS_CERT_FILE=/etc/letsencrypt/live/yourdomain.com/fullchain.pem
TLS_KEY_FILE=/etc/letsencrypt/live/yourdomain.com/privkey.pem
```
