package handler

import (
	"encoding/json"
	"net/http"
	"os"

	"go-aes-encryption/crypto/aes"
)

// EncryptRequest represents the request body for encryption
type EncryptRequest struct {
	Plaintext string `json:"plaintext"`
	Key       string `json:"key,omitempty"` // Optional, uses env key if not provided
}

// EncryptResponse represents the response for encryption
type EncryptResponse struct {
	Ciphertext string `json:"ciphertext"`
	Success    bool   `json:"success"`
	Message    string `json:"message,omitempty"`
}

// DecryptRequest represents the request body for decryption
type DecryptRequest struct {
	Ciphertext string `json:"ciphertext"`
	Key        string `json:"key,omitempty"` // Optional, uses env key if not provided
}

// DecryptResponse represents the response for decryption
type DecryptResponse struct {
	Plaintext string `json:"plaintext"`
	Success   bool   `json:"success"`
	Message   string `json:"message,omitempty"`
}

// GenerateKeyRequest represents the request body for key generation
type GenerateKeyRequest struct {
	KeyLength int `json:"key_length"` // 16, 24, or 32 for AES-128, AES-192, or AES-256
}

// GenerateKeyResponse represents the response for key generation
type GenerateKeyResponse struct {
	Key     string `json:"key"`
	Success bool   `json:"success"`
	Message string `json:"message,omitempty"`
}

// ErrorResponse represents an error response
type ErrorResponse struct {
	Success bool   `json:"success"`
	Error   string `json:"error"`
}

// EncryptHandler handles encryption requests
func EncryptHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		respondWithError(w, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}

	var req EncryptRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		respondWithError(w, http.StatusBadRequest, "Invalid request body")
		return
	}

	if req.Plaintext == "" {
		respondWithError(w, http.StatusBadRequest, "Plaintext is required")
		return
	}

	// Use provided key or get from environment
	key := req.Key
	if key == "" {
		key = os.Getenv("AES_KEY")
		if key == "" {
			respondWithError(w, http.StatusInternalServerError, "AES_KEY not configured")
			return
		}
	}

	// Encrypt the plaintext
	ciphertext, err := aes.EncryptAES(req.Plaintext, key)
	if err != nil {
		respondWithError(w, http.StatusInternalServerError, "Encryption failed: "+err.Error())
		return
	}

	response := EncryptResponse{
		Ciphertext: ciphertext,
		Success:    true,
		Message:    "Encryption successful",
	}

	respondWithJSON(w, http.StatusOK, response)
}

// DecryptHandler handles decryption requests
func DecryptHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		respondWithError(w, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}

	var req DecryptRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		respondWithError(w, http.StatusBadRequest, "Invalid request body")
		return
	}

	if req.Ciphertext == "" {
		respondWithError(w, http.StatusBadRequest, "Ciphertext is required")
		return
	}

	// Use provided key or get from environment
	key := req.Key
	if key == "" {
		key = os.Getenv("AES_KEY")
		if key == "" {
			respondWithError(w, http.StatusInternalServerError, "AES_KEY not configured")
			return
		}
	}

	// Decrypt the ciphertext
	plaintext, err := aes.DecryptAES(req.Ciphertext, key)
	if err != nil {
		respondWithError(w, http.StatusInternalServerError, "Decryption failed: "+err.Error())
		return
	}

	response := DecryptResponse{
		Plaintext: plaintext,
		Success:   true,
		Message:   "Decryption successful",
	}

	respondWithJSON(w, http.StatusOK, response)
}

// GenerateKeyHandler handles key generation requests
func GenerateKeyHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		respondWithError(w, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}

	var req GenerateKeyRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		respondWithError(w, http.StatusBadRequest, "Invalid request body")
		return
	}

	// Validate key length
	if req.KeyLength != 16 && req.KeyLength != 24 && req.KeyLength != 32 {
		respondWithError(w, http.StatusBadRequest, "Key length must be 16, 24, or 32 bytes")
		return
	}

	// Generate key
	key, err := aes.GenerateRandomKeyAES(req.KeyLength)
	if err != nil {
		respondWithError(w, http.StatusInternalServerError, "Key generation failed: "+err.Error())
		return
	}

	response := GenerateKeyResponse{
		Key:     key,
		Success: true,
		Message: "Key generated successfully",
	}

	respondWithJSON(w, http.StatusOK, response)
}

// HealthHandler handles health check requests
func HealthHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		respondWithError(w, http.StatusMethodNotAllowed, "Method not allowed")
		return
	}

	response := map[string]interface{}{
		"status":  "healthy",
		"service": "AES Encryption Service",
		"version": "1.0.0",
	}

	respondWithJSON(w, http.StatusOK, response)
}

// Helper function to respond with JSON
func respondWithJSON(w http.ResponseWriter, status int, payload interface{}) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(payload)
}

// Helper function to respond with error
func respondWithError(w http.ResponseWriter, status int, message string) {
	respondWithJSON(w, status, ErrorResponse{
		Success: false,
		Error:   message,
	})
}
