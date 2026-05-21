# 🪵 Changelog - Ajustes para Alta Disponibilidad (EP2)

Este registro detalla exclusivamente las modificaciones e inyecciones de código realizadas sobre la estructura base de la cátedra para cumplir con los requerimientos de la EP2.

---

## [1.1.0] - Refactor de Infraestructura

### 👤 Créditos del Código Base
* **Arquitectura General:** Diseñada y provista originalmente por el docente de la asignatura Cristian Andres Bugeno Pantoja (Módulos base y entorno `dev`).

---

### 🛠️ Modificaciones Aplicadas

#### 🌐 Capa de Red e Integración (`/environments/dev/main.tf`)

* **`Modificado`:** Se expandió la variable de zonas de disponibilidad a `["us-east-1a", "us-east-1b"]`.
* **`Modificado`:** Se amarraron las subredes privadas dinámicas del módulo VPC hacia los módulos de Auto Scaling y RDS.

#### 🚀 Capa de Automatización (`/environments/dev/user_data.sh`)

* **`Añadido`:** Creación desde cero del script de arranque para las instancias EC2, configurando Docker Compose y las variables de entorno para conectar el Backend con la base de datos de forma dinámica.

#### 💻 Capa de Cómputo (`/modules/ec2_asg/main.tf` y `variables.tf`)

* **`Inyectado`:** Se añadió la regla `lifecycle { create_before_destroy = true }` en la configuración de lanzamiento para asegurar alta disponibilidad en las actualizaciones.
* **`Modificado`:** Se incrementó la capacidad del ASG a `desired_capacity = 2` y `max_size = 3` para distribuir los contenedores en múltiples zonas de disponibilidad.
* **`Modificado`:** Se configuró `user_data` para ejecutar el script de inicialización del entorno dev.

#### 🗄️ Capa de Datos (`/modules/rds/main.tf`)

* **`Activado`:** Se añadió la propiedad `multi_az = true` para levantar la base de datos réplica de contingencia en una segunda zona.
* **`Optimizado`:** Se cambió el tipo de almacenamiento de `gp2` al estándar moderno **`gp3`** para mejorar el rendimiento de IOPS.ta el Backend con la base de datos de manera dinámica.
