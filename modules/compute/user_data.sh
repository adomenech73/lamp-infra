#!/bin/bash
yum update -y
amazon-linux-extras install -y php7.4
yum install -y httpd php mysql

# Configure PHP
cat > /var/www/html/info.php << EOF
<?php
phpinfo();
?>
EOF

# Create application configuration
cat > /var/www/html/config.php << EOF
<?php
\$db_host = "${db_endpoint}";
\$db_name = "${db_name}";
\$db_user = "${db_username}";
\$db_pass = "${db_password}";

try {
    \$pdo = new PDO("mysql:host=\$db_host;dbname=\$db_name", \$db_user, \$db_pass);
    \$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch(PDOException \$e) {
    echo "Connection failed: " . \$e->getMessage();
}
?>
EOF

# Start services
systemctl start httpd
systemctl enable httpd
