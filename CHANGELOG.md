# 🪵 Changelog - Adaptación de Infraestructura (EP2)

Este registro documenta exclusivamente las modificaciones, optimizaciones y configuraciones adicionales implementadas sobre el **código base provisto por la cátedra de Infraestructura Cloud 2**, con el fin de adaptar el proyecto a los requerimientos de Alta Disponibilidad de la evaluación EP2.

---

## [1.1.0] - Refactor y Adaptación para Alta Disponibilidad (EP2)

### 👤 Créditos del Código Base
* **Arquitectura General:** Diseñada y estructurada originalmente por el docente de la asignatura (Módulos base de `vpc`, `security_groups`, `rds`, `ec2_asg`, `ecr` y entorno `dev`).

---

### 🛠️ Modificaciones e Inyecciones Propias (Nuestro Trabajo)

#### 📂 Entorno Global y Documentación (`/`)

* **`Añadido` [`.gitignore`]:** Implementación propia desde cero para asegurar que los archivos de estado local de Terraform (`.terraform/`, `*.tfstate`, `*.tfvars`) no se filtren al repositorio público.
* **`Modificado` [`README.md`]:** Actualización de la guía original para documentar los nuevos pasos de despliegue, comandos Docker para ECR y el flujo de poblamiento de datos en la red privada.

#### 📂 Bloque de Cómputo (`/modules/ec2_asg/main.tf` y `variables.tf`)

* **`Inyectado` [Ciclo de vida]:** Se añadió manualmente la regla `lifecycle { create_before_destroy = true }` dentro de la configuración de lanzamiento para evitar caídas del servicio en actualizaciones.
* **`Modificado` [Escalabilidad Dinámica]:** Se alteró la capacidad del grupo de Auto Scaling elevando los valores a `desired_capacity = 2` y `max_size = 3` (el original venía seteado en 1) para forzar el balanceo Multi-AZ.
* **`Modificado` [Script de Inicialización]:** Se integró el llamado al script automatizado `user_data = file("${path.root}/user_data.sh")` y se configuraron las variables de entorno necesarias para enlazar la app con la base de datos.

#### 📂 Bloque de Base de Datos (`/modules/rds/main.tf`)

* **`Activado` [Alta Disponibilidad]:** Se modificó el recurso añadiendo explícitamente la propiedad `multi_az = true` para crear la réplica espejo síncrona en una segunda zona de disponibilidad.
* **`Optimizado` [Almacenamiento]:** Se migró el tipo de volumen de `gp2` (por defecto en la base) al estándar moderno **`gp3`** para mejorar los IOPS del motor MySQL.

#### 📂 Entorno de Desarrollo Real (`/environments/dev/main.tf` y `user_data.sh`)

* **`Modificado` [Mapeo de Red]:** Se amplió la variable de zonas de disponibilidad a `["us-east-1a", "us-east-1b"]` y se amarraron los outputs de las subredes privadas del módulo VPC hacia el Auto Scaling y la RDS.
* **`Añadido` [`user_data.sh`]:** Creación del script de automatización que configura Docker Compose en las instancias EC2 y conecta el Backend con la base de datos de manera dinámica.
