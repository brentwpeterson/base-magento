# CB-Magento - Hyva Theme Setup

This repository contains the Magento 2.4.7-p3 installation with Docker setup for the CB ecosystem, configured for Hyva theme integration.

## 🚀 Quick Start

### Prerequisites
- Docker and Docker Compose
- Hyva needs **no licence**. It is open source (OSL-3.0) and its packages are
  public at https://github.com/hyva-themes. They are NOT on Packagist, so each
  one needs its own `repositories` entry in `src/composer.json`
  (`{"type":"vcs","url":"https://github.com/hyva-themes/<pkg>.git","no-api":true}`).
  `no-api` forces a git clone instead of the GitHub API, which avoids the
  unauthenticated rate limit and keeps a token out of your `~/.composer/auth.json`.

### Current Status
✅ Magento 2.4.7-p3 running on Docker
✅ All core services active (PHP-FPM, Nginx, MySQL, Redis, etc.)
✅ Ready for Hyva theme installation

### Services Running
- **Web Server**: https://evrig.test:8443 (Nginx) - *requires hosts file setup*
- **Alternative**: https://localhost:8443 (Nginx)
- **HTTP**: http://localhost:8000 (redirects to HTTPS)
- **phpMyAdmin**: http://localhost:8081
- **Mailcatcher**: http://localhost:1081
- **Elasticsearch**: http://localhost:9200

### Domain Setup
The installation is configured to use `evrig.test` domain. To use this domain:

1. **Run the domain setup script**:
   ```bash
   ./setup-evrig-domain.sh
   ```

2. **Or manually add to hosts file**:
   ```bash
   echo "127.0.0.1 evrig.test" | sudo tee -a /etc/hosts
   ```

## 🎨 Hyva Theme Installation

### Step 1: Run the Installation Script
```bash
./install-hyva.sh
```

### Step 2: Configure Hyva Credentials
Edit the auth.json file with your Hyva credentials:
```bash
docker exec -it cb-magento-phpfpm-1 nano auth.json
```

Replace the placeholders with your actual Hyva credentials from https://hyva.io

### Step 3: Install Hyva Packages
```bash
docker exec -it cb-magento-phpfpm-1 ./install-hyva-packages.sh
```

### Step 4: Complete Setup
```bash
docker exec -it cb-magento-phpfpm-1 ./complete-hyva-setup.sh
```

### Step 5: Activate Theme
1. Go to Admin Panel: https://evrig.test:8443/admin (or https://localhost:8443/admin)
2. Navigate to **Content > Design > Configuration**
3. Edit your store and set theme to **CB Hyva Theme**

## 🛠️ Development Commands

### Magento CLI Commands
```bash
# Run any Magento command
docker exec cb-magento-phpfpm-1 bin/magento [command]

# Examples:
docker exec cb-magento-phpfpm-1 bin/magento cache:flush
docker exec cb-magento-phpfpm-1 bin/magento setup:upgrade
docker exec cb-magento-phpfpm-1 bin/magento setup:di:compile
```

### Docker Commands
```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# View logs
docker-compose logs -f

# Access PHP container
docker exec -it cb-magento-phpfpm-1 bash
```

## 📁 Project Structure

```
cb-magento/
├── src/                    # Magento root directory
│   ├── app/design/frontend/CB/hyva/  # Custom Hyva theme
│   ├── composer.json       # Magento dependencies
│   └── ...                 # Standard Magento structure
├── env/                    # Environment configurations
├── docker-compose.yaml     # Docker services configuration
├── install-hyva.sh         # Hyva installation script
└── README.md              # This file
```

## 🎯 CB Ecosystem Integration

This Magento installation is part of the CB (Commerce Bridge) ecosystem:

- **cb-requestdesk**: Main application hub
- **cb-shopify**: Shopify integration
- **cb-wordpress**: WordPress integration
- **cb-magento**: This Magento integration
- **cb-junogo**: Juno GO integration

## 🔧 Customization

### Theme Customization
The custom CB Hyva theme is located at:
```
src/app/design/frontend/CB/hyva/
```

### Adding Custom Modules
Place custom modules in:
```
src/app/code/CB/[ModuleName]/
```

## 📚 Useful Resources

- [Hyva Documentation](https://docs.hyva.io/)
- [Magento DevDocs](https://devdocs.magento.com/)
- [Docker for Magento](https://github.com/markshust/docker-magento)

## 🐛 Troubleshooting

### Common Issues

1. **Permission Issues**
   ```bash
   docker exec cb-magento-phpfpm-1 find var generated pub/static pub/media app/etc -type f -exec chmod g+w {} +
   docker exec cb-magento-phpfpm-1 find var generated pub/static pub/media app/etc -type d -exec chmod g+ws {} +
   ```

2. **Clear Cache**
   ```bash
   docker exec cb-magento-phpfpm-1 bin/magento cache:clean
   docker exec cb-magento-phpfpm-1 bin/magento cache:flush
   ```

3. **Reindex**
   ```bash
   docker exec cb-magento-phpfpm-1 bin/magento indexer:reindex
   ```

### Database Access
- **Host**: localhost:3307
- **Username**: magento
- **Password**: magento
- **Database**: magento

## 📝 Notes

- The installation uses sample data for demonstration purposes
- SSL is configured with self-signed certificates
- All services are configured for development use
- For production deployment, review security configurations

## 🤝 Support

For CB ecosystem support, refer to the main CB-Workspace documentation or contact the development team.

## Running Mage-OS 3.2.0 on PHP 8.4

The stack was moved to Mage-OS 3.2.0 / PHP 8.4 to match the Evrig environment.
Three things bite in that combination, none of them obvious from the error:

1. **nginx must be 1.28, not 1.24.** The PHP 8.4 image creates
   `/sock/phpfpm.sock`; nginx 1.24 still connects to `/sock/docker.sock`.
   Bumping only the PHP image gives every request a 502 with
   `connect() to unix:/sock/docker.sock failed` while every container reports
   healthy.

2. **`src/nginx.conf` needs `fastcgi_pass $fastcgi_backend;`** — with the
   dollar sign. In nginx 1.26+ `fastcgi_backend` is a *variable* set by an
   xdebug-switching `map`, not an upstream name, so the stock Magento
   `nginx.conf` fails to start with
   `no port in upstream "fastcgi_backend"`. `src/` is gitignored, so this
   patch does not travel with the repo: reapply it after every
   `bin/download` / `bin/setup`.

3. **Hyva 1.4.5 does not work on Mage-OS 3.2.0.** Mage-OS 3.2.0 ships
   symfony/console v7.4.16, where `Command::execute()` is declared `: int`.
   Hyva 1.4.5 declares `: ?int`, so once `Hyva_Theme` is enabled EVERY
   `bin/magento` command dies with
   `Declaration of Hyva\Theme\Console\Command\HyvaConfigGenerate::execute()
   must be compatible with ...`. Hyva 1.5.2 fixed the signature upstream. Use
   1.5.2 or newer here.

Install with `bin/download mageos 3.2.0`, then `bin/setup evrig.test`.
`bin/setup-install` hardcodes a port-less base URL, so afterwards set both
base URLs to include the port, or every asset 404s while the homepage still
returns 200:

    bin/n98-magerun2 config:store:set web/unsecure/base_url https://evrig.test:8443/
    bin/n98-magerun2 config:store:set web/secure/base_url   https://evrig.test:8443/

The storefront theme is set the same way (`bin/magento config:set` does not
work for it, the path is not in system.xml and design config is grid-managed):

    bin/n98-magerun2 config:store:set design/theme/theme_id <hyva theme id>
