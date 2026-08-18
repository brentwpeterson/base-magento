#!/usr/bin/env bash
#
# Install Hyva into this stack.
#
# Hyva needs NO licence. It is open source (OSL-3.0) and its packages are public
# at https://github.com/hyva-themes. What it is NOT is on Packagist, so every
# package needs its own vcs repository entry - including the transitive ones,
# which are not discoverable up front. The chain is:
#
#   default-theme -> theme-module -> mollie-theme-bundle
#                 -> mollie/magento2-hyva-compatibility -> compat-module-fallback
#
# "no-api": true forces a git clone instead of the GitHub API. That dodges the
# 60/hour unauthenticated rate limit AND stops composer writing a GitHub token
# into ~/.composer/auth.json, which is bind-mounted from the host.
#
# The version is pinned deliberately. Unpinned, composer walks back to old tags
# that require hyva-themes/magento2-reset-theme, which is not public any more,
# and the whole set becomes unresolvable. On Mage-OS 3.2.0 the floor is higher
# still: 1.4.5 declares Command::execute(): ?int while Mage-OS ships
# symfony/console 7.4.16 where it is ": int", so every bin/magento command
# fatals once Hyva_Theme is enabled. 1.5.2 fixed that upstream.

set -o errexit

HYVA_VERSION="${1:-1.5.2}"

cd "$(dirname "$0")"

# Resolve by compose service, never by a hardcoded container name: the compose
# project is named after this directory, so a hardcoded prefix breaks the moment
# the directory is renamed.
PHPFPM_ID=$(bin/docker-compose ps -q phpfpm 2>/dev/null)
if [ -z "$PHPFPM_ID" ]; then
  echo "phpfpm is not running. Start the stack first: bin/start"
  exit 1
fi

if [ ! -f src/composer.json ]; then
  echo "src/composer.json not found. Run bin/download and bin/setup first."
  exit 1
fi

echo "Declaring Hyva vcs repositories in src/composer.json..."
python3 - "$HYVA_VERSION" <<'PY'
import json, sys
p = 'src/composer.json'
d = json.load(open(p))
repos = d.setdefault('repositories', {})
if isinstance(repos, list):
    repos = {f'r{i}': v for i, v in enumerate(repos)}
for name in [
    "magento2-theme-module", "magento2-default-theme", "magento2-base-layout-reset",
    "magento2-email-module", "magento2-graphql-tokens", "magento2-graphql-view-model",
    "magento2-order-cancellation-webapi", "magento2-mollie-theme-bundle",
    "magento2-compat-module-fallback",
]:
    repos[f'hyva-{name}'] = {
        "type": "vcs",
        "url": f"https://github.com/hyva-themes/{name}.git",
        "no-api": True,
    }
d['repositories'] = repos
json.dump(d, open(p, 'w'), indent=4)
print(f"  {sum(1 for k in repos if k.startswith('hyva-'))} repositories declared")
PY

echo "Requiring Hyva ${HYVA_VERSION}..."
bin/clinotty composer require \
  "hyva-themes/magento2-default-theme:${HYVA_VERSION}" \
  "hyva-themes/magento2-theme-module:${HYVA_VERSION}" \
  --no-interaction

echo "Enabling modules..."
bin/clinotty bin/magento module:enable --all

echo "Upgrading schema..."
bin/clinotty bin/magento setup:upgrade

echo "Deploying static content..."
bin/clinotty bin/magento setup:static-content:deploy -f en_US

bin/clinotty bin/magento cache:flush

echo
echo "Hyva ${HYVA_VERSION} installed."
echo
echo "It is NOT the active theme yet. bin/magento config:set does not work for"
echo "this path - it is not in system.xml and design config is grid-managed - so"
echo "set it with magerun, using the theme_id from the list below:"
echo
echo "    bin/n98-magerun2 config:store:set design/theme/theme_id <id>"
echo
echo "Installed themes:"
bin/n98-magerun2 dev:theme:list 2>/dev/null || \
  echo "  (run: bin/n98-magerun2 dev:theme:list)"
