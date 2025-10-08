#!/bin/bash

# Hyva Theme Installation Script for cb-magento
# This script will install Hyva theme on your existing Magento 2.4.7-p3 installation

set -e

echo "🚀 Starting Hyva Theme Installation for cb-magento"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Docker containers are running
echo "📋 Checking Docker containers..."
if ! docker ps | grep -q "cb-magento-phpfpm-1"; then
    echo -e "${RED}❌ cb-magento Docker containers are not running. Please start them first.${NC}"
    echo "Run: docker-compose up -d"
    exit 1
fi

echo -e "${GREEN}✅ Docker containers are running${NC}"

# Function to run commands in the PHP container
run_in_container() {
    docker exec cb-magento-phpfpm-1 $@
}

# Step 1: Add Hyva repository to composer.json
echo "📦 Step 1: Adding Hyva repository to composer.json..."

# Create auth.json file for Hyva access (you'll need to add your credentials)
echo "🔐 Creating auth.json template..."
run_in_container bash -c 'cat > auth.json << EOF
{
    "http-basic": {
        "hyva-themes.repo.packagist.com": {
            "username": "YOUR_HYVA_USERNAME",
            "password": "YOUR_HYVA_PASSWORD"
        }
    }
}
EOF'

echo -e "${YELLOW}⚠️  IMPORTANT: You need to edit auth.json with your Hyva credentials${NC}"
echo "Your Hyva username and password can be found in your Hyva account at https://hyva.io"

# Add Hyva repository
echo "📂 Adding Hyva repository..."
run_in_container composer config repositories.hyva composer https://hyva-themes.repo.packagist.com/

# Step 2: Install Hyva packages
echo "📦 Step 2: Installing Hyva packages..."
echo "This will install the core Hyva packages. You may need to run this manually after setting up auth.json"

cat > /tmp/install-hyva-packages.sh << 'EOF'
#!/bin/bash
echo "Installing Hyva Theme packages..."

# Install Hyva Theme
composer require hyva-themes/magento2-default-theme

# Install Hyva Admin (optional but recommended)
composer require hyva-themes/magento2-admin

# Install Hyva Email (optional)
# composer require hyva-themes/magento2-email

echo "Hyva packages installation completed!"
EOF

docker cp /tmp/install-hyva-packages.sh cb-magento-phpfpm-1:/var/www/html/
run_in_container chmod +x install-hyva-packages.sh

# Step 3: Create custom theme based on Hyva
echo "🎨 Step 3: Setting up custom theme structure..."
run_in_container mkdir -p app/design/frontend/CB/hyva
run_in_container mkdir -p app/design/frontend/CB/hyva/etc
run_in_container mkdir -p app/design/frontend/CB/hyva/web/css
run_in_container mkdir -p app/design/frontend/CB/hyva/web/js

# Create theme.xml
run_in_container bash -c 'cat > app/design/frontend/CB/hyva/theme.xml << EOF
<?xml version="1.0"?>
<theme xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="urn:magento:framework:Config/etc/theme.xsd">
    <title>CB Hyva Theme</title>
    <parent>Hyva/default</parent>
    <media>
        <preview_image>media/preview.jpg</preview_image>
    </media>
</theme>
EOF'

# Create registration.php
run_in_container bash -c 'cat > app/design/frontend/CB/hyva/registration.php << EOF
<?php
use Magento\Framework\Component\ComponentRegistrar;

ComponentRegistrar::register(
    ComponentRegistrar::THEME,
    "frontend/CB/hyva",
    __DIR__
);
EOF'

# Create composer.json for the theme
run_in_container bash -c 'cat > app/design/frontend/CB/hyva/composer.json << EOF
{
    "name": "cb/theme-frontend-hyva",
    "description": "CB Hyva Theme",
    "require": {
        "php": "~8.1.0||~8.2.0||~8.3.0",
        "magento/framework": "*",
        "hyva-themes/magento2-default-theme": "*"
    },
    "type": "magento2-theme",
    "license": [
        "OSL-3.0",
        "AFL-3.0"
    ],
    "autoload": {
        "files": [
            "registration.php"
        ]
    }
}
EOF'

# Step 4: Create installation commands script
cat > /tmp/complete-hyva-setup.sh << 'EOF'
#!/bin/bash
echo "🔧 Completing Hyva setup..."

# Enable your custom theme
php bin/magento theme:uninstall --backup-code CB/hyva 2>/dev/null || true
php bin/magento setup:upgrade
php bin/magento setup:di:compile
php bin/magento setup:static-content:deploy -f
php bin/magento cache:flush

echo "✅ Hyva setup completed!"
echo "🌐 Your site should now be available at: https://localhost:8443"
echo "📋 To activate the theme:"
echo "1. Go to Admin Panel: https://localhost:8443/admin"
echo "2. Navigate to Content > Design > Configuration"
echo "3. Edit your store and set theme to 'CB Hyva Theme'"
EOF

docker cp /tmp/complete-hyva-setup.sh cb-magento-phpfpm-1:/var/www/html/
run_in_container chmod +x complete-hyva-setup.sh

echo ""
echo -e "${GREEN}🎉 Hyva Theme installation setup completed!${NC}"
echo ""
echo "📋 Next steps:"
echo "1. Edit the auth.json file with your Hyva credentials:"
echo "   docker exec -it cb-magento-phpfpm-1 nano auth.json"
echo ""
echo "2. Install Hyva packages:"
echo "   docker exec -it cb-magento-phpfpm-1 ./install-hyva-packages.sh"
echo ""
echo "3. Complete the setup:"
echo "   docker exec -it cb-magento-phpfpm-1 ./complete-hyva-setup.sh"
echo ""
echo "4. Access your admin panel at: https://localhost:8443/admin"
echo ""
echo -e "${YELLOW}💡 Note: You'll need a valid Hyva license and credentials from https://hyva.io${NC}"