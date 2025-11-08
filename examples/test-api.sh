#!/bin/bash

# AES Encryption Service - API Testing Script
# This script demonstrates how to use the AES encryption API endpoints

# Configuration - change based on your setup
PROTOCOL="${PROTOCOL:-https}"  # https or http
HOST="${HOST:-localhost}"
PORT="${PORT:-5050}"
BASE_URL="$PROTOCOL://$HOST:$PORT"

# Curl options for HTTPS (self-signed cert)
if [ "$PROTOCOL" = "https" ]; then
  CURL_OPTS="--http2 -k"  # -k to accept self-signed certs, --http2 to force HTTP/2
else
  CURL_OPTS=""
fi

echo "=========================================="
echo "AES Encryption Service - API Test"
echo "=========================================="
echo "Testing: $BASE_URL"
echo "Protocol: $PROTOCOL"
if [ "$PROTOCOL" = "https" ]; then
  echo "HTTP/2: Enabled"
fi
echo ""

# Test 1: Health Check
echo "1. Testing Health Check..."
curl -s $CURL_OPTS $BASE_URL/health | jq .
echo ""
echo ""

# Test 2: Generate Key
echo "2. Generating a new AES-256 key..."
KEY_RESPONSE=$(curl -s $CURL_OPTS -X POST $BASE_URL/generate-key \
  -H "Content-Type: application/json" \
  -d '{"key_length": 32}')
echo $KEY_RESPONSE | jq .
GENERATED_KEY=$(echo $KEY_RESPONSE | jq -r '.key')
echo ""
echo ""

# Test 3: Encrypt with generated key
echo "3. Encrypting a message with the generated key..."
PLAINTEXT="Hello, this is a secret message!"
ENCRYPT_RESPONSE=$(curl -s $CURL_OPTS -X POST $BASE_URL/encrypt \
  -H "Content-Type: application/json" \
  -d "{\"plaintext\": \"$PLAINTEXT\", \"key\": \"$GENERATED_KEY\"}")
echo $ENCRYPT_RESPONSE | jq .
CIPHERTEXT=$(echo $ENCRYPT_RESPONSE | jq -r '.ciphertext')
echo ""
echo ""

# Test 4: Decrypt with generated key
echo "4. Decrypting the message with the same key..."
DECRYPT_RESPONSE=$(curl -s $CURL_OPTS -X POST $BASE_URL/decrypt \
  -H "Content-Type: application/json" \
  -d "{\"ciphertext\": \"$CIPHERTEXT\", \"key\": \"$GENERATED_KEY\"}")
echo $DECRYPT_RESPONSE | jq .
echo ""
echo ""

# Test 5: Encrypt with env key (if configured)
echo "5. Encrypting with environment key..."
ENV_ENCRYPT_RESPONSE=$(curl -s $CURL_OPTS -X POST $BASE_URL/encrypt \
  -H "Content-Type: application/json" \
  -d '{"plaintext": "Message encrypted with env key"}')
echo $ENV_ENCRYPT_RESPONSE | jq .
echo ""
echo ""

# Test 6: Verify HTTP/2 (if HTTPS)
if [ "$PROTOCOL" = "https" ]; then
  echo "6. Verifying HTTP/2 connection..."
  curl -I $CURL_OPTS $BASE_URL/health 2>&1 | grep -i "HTTP/2"
  echo ""
  echo ""
fi

echo "=========================================="
echo "Testing complete!"
echo "=========================================="
echo ""
echo "Usage:"
echo "  Default (HTTPS):  ./test-api.sh"
echo "  HTTP/1.1:         PROTOCOL=http PORT=8080 ./test-api.sh"
echo "  Custom:           PROTOCOL=https HOST=example.com PORT=443 ./test-api.sh"
