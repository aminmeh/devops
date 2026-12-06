#!/bin/bash
set -euo pipefail

# Nexus configuration
: "${NEXUS_HOST:?Please set NEXUS_HOST (for example: repo.example.com:8081)}"
NEXUS="http://${NEXUS_HOST}/repository"

BACKUP="/root/apt-backup-$(date +%F-%H%M%S)"

mkdir -p "$BACKUP/sources.list.d"

# Backup and disable previous repositories
if [ -f /etc/apt/sources.list ]; then
    mv /etc/apt/sources.list "$BACKUP/"
fi

for f in /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do
    if [ -f "$f" ]; then
        mv "$f" "$BACKUP/sources.list.d/"
    fi
done

# Configure Nexus only
cat > /etc/apt/sources.list.d/nexus.sources <<EOF
Types: deb
URIs: ${NEXUS}/apt-noble-proxy/
Suites: noble
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: ${NEXUS}/apt-noble-updates-proxy/
Suites: noble-updates
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: ${NEXUS}/apt-noble-security-proxy/
Suites: noble-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
EOF

apt clean
apt update

echo "Nexus configuration completed."
echo "Nexus: $NEXUS"
echo "Backup: $BACKUP"
