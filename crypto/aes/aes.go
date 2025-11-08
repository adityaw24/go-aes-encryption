package aes

import (
	"bytes"
	"crypto/aes"
	"crypto/cipher"
	"crypto/rand"
	"encoding/base64"
	"errors"
	"io"
)

// GenerateRandomKeyAES generates a random key of specified length and returns it as base64 encoded string
func GenerateRandomKeyAES(keyLength int) (string, error) {
	key := make([]byte, keyLength)
	_, err := rand.Read(key)
	if err != nil {
		return "", err
	}
	return base64.StdEncoding.EncodeToString(key), nil
}

// GenerateRandomKeyAESByte generates a random key of specified length and returns it as byte array
func GenerateRandomKeyAESByte(keyLength int) ([]byte, error) {
	return GenerateKey(keyLength)
}

// GenerateKey generates a random key of specified length
func GenerateKey(keyLength int) ([]byte, error) {
	key := make([]byte, keyLength)
	_, err := rand.Read(key)
	if err != nil {
		return nil, err
	}
	return key, nil
}

// pkcs7Padding applies PKCS7 padding to data
func pkcs7Padding(data []byte, blockSize int) []byte {
	padding := blockSize - len(data)%blockSize
	padText := bytes.Repeat([]byte{byte(padding)}, padding)
	return append(data, padText...)
}

// pkcs7Unpadding removes PKCS7 padding from data
func pkcs7Unpadding(data []byte) ([]byte, error) {
	length := len(data)
	if length == 0 {
		return nil, errors.New("data length is zero")
	}
	padding := int(data[length-1])
	if padding > length {
		return nil, errors.New("invalid padding")
	}
	return data[:length-padding], nil
}

// EncryptAES encrypts plaintext using AES-CBC with the provided key (base64 encoded)
// Returns base64 encoded ciphertext with IV prepended
func EncryptAES(plaintext string, key string) (string, error) {
	// Decode base64 key
	pKey, err := base64.StdEncoding.DecodeString(key)
	if err != nil {
		return "", err
	}

	// Create AES cipher block
	block, err := aes.NewCipher(pKey)
	if err != nil {
		return "", err
	}

	// Create a random IV (Initialization Vector)
	iv := make([]byte, aes.BlockSize)
	if _, err := rand.Read(iv); err != nil {
		return "", err
	}

	// Pad the plaintext to be multiple of AES block size (PKCS7 padding)
	paddedText := pkcs7Padding([]byte(plaintext), aes.BlockSize)

	// Create the cipher
	stream := cipher.NewCBCEncrypter(block, iv)

	// Encrypt the data
	ciphertext := make([]byte, len(paddedText))
	stream.CryptBlocks(ciphertext, paddedText)

	// Concatenate the IV and ciphertext, and return as base64 string
	ciphertextWithIV := append(iv, ciphertext...)
	return base64.StdEncoding.EncodeToString(ciphertextWithIV), nil
}

// DecryptAES decrypts ciphertext using AES-CBC with the provided key (base64 encoded)
// Expects base64 encoded ciphertext with IV prepended
func DecryptAES(ciphertext string, key string) (string, error) {
	// Decode the base64 encoded key
	pkey, err := base64.StdEncoding.DecodeString(key)
	if err != nil {
		return "", err
	}

	// Decode the base64 encoded ciphertext
	ciphertextWithIV, err := base64.StdEncoding.DecodeString(ciphertext)
	if err != nil {
		return "", err
	}

	// Create AES cipher block
	block, err := aes.NewCipher(pkey)
	if err != nil {
		return "", err
	}

	// Extract the IV (first AES.BlockSize bytes)
	if len(ciphertextWithIV) < aes.BlockSize {
		return "", errors.New("ciphertext too short")
	}
	iv := ciphertextWithIV[:aes.BlockSize]

	// Extract the actual ciphertext (remaining bytes)
	ciphertextWithoutIV := ciphertextWithIV[aes.BlockSize:]

	// Create the cipher
	stream := cipher.NewCBCDecrypter(block, iv)

	// Decrypt the data
	plaintext := make([]byte, len(ciphertextWithoutIV))
	stream.CryptBlocks(plaintext, ciphertextWithoutIV)

	// Remove padding
	plaintext, err = pkcs7Unpadding(plaintext)
	if err != nil {
		return "", err
	}

	return string(plaintext), nil
}

// EncryptAESByte encrypts plaintext bytes using AES-CBC with the provided key
// Returns ciphertext with IV prepended
func EncryptAESByte(plaintext []byte, key []byte) ([]byte, error) {
	// Create AES cipher block
	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, err
	}

	// Create a random IV (Initialization Vector)
	iv := make([]byte, aes.BlockSize)
	if _, err := rand.Read(iv); err != nil {
		return nil, err
	}

	// Pad the plaintext to be multiple of AES block size (PKCS7 padding)
	paddedText := pkcs7Padding(plaintext, aes.BlockSize)

	// Create the cipher
	stream := cipher.NewCBCEncrypter(block, iv)

	// Encrypt the data
	ciphertext := make([]byte, len(paddedText))
	stream.CryptBlocks(ciphertext, paddedText)

	// Concatenate the IV and ciphertext
	ciphertextWithIV := append(iv, ciphertext...)
	return ciphertextWithIV, nil
}

// DecryptAESByte decrypts ciphertext bytes using AES-CBC with the provided key
// Expects ciphertext with IV prepended
func DecryptAESByte(ciphertext []byte, key []byte) ([]byte, error) {
	// Create AES cipher block
	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, err
	}

	// Extract the IV (first AES.BlockSize bytes)
	if len(ciphertext) < aes.BlockSize {
		return nil, errors.New("ciphertext too short")
	}
	iv := ciphertext[:aes.BlockSize]

	// Extract the actual ciphertext (remaining bytes)
	ciphertextWithoutIV := ciphertext[aes.BlockSize:]

	// Create the cipher
	stream := cipher.NewCBCDecrypter(block, iv)

	// Decrypt the data
	plaintext := make([]byte, len(ciphertextWithoutIV))
	stream.CryptBlocks(plaintext, ciphertextWithoutIV)

	// Remove padding
	plaintext, err = pkcs7Unpadding(plaintext)
	if err != nil {
		return nil, err
	}

	return plaintext, nil
}

// EncryptGCM encrypts plaintext using AES-GCM mode
// Returns ciphertext with nonce prepended
func EncryptGCM(key, plaintext []byte) ([]byte, error) {
	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, err
	}

	aesGCM, err := cipher.NewGCM(block)
	if err != nil {
		return nil, err
	}

	nonce := make([]byte, aesGCM.NonceSize())
	if _, err = io.ReadFull(rand.Reader, nonce); err != nil {
		return nil, err
	}

	ciphertext := aesGCM.Seal(nonce, nonce, plaintext, nil)
	return ciphertext, nil
}

// DecryptGCM decrypts AES-GCM encrypted data
// Expects ciphertext with nonce prepended
func DecryptGCM(key, ciphertext []byte) ([]byte, error) {
	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, err
	}

	aesGCM, err := cipher.NewGCM(block)
	if err != nil {
		return nil, err
	}

	nonceSize := aesGCM.NonceSize()
	if len(ciphertext) < nonceSize {
		return nil, errors.New("invalid ciphertext")
	}

	nonce, encrypted := ciphertext[:nonceSize], ciphertext[nonceSize:]
	plaintext, err := aesGCM.Open(nil, nonce, encrypted, nil)
	if err != nil {
		return nil, err
	}

	return plaintext, nil
}
