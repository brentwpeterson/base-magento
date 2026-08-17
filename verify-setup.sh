#!/bin/bash

# CB-Magento Setup Verification Script

echo "🔍 CB-Magento Setup Verification"
echo "================================="

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check Docker containers
#
# Resolve containers by compose SERVICE, not by a hardcoded name. The compose
# project name is derived from the directory name, so hardcoding a prefix
# (this script used "cb-magento-") reports every check as failed the moment
# the directory is named anything else - which it now is, "base-magento".
echo "📋 Checking Docker containers..."
PHPFPM_ID=$(bin/docker-compose ps -q phpfpm 2>/dev/null)
APP_ID=$(bin/docker-compose ps -q app 2>/dev/null)
DB_ID=$(bin/docker-compose ps -q db 2>/dev/null)

if [ -n "$PHPFPM_ID" ]; then
    echo -e "${GREEN}✅ PHP-FPM container running${NC}"
else
    echo -e "${RED}❌ PHP-FPM container not running${NC}"
fi

if [ -n "$APP_ID" ]; then
    echo -e "${GREEN}✅ Nginx container running${NC}"
else
    echo -e "${RED}❌ Nginx container not running${NC}"
fi

if [ -n "$DB_ID" ]; then
    echo -e "${GREEN}✅ Database container running${NC}"
else
    echo -e "${RED}❌ Database container not running${NC}"
fi

# Check Magento status
echo ""
echo "🚀 Checking Magento status..."
MAGENTO_VERSION=$(docker exec "$PHPFPM_ID" bin/magento --version 2>/dev/null | grep -o "Magento CLI [0-9.-]*" || echo "Not accessible")
echo "Version: $MAGENTO_VERSION"

# Check web accessibility
echo ""
echo "🌐 Checking web accessibility..."
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8000 2>/dev/null || echo "000")
if [ "$HTTP_STATUS" = "301" ] || [ "$HTTP_STATUS" = "302" ]; then
    echo -e "${GREEN}✅ HTTP (8000) accessible - redirecting to HTTPS${NC}"
else
    echo -e "${RED}❌ HTTP (8000) not accessible - Status: $HTTP_STATUS${NC}"
fi

HTTPS_STATUS=$(curl -s -o /dev/null -w "%{http_code}" -k https://localhost:8443 2>/dev/null || echo "000")
if [ "$HTTPS_STATUS" = "200" ] || [ "$HTTPS_STATUS" = "302" ]; then
    echo -e "${GREEN}✅ HTTPS (8443) accessible${NC}"
else
    echo -e "${RED}❌ HTTPS (8443) not accessible - Status: $HTTPS_STATUS${NC}"
fi

# Check evrig.test domain
if grep -q "evrig.test" /etc/hosts; then
    EVRIG_STATUS=$(curl -s -o /dev/null -w "%{http_code}" -k https://evrig.test:8443 2>/dev/null || echo "000")
    if [ "$EVRIG_STATUS" = "200" ] || [ "$EVRIG_STATUS" = "302" ]; then
        echo -e "${GREEN}✅ evrig.test domain accessible${NC}"
    else
        echo -e "${YELLOW}⚠️ evrig.test domain not accessible - Status: $EVRIG_STATUS${NC}"
    fi
else
    echo -e "${YELLOW}⚠️ evrig.test not configured in hosts file${NC}"
fi

# Check database connection
echo ""
echo "🗄️ Checking database..."
DB_CHECK=$(docker exec "$PHPFPM_ID" bin/magento setup:db:status 2>/dev/null | grep -o "All modules are up to date" || echo "Issues detected")
if [[ "$DB_CHECK" == *"up to date"* ]]; then
    echo -e "${GREEN}✅ Database connection and schema OK${NC}"
else
    echo -e "${YELLOW}⚠️ Database status: $DB_CHECK${NC}"
fi

# Check cache status
echo ""
echo "💾 Checking cache status..."
docker exec "$PHPFPM_ID" bin/magento cache:status 2>/dev/null | head -5

# Show access URLs
echo ""
echo "🔗 Access URLs:"
if grep -q "evrig.test" /etc/hosts; then
    echo "Frontend: https://evrig.test:8443"
    echo "Admin Panel: https://evrig.test:8443/admin"
else
    echo "Frontend: https://localhost:8443"
    echo "Admin Panel: https://localhost:8443/admin"
    echo -e "${YELLOW}💡 To use evrig.test domain, run: ./setup-evrig-domain.sh${NC}"
fi
echo "phpMyAdmin: http://localhost:8081"
echo "Mailcatcher: http://localhost:1081"
echo ""
# Admin credentials come from env/magento.env - the same file bin/setup-install
# reads when it creates the account. They were hardcoded here as admin/admin123,
# which never matched what was installed and left you unable to log in.
echo "📝 Admin Credentials:"
if [ -f env/magento.env ]; then
    # shellcheck source=env/magento.env
    source env/magento.env
    echo "Username: $MAGENTO_ADMIN_USER"
    echo "Password: $MAGENTO_ADMIN_PASSWORD"
    echo "(from env/magento.env)"
else
    echo -e "${YELLOW}⚠️ env/magento.env not found - cannot report admin credentials${NC}"
fi
echo ""
echo -e "${YELLOW}💡 To install Hyva theme, run: ./install-hyva.sh${NC}"