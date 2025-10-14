#!/bin/bash
yum update -y
amazon-linux-extras install -y php${php_version}
yum install -y httpd php mysql

# Configure PHP
cat > /var/www/html/info.php << EOF
<?php
phpinfo();
?>
EOF

# Create placeholder config that will be updated later
cat > /var/www/html/config.php << EOF
<?php
// Database configuration will be added automatically
// during application deployment
echo "Application setup in progress...";
?>
EOF

# Start services
systemctl start httpd
systemctl enable httpd

# Create script to update database config later
cat > /opt/update_db_config.sh << 'EOF'
#!/bin/bash
DB_ENDPOINT=$1
DB_NAME=$2
DB_USER=$3
DB_PASS=$4

cat > /var/www/html/config.php << EOL
<?php
\\\$db_host = "$DB_ENDPOINT";
\\\$db_name = "$DB_NAME";
\\\$db_user = "$DB_USER";
\\\$db_pass = "$DB_PASS";

try {
    \\\$pdo = new PDO("mysql:host=\\\$db_host;dbname=\\\$db_name", \\\$db_user, \\\$db_pass);
    \\\$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    echo "Database connected successfully";
} catch(PDOException \\\$e) {
    echo "Connection failed: " . \\\$e->getMessage();
}
?>
EOL
EOF

chmod +x /opt/update_db_config.sh
