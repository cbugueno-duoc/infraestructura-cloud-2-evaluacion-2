#!/bin/bash

# Variables inyectadas por Terraform
DB_HOST="${db_host}"
DB_USER="${db_user}"
DB_PASSWORD="${db_password}"
DB_NAME="${db_name}"

echo "Instalando cliente mysql..."
yum update -y
yum install -y mysql

echo "Esperando RDS..."
until mysql -h $$DB_HOST -u $$DB_USER -p$$DB_PASSWORD -e "SELECT 1" >/dev/null 2>&1; do
  echo "Esperando RDS..."
  sleep 5
done

echo "Verificando si la base de datos existe..."

DB_EXISTS=$(mysql -h $$DB_HOST -u $$DB_USER -p$$DB_PASSWORD -e "SHOW DATABASES LIKE '$$DB_NAME';" | grep $$DB_NAME > /dev/null; echo "$?")

if [ "$DB_EXISTS" -ne 0 ]; then
  echo "Base de datos no existe. Creando y poblando..."

  mysql -h $$DB_HOST -u $$DB_USER -p$$DB_PASSWORD <<EOF
CREATE DATABASE IF NOT EXISTS $$DB_NAME;
USE $$DB_NAME;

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
  SELECT 'Laptop Lenovo ThinkPad', 'Intel i5, 16GB RAM, 512GB SSD', 799990, 5 UNION ALL
  SELECT 'Mouse Logitech MX Master 3', 'Mouse inalámbrico ergonómico', 10990, 12 UNION ALL
  SELECT 'Teclado Mecánico Redragon', 'Switch Blue, retroiluminado', 20990, 20 UNION ALL
  SELECT 'Monitor LG 27"', 'Full HD IPS', 179990, 7
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM productos);

EOF

else
  echo "Base de datos ya existe. No se realiza ninguna acción."
fi

echo "Creando archivo .env..."

cat <<EOT > /opt/tienda-tech-ec2/.env
DB_HOST=$$DB_HOST
DB_USER=$$DB_USER
DB_PASSWORD=$$DB_PASSWORD
DB_NAME=$$DB_NAME
EOT

echo "Levantando aplicación con docker-compose..."

cd /opt/tienda-tech-ec2
docker-compose down
docker-compose up -d

echo "Script finalizado correctamente."