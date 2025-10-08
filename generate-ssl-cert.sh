#!/bin/bash

# SSL Certificate Generation Script for evrig.test
echo "🔐 Generating SSL Certificate for evrig.test"
echo "============================================"

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Create SSL directory structure
echo "📁 Creating SSL certificate directories..."
mkdir -p ssl-certs
mkdir -p ssl-config

# Check if config file exists
if [ ! -f "ssl-config/evrig.test.conf" ]; then
    echo -e "${RED}❌ SSL config file not found at ssl-config/evrig.test.conf${NC}"
    exit 1
fi

echo -e "${GREEN}✅ SSL config file found${NC}"

# Generate private key
echo "🔑 Generating private key..."
openssl genrsa -out ssl-certs/evrig.test.key 2048

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Private key generated successfully${NC}"
else
    echo -e "${RED}❌ Failed to generate private key${NC}"
    exit 1
fi

# Generate certificate signing request and certificate
echo "📜 Generating SSL certificate..."
openssl req -new -x509 -key ssl-certs/evrig.test.key \
    -out ssl-certs/evrig.test.crt \
    -days 365 \
    -config ssl-config/evrig.test.conf \
    -extensions v3_req

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ SSL certificate generated successfully${NC}"
else
    echo -e "${RED}❌ Failed to generate SSL certificate${NC}"
    exit 1
fi

# Set proper permissions
echo "🔒 Setting certificate permissions..."
chmod 600 ssl-certs/evrig.test.key
chmod 644 ssl-certs/evrig.test.crt

# Display certificate information
echo ""
echo "📋 Certificate Information:"
echo "=========================="
openssl x509 -in ssl-certs/evrig.test.crt -text -noout | grep -A 1 "Subject:"
openssl x509 -in ssl-certs/evrig.test.crt -text -noout | grep -A 3 "Subject Alternative Name"
openssl x509 -in ssl-certs/evrig.test.crt -text -noout | grep "Not After"

echo ""
echo "📂 Certificate files created:"
echo "Private Key: $(pwd)/ssl-certs/evrig.test.key"
echo "Certificate: $(pwd)/ssl-certs/evrig.test.crt"

echo ""
echo -e "${GREEN}🎉 SSL certificate generation completed!${NC}"
echo ""
echo "Next steps:"
echo "1. Copy certificates to Docker volume:"
echo "   docker cp ssl-certs/evrig.test.crt cb-magento-app-1:/etc/nginx/certs/"
echo "   docker cp ssl-certs/evrig.test.key cb-magento-app-1:/etc/nginx/certs/"
echo ""
echo "2. Update nginx configuration to use new certificates"
echo "3. Restart nginx container"
echo ""
echo -e "${YELLOW}💡 Note: This is a self-signed certificate. Browsers will show a security warning initially.${NC}"