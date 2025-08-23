#!/bin/bash

# Root user diagnosis script for CoAgri deployment issues

echo "=== CoAgri Deployment Diagnosis (Root) ==="

echo "1. Checking system services..."
systemctl status nginx --no-pager -l
systemctl status postgresql --no-pager -l
systemctl status supervisor --no-pager -l

echo -e "\n2. Checking ports..."
netstat -tlnp | grep -E ':80|:443|:8000|:5432'

echo -e "\n3. Checking firewall..."
ufw status

echo -e "\n4. Checking Gunicorn process..."
ps aux | grep gunicorn

echo -e "\n5. Checking supervisor status..."
supervisorctl status

echo -e "\n6. Checking recent logs..."
echo "--- Nginx Error Log ---"
tail -20 /var/log/nginx/error.log 2>/dev/null || echo "No nginx error log"

echo -e "\n--- Supervisor Log ---"
tail -20 /var/log/supervisor/coagri.log 2>/dev/null || echo "No supervisor log"

echo -e "\n--- Gunicorn Log ---"
tail -20 /var/log/gunicorn/error.log 2>/dev/null || echo "No gunicorn log"

echo -e "\n7. Testing Django manually..."
cd /var/www/coagri 2>/dev/null || {
    echo "❌ Project directory not found at /var/www/coagri"
    exit 1
}

if [ -f "/var/www/coagri/venv/bin/activate" ]; then
    source /var/www/coagri/venv/bin/activate
    python manage.py check --deploy 2>&1 | head -10
else
    echo "❌ Virtual environment not found"
fi

echo -e "\n8. Testing database connection..."
if [ -f ".env" ]; then
    export $(cat .env | grep -v '^#' | xargs) 2>/dev/null
    PGPASSWORD=$DB_PASSWORD psql -h localhost -U $DB_USER -d $DB_NAME -c "SELECT 1;" 2>&1 | head -5
else
    echo "❌ .env file not found"
fi

echo -e "\n9. Checking file permissions..."
ls -la /var/www/coagri/ | head -10

echo -e "\n=== Quick Fixes ==="
echo "# Fix permissions:"
echo "chown -R www-data:www-data /var/www/coagri"
echo "chmod -R 755 /var/www/coagri"
echo ""
echo "# Restart services:"
echo "supervisorctl restart coagri"
echo "systemctl restart nginx"
echo ""
echo "# Check if port 8000 is free:"
echo "lsof -i :8000"
echo ""
echo "# Test Gunicorn manually:"
echo "cd /var/www/coagri"
echo "source /var/www/coagri/venv/bin/activate"
echo "/var/www/coagri/venv/bin/gunicorn --bind 127.0.0.1:8000 CoAgri.wsgi:application"
