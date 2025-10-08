#!/bin/bash

# Setup script for evrig.test domain
echo "🔧 Setting up evrig.test domain for CB-Magento"
echo "============================================="

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if evrig.test is already in hosts file
if grep -q "evrig.test" /etc/hosts; then
    echo -e "${GREEN}✅ evrig.test already exists in hosts file${NC}"
else
    echo -e "${YELLOW}⚠️  evrig.test not found in hosts file${NC}"
    echo ""
    echo "Please add the following line to your /etc/hosts file:"
    echo -e "${YELLOW}127.0.0.1 evrig.test${NC}"
    echo ""
    echo "You can do this by running:"
    echo "sudo nano /etc/hosts"
    echo ""
    echo "Or use this command:"
    echo "echo '127.0.0.1 evrig.test' | sudo tee -a /etc/hosts"
    echo ""
    read -p "Press Enter after you've added evrig.test to your hosts file..."
fi

# Test if evrig.test resolves
echo ""
echo "🔍 Testing domain resolution..."
if ping -c 1 evrig.test >/dev/null 2>&1; then
    echo -e "${GREEN}✅ evrig.test resolves correctly${NC}"
else
    echo -e "${RED}❌ evrig.test does not resolve. Please check your hosts file.${NC}"
    exit 1
fi

# Test web access
echo ""
echo "🌐 Testing web access..."
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" -k https://evrig.test:8443 2>/dev/null || echo "000")
if [ "$HTTP_STATUS" = "200" ]; then
    echo -e "${GREEN}✅ evrig.test website accessible${NC}"
elif [ "$HTTP_STATUS" = "302" ]; then
    echo -e "${GREEN}✅ evrig.test website accessible (redirecting)${NC}"
else
    echo -e "${RED}❌ evrig.test website not accessible (Status: $HTTP_STATUS)${NC}"
fi

echo ""
echo "🎉 evrig.test domain setup completed!"
echo ""
echo "🔗 Access URLs:"
echo "Frontend: https://evrig.test:8443"
echo "Admin Panel: https://evrig.test:8443/admin"
echo ""
echo "📝 Admin Credentials:"
echo "Username: admin"
echo "Password: admin123"