# 🪵 Changelog - Control de Cambios Detallado (EP2)

Todos los cambios notables realizados en este repositorio para la adaptación, corrección y cumplimiento de los criterios de **Alta Disponibilidad** y **Seguridad** de la evaluación EP2 se detallan a continuación, organizados por la ruta exacta de los archivos modificados.

---

## [1.1.0] - Refactor de Infraestructura (Versión Final EP2)

### 📂 Raíz del Proyecto (`/`)

* **`Añadido` [`.gitignore`]:** Se creó el archivo en la raíz para evitar la fuga de información sensible. Bloquea la subida de estados de Terraform (`*.tfstate`), binarios del proveedor (`.terraform/`), variables locales con contraseñas (`*.tfvars`) y basura del sistema operativo o IDE (`.vscode/`).

* **`Añadido` [`README.md`]:** Se reescribió por completo la documentación técnica para reflejar la nueva topología Multi-AZ, documentar el flujo correcto de comandos de despliegue y detallar los pasos de inyección de datos en la red privada.

---

### 📂 Entorno de Desarrollo (`/environments/dev/`)
* **`Modificado` [`main.tf`]:** * Se cambió la variable `azs` de una sola zona a dos: `["us-east-1a", "us-east-1b"]`.
  * Se conectaron dinámicamente los outputs de red (`module.vpc.private_subnets` y `public_subnets`) hacia los módulos de cómputo y base de datos.
  * Se inyectaron las variables dinámicas de conexión de base de datos (`db_endpoint`, `db_name`) directo al módulo de Auto Scaling.
 
* **`Añadido` [`user_data.sh`]:** Se creó el script de inicialización automatizada para las instancias EC2. Configura las variables de entorno del sistema, levanta Docker Compose de forma nativa como servicio de `systemd` y apunta la aplicación al endpoint de la RDS.

---

### 📂 Módulo de Cómputo (`/modules/ec2_asg/`)
* **`Modificado` [`main.tf`]:** * **Configuración de Lanzamiento (`aws_launch_configuration`):** Se integró la directiva `lifecycle { create_before_destroy = true }` para asegurar que las actualizaciones de código no boten el servicio. Se mapeó el archivo de arranque `user_data = file("${path.root}/user_data.sh")`.
  * **Grupo de Auto Scaling (`aws_autoscaling_group`):** Se modificó el escalado para soportar resiliencia real cambiando la capacidad a `desired_capacity = 2` y `max_size = 3`. Se eliminó el amarre a subredes estáticas y se configuró `vpc_zone_identifier = var.private_subnets` para distribuir los servidores en múltiples AZ de forma automática.

* **`Modificado` [`variables.tf`]:** Se añadieron las declaraciones de variables requeridas para recibir los datos de conexión de la base de datos y la lista de subredes privadas desde el entorno de `dev`.

---

### 📂 Módulo de Base de Datos Relacional (`/modules/rds/`)
* **`Modificado` [`main.tf`]:**
  * **Alta Disponibilidad:** Se activó la propiedad clave `multi_az = true` dentro del recurso `aws_db_instance`, lo que obliga a AWS a desplegar una réplica espejo síncrona en una segunda zona de disponibilidad para contingencias.
  
  * **Rendimiento:** Se actualizó el tipo de almacenamiento de `gp2` al estándar moderno **`gp3`**, optimizando la velocidad de lectura/escritura (IOPS) a un menor costo de infraestructura.
  * **Seguridad:** Se auditó y garantizó el aislamiento perimetral mediante la regla `publicly_accessible = false`.

---

### 📂 Módulo de Grupos de Seguridad (`/modules/security_groups/`)
* **`Optimizado` [`main.tf`]:** * Se eliminó el uso de rangos de IPs cableados (`cidr_blocks`) para la comunicación interna.

  * Ahora el tráfico se valida por procedencia de escudo utilizando `source_security_group_id`. Las EC2 solo aceptan tráfico si viene del ID del ALB, y la RDS (`puerto 3306`) solo abre sus puertas si la petición nace del ID de las EC2.

---

### 📂 Módulo de Repositorios de Contenedores (`/modules/ecr/`)

* **`Modificado` [`main.tf` y `outputs.tf`]:** Se validó el bucle dinámico `for_each` para la creación automatizada de los repositorios gemelos (`tienda-tech-frontend` y `tienda-tech-backend`) y se estructuró el output en formato de mapa indexado para facilitar el comando de subida (`docker push`) de imágenes desde la terminal del desarrollador.

---
*Nota: Este diseño modular y transparente garantiza la reproducibilidad total de la infraestructura exigida para la aprobación de la asignatura.*
