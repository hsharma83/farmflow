#!/bin/bash

# Fix Supervisor configuration for CoAgri

set -e

echo "Fixing Supervisor configuration..."

# Stop existing process
sudo supervisorctl stop coagri 2>/dev/null || true

# Remove old config
sudo rm -f /etc/supervisor/conf.d/coagri.conf

# Copy new config
sudo cp supervisor.conf /etc/supervisor/conf.d/coagri.conf

# Create log directories
sudo mkdir -p /var/log/supervisor
sudo mkdir -p /var/log/gunicorn
sudo chown www-data:www-data /var/log/gunicorn

# Set proper permissions
sudo chown -R www-data:www-data /var/www/coagri
sudo chmod -R 755 /var/www/coagri

# Test Gunicorn manually first
echo "Testing Gunicorn..."
cd /var/www/coagri
source /var/www/coagri/venv/bin/activate

# Test if Django can start
python manage.py check

# Test Gunicorn
/var/www/coagri/venv/bin/gunicorn --bind 127.0.0.1:8001 --timeout 30 CoAgri.wsgi:application --daemon --pid /tmp/test_gunicorn.pid

# Kill test process
kill $(cat /tmp/test_gunicorn.pid) 2>/dev/null || true
rm -f /tmp/test_gunicorn.pid

# Reload supervisor
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start coagri

# Check status
sudo supervisorctl status coagri

echo "Supervisor fix completed!"
