#!/bin/bash

# Variables inyectadas por Terraform (Dejar con un solo $)
DB_HOST="${db_host}"
DB_USER="${db_user}"
DB_PASSWORD="${db_password}"
DB_NAME="${db_name}"

echo "Instalando cliente mysql..."
yum update -y
yum install -y mysql

echo "Esperando que la base de datos RDS este lista..."
until mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASSWORD" -e "SELECT 1" >/dev/null 2>&1; do
  echo "RDS no responde aun. Esperando 5 segundos..."
  sleep 5
done

echo "Creando base de datos y tablas de forma segura..."
# Ejecutamos todo con comandos que no fallan si el otro servidor ya lo hizo
mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASSWORD" <<EOF
CREATE DATABASE IF NOT EXISTS \`$DB_NAME\`;
USE \`$DB_NAME\`;

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS productos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100),
  descripcion VARCHAR(255),
  precio DECIMAL(10,2),
  stock INT
);

INSERT INTO productos (nombre, descripcion, precio, stock)
SELECT * FROM (
  SELECT 'Laptop Lenovo ThinkPad', 'Intel i5, 16GB RAM, 512GB SSD', 799990.00, 5 UNION ALL
  SELECT 'Mouse Logitech MX Master 3', 'Mouse inalambrico ergonomico', 10990.00, 12 UNION ALL
  SELECT 'Teclado Mecanico Redragon', 'Switch Blue, retroiluminado', 20990.00, 20 UNION ALL
  SELECT 'Monitor LG 27"', 'Full HD IPS', 179990.00, 7
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM productos);
EOF

echo "Creando archivo de configuracion .env..."
# Aquí creamos el archivo que usará tu aplicación de Node/Python para conectarse
mkdir -p /opt/tienda-tech-ec2
cat <<EOT > /opt/tienda-tech-ec2/.env
DB_HOST=$DB_HOST
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
DB_NAME=$DB_NAME
EOT

echo "Levantando aplicacion con docker-compose..."
cd /opt/tienda-tech-ec2

# Intentar encender la app (docker-compose debe estar preinstalado en tu AMI)
docker-compose down
docker-compose up -d

echo "Script finalizado correctamente."
