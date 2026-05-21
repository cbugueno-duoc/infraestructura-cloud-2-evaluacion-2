# 🚀 Proyecto Infraestructura AWS con Terraform - Tienda Tecnológica

## 📌 Descripción
Este proyecto implementa una arquitectura multicapa completa en AWS utilizando Terraform para desplegar una aplicación web basada en microservicios (Frontend + Backend + Base de Datos). La infraestructura ha sido optimizada y adaptada para cumplir estrictamente con criterios de **Alta Disponibilidad (Multi-AZ)**, **Escalabilidad Dinámica** y las mejores prácticas de seguridad en la nube para la entrega de la **EP2**.

La aplicación corresponde a una Tienda de Productos Tecnológicos, la cual permite gestionar productos mediante operaciones CRUD conectándose de forma segura a una base de datos relacional.

---

## 🧱 Arquitectura del Sistema
La infraestructura diseñada en código incluye los siguientes componentes distribuidos:

* **VPC Personalizada:** Diseñada con un bloque CIDR dinámico que segmenta la red de forma eficiente.
* **Subredes Multi-AZ:** * 2 Subredes Públicas distribuidas en zonas de disponibilidad distintas (ej: `us-east-1a` y `us-east-1b`) para el balanceador de carga.
    * 2 Subredes Privadas en múltiples AZ para proteger las instancias de cómputo y las bases de datos.
     
* **Application Load Balancer (ALB):** Actúa como el único punto de entrada público, distribuyendo el tráfico mediante dos Listeners:
    * `Puerto 80` ➡️ Direcciona al contenedor Frontend.
    * `Puerto 3001` ➡️ Direcciona al contenedor Backend (API).
      
* **Auto Scaling Group (ASG):** Configurado para garantizar la resiliencia del servicio:
    * **Capacidad Mínima:** 1 | **Deseada:** 2 | **Máxima:** 3 (Garantiza alta disponibilidad real).
    * Distribución balanceada automáticamente a través de múltiples zonas de disponibilidad.
      
* **Instancias EC2 (Nodos de Cómputo):** Nodos privados que ejecutan de forma automatizada mediante un script de arranque (`user_data.sh`) un entorno Docker con:
    * Contenedor Frontend (puerto 80)
    * Contenedor Backend (puerto 3001)
      
* **Amazon RDS (MySQL):** * **Configuración Multi-AZ Activada (`multi_az = true`):** Réplica síncrona en una segunda zona de disponibilidad para tolerancia a fallos a nivel de datos.
    * Almacenamiento optimizado de última generación tipo **gp3**.
    * Aislamiento de red total (`publicly_accessible = false`).
      
* **Amazon ECR (Elastic Container Registry):** Almacenamiento privado de imágenes Docker desacopladas:
    * `tienda-tech-frontend`
    * `tienda-tech-backend`
      
* **Internet Gateway & NAT Gateway:** Permiten que los servidores privados salgan de forma segura a buscar actualizaciones e imágenes de Docker sin exponer sus IPs a internet.

---

## ⚙️ Tecnologías Utilizadas
* **Infraestructura como Código:** Terraform
* **Proveedor Cloud:** AWS (VPC, EC2, ALB, RDS, ECR, NAT Gateway, Security Groups)
* **Orquestación Local:** Docker & Docker Compose
* **Backend:** Node.js / Express
* **Base de Datos:** Amazon RDS MySQL 8.0
* **Frontend:** HTML5, CSS3, JavaScript Vanila

---

## 🚀 Despliegue de la Infraestructura

Para inicializar y construir el entorno completo desde tu terminal local (conectado a AWS CLI), se deben ejecuta los siguientes comandos dentro de la carpeta del entorno correspondientes (`environments/dev`):

```bash
# 1. Inicializar el directorio y descargar proveedores de AWS
terraform init

# 2. Validar que la sintaxis y las conexiones de los módulos sean correctas
terraform validate

# 3. Generar y revisar el plan de ejecución de la arquitectura
terraform plan

# 4. Construir la infraestructura de forma segura en AWS
terraform apply
