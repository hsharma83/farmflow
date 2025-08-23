#!/bin/bash

# Update nginx configuration with correct domain

echo "Updating nginx configuration..."

# Copy updated config
cp nginx.conf /etc/nginx/sites-available/coagri

# Remove default site if exists
rm -f /etc/nginx/sites-enabled/default

# Enable coagri site
ln -sf /etc/nginx/sites-available/coagri /etc/nginx/sites-enabled/

# Test nginx config
nginx -t

# Restart nginx
systemctl restart nginx

echo "Nginx updated with domain: srv962056.hstgr.cloud"
