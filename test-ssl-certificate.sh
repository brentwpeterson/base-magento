#!/bin/bash

# SSL Certificate Test Script for evrig.test
echo "🔐 Testing SSL Certificate for evrig.test"
echo "========================================="

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Test certificate connection
echo "🌐 Testing SSL connection..."
if openssl s_client -connect evrig.test:8443 -servername evrig.test < /dev/null >/dev/null 2>&1; then
    echo -e "${GREEN}✅ SSL connection successful${NC}"
else
    echo -e "${RED}❌ SSL connection failed${NC}"
    exit 1
fi

# Get certificate details
echo ""
echo "📋 Certificate Details:"
echo "======================"
CERT_INFO=$(openssl s_client -connect evrig.test:8443 -servername evrig.test -showcerts < /dev/null 2>/dev/null | openssl x509 -text -noout)

# Subject
echo -n "Subject: "
echo "$CERT_INFO" | grep "Subject:" | head -1 | sed 's/.*Subject: //'

# Subject Alternative Names
echo -n "SAN: "
echo "$CERT_INFO" | grep -A 1 "Subject Alternative Name" | tail -1 | sed 's/.*DNS://' | sed 's/, DNS:/, /g' | sed 's/, IP Address:/, IP: /g'

# Validity
echo -n "Valid Until: "
echo "$CERT_INFO" | grep "Not After" | sed 's/.*Not After : //'

# Test website access
echo ""
echo "🌐 Testing website access..."
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" -k https://evrig.test:8443 2>/dev/null || echo "000")
if [ "$HTTP_STATUS" = "200" ]; then
    echo -e "${GREEN}✅ Website accessible (HTTP 200)${NC}"
else
    echo -e "${RED}❌ Website not accessible (HTTP $HTTP_STATUS)${NC}"
fi

# Test admin access
echo ""
echo "🔑 Testing admin panel access..."
ADMIN_STATUS=$(curl -s -o /dev/null -w "%{http_code}" -k https://evrig.test:8443/admin 2>/dev/null || echo "000")
if [ "$ADMIN_STATUS" = "200" ] || [ "$ADMIN_STATUS" = "302" ]; then
    echo -e "${GREEN}✅ Admin panel accessible${NC}"
else
    echo -e "${RED}❌ Admin panel not accessible (HTTP $ADMIN_STATUS)${NC}"
fi

echo ""
echo -e "${GREEN}🎉 SSL Certificate Test Complete!${NC}"
echo ""
echo "🔗 Access URLs with custom SSL certificate:"
echo "Frontend: https://evrig.test:8443"
echo "Admin Panel: https://evrig.test:8443/admin"
echo ""
echo -e "${YELLOW}💡 Note: Browsers will show a security warning for self-signed certificates.${NC}"
echo "To bypass the warning, click 'Advanced' and 'Proceed to evrig.test'."