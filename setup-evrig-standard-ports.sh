#!/bin/bash

# Setup script for evrig.test domain with standard ports (80/443)
echo "🔧 Setting up evrig.test with standard ports"
echo "============================================"

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}⚠️  Port 443 is already in use by another service.${NC}"
echo ""
echo "Here are your options:"
echo ""
echo "1️⃣  Keep using ports 8000/8443 (recommended):"
echo "   https://evrig.test:8443"
echo ""
echo "2️⃣  Use a reverse proxy (nginx/apache) to map standard ports"
echo "3️⃣  Stop the service using port 443 (not recommended)"
echo ""

# Check what's using port 443
echo "🔍 Services currently using ports 80/443:"
echo ""
sudo lsof -i :80 2>/dev/null | head -5 || echo "Port 80: Available"
echo ""
sudo lsof -i :443 2>/dev/null | head -5 || echo "Port 443: Available"
echo ""

# Option to create reverse proxy
read -p "Would you like to create a reverse proxy configuration? (y/n): " -r
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "📝 Creating nginx reverse proxy configuration..."

    # Create reverse proxy config
    cat > /tmp/evrig.test.conf << 'EOF'
server {
    listen 80;
    server_name evrig.test;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name evrig.test;

    # SSL configuration (you'll need to generate certificates)
    ssl_certificate /path/to/evrig.test.crt;
    ssl_certificate_key /path/to/evrig.test.key;

    location / {
        proxy_pass https://localhost:8443;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_ssl_verify off;
    }
}
EOF

    echo "Created reverse proxy config at /tmp/evrig.test.conf"
    echo ""
    echo "To install this configuration:"
    echo "1. Copy to nginx sites-available:"
    echo "   sudo cp /tmp/evrig.test.conf /etc/nginx/sites-available/"
    echo ""
    echo "2. Enable the site:"
    echo "   sudo ln -s /etc/nginx/sites-available/evrig.test.conf /etc/nginx/sites-enabled/"
    echo ""
    echo "3. Generate SSL certificates:"
    echo "   sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \\"
    echo "     -keyout /etc/ssl/private/evrig.test.key \\"
    echo "     -out /etc/ssl/certs/evrig.test.crt"
    echo ""
    echo "4. Update the config with correct certificate paths"
    echo "5. Test and reload nginx:"
    echo "   sudo nginx -t && sudo systemctl reload nginx"
else
    echo ""
    echo -e "${GREEN}✅ Keeping current configuration with ports 8000/8443${NC}"
    echo ""
    echo "🔗 Your evrig.test URLs:"
    echo "Frontend: https://evrig.test:8443"
    echo "Admin: https://evrig.test:8443/admin"
fi

echo ""
echo "💡 Recommendation: Use the current setup with ports. It's safer and avoids conflicts."