#!/bin/bash

# Script to generate self-signed certificates for development
# These certificates are for HTTPS/HTTP2 testing only

echo "=========================================="
echo "Generating Self-Signed Certificates"
echo "=========================================="
echo ""

# Create certs directory if it doesn't exist
mkdir -p certs

# Generate private key
echo "1. Generating private key..."
openssl genrsa -out certs/server.key 2048
echo "   ✓ Private key generated: certs/server.key"
echo ""

# Generate certificate signing request (CSR)
echo "2. Generating certificate signing request..."
openssl req -new -key certs/server.key -out certs/server.csr \
  -subj "/C=ID/ST=Jakarta/L=Jakarta/O=Development/OU=IT/CN=localhost"
echo "   ✓ CSR generated: certs/server.csr"
echo ""

# Generate self-signed certificate (valid for 365 days)
echo "3. Generating self-signed certificate..."
openssl x509 -req -days 365 -in certs/server.csr \
  -signkey certs/server.key -out certs/server.crt \
  -extfile <(printf "subjectAltName=DNS:localhost,IP:127.0.0.1")
echo "   ✓ Certificate generated: certs/server.crt"
echo ""

# Clean up CSR file
rm certs/server.csr
echo "   ✓ Cleaned up temporary files"
echo ""

# Set appropriate permissions
chmod 600 certs/server.key
chmod 644 certs/server.crt

echo "=========================================="
echo "Certificates generated successfully!"
echo "=========================================="
echo ""
echo "Files created:"
echo "  - certs/server.key (Private Key)"
echo "  - certs/server.crt (Certificate)"
echo ""
echo "Note: These are self-signed certificates for development only."
echo "For production, use certificates from a trusted CA."
echo ""
