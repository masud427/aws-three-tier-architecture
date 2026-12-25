#!/bin/bash
set -euo pipefail

# Install Python
dnf install -y python3 python3-pip

# Create application user
useradd --system --no-create-home --shell /sbin/nologin flaskapp

# Create application directory
mkdir -p /opt/three-tier-app
cd /opt/three-tier-app

# Deploy application files
echo '${app_b64}' | base64 -d > app.py
echo '${requirements_b64}' | base64 -d > requirements.txt

# Create Python virtual environment
python3 -m venv venv
venv/bin/pip install -r requirements.txt

# Configure environment variables
umask 077

cat > /etc/three-tier-app.env <<'EOF'
DB_HOST=${db_host}
DB_SECRET_ARN=${db_secret_arn}
AWS_DEFAULT_REGION=eu-central-1
EOF

chmod 600 /etc/three-tier-app.env

# Create systemd service
cat > /etc/systemd/system/three-tier-app.service <<'EOF'
[Unit]
Description=Three-Tier Flask Application
After=network-online.target
Wants=network-online.target

[Service]
User=flaskapp
Group=flaskapp
WorkingDirectory=/opt/three-tier-app
EnvironmentFile=/etc/three-tier-app.env
ExecStart=/opt/three-tier-app/venv/bin/gunicorn --bind 0.0.0.0:8000 app:app
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

chmod 644 /etc/systemd/system/three-tier-app.service
chown -R flaskapp:flaskapp /opt/three-tier-app
chmod 755 /opt/three-tier-app

# Start application
systemctl daemon-reload
systemctl enable --now three-tier-app.service
