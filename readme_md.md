# 🧶 Manos de Sucre — Ecosistema de Gestión y Comercialización de Artesanías

> **Modelo de Negocio 4** | Sector: Artesanías, Economía Cultural y Comercio  
> **Alineación:** ODS 9 (Industria, Innovación e Infraestructura)  
> **Institución:** Corporación Universitaria del Caribe – CECAR | Ingeniería de Sistemas (2026)

---

## 📋 Tabla de Contenidos
1. [Descripción del Proyecto](#-descripción-del-proyecto)
2. [Arquitectura Multi-Paradigma](#-arquitectura-multi-paradigma)
3. [Estructura del Repositorio](#-estructura-del-repositorio)
4. [Requisitos Previos](#-requisitos-previos)
5. [Guía de Ejecución Paso a Paso](#-guía-de-ejecución-paso-a-paso)
   - [Entorno 1: MySQL 8.0 (Modelo Relacional Base)](#entorno-1-mysql-80-modelo-relacional-base)
   - [Entorno 2: PostgreSQL 15+ (Modelo Ampliado y Migrado)](#entorno-2-postgresql-15-modelo-ampliado-y-migrado)
   - [Entorno 3: MongoDB (Catálogo Flexible y Embeddings Vectoriales)](#entorno-3-mongodb-catálogo-flexible-y-embeddings-vectoriales)
6. [Despliegue en la Nube (Render / Railway / MongoDB Atlas)](#-despliegue-en-la-nube-render--railway--mongodb-atlas)
7. [Cobertura de Retos Técnicos](#-cobertura-de-retos-técnicos)
8. [Equipo de Desarrollo](#-equipo-de-desarrollo)

---

## 🎯 Descripción del Proyecto

**Manos de Sucre** es una plataforma integral de gestión de datos diseñada para fortalecer la producción y comercialización de artesanías elaboradas por talleres y artesanos del departamento de Sucre (Sampués, Morroa, Sincé, Sincelejo, entre otros).

### Problemáticas Resueltas
* **Control de Inventario Atómico:** Eliminación de actualizaciones manuales y prevención de sobreventas mediante transacciones ACID (`START TRANSACTION` / `COMMIT` / `ROLLBACK`), bloqueos pesimistas (`FOR UPDATE`) y disparadores (`TRIGGERS`).
* **Flexibilidad de Catálogo:** Manejo híbrido para atributos variables por tipo de pieza (ej. vueltas en Sombrero Vueltiao, flecos en Hamacas de Morroa, tallado en Madera) sin romper la Tercera Forma Normal (3FN).
* **Analítica Comercial:** Vistas y consultas gerenciales sobre rotación de inventario, técnicas más rentables, materias primas más demandadas y participación de ingresos por artesano.
* **Búsqueda Semántica:** Almacenamiento de representaciones vectoriales (*embeddings*) para recuperar artesanías a partir de descripciones en lenguaje natural.

---

## 🏗️ Arquitectura Multi-Paradigma

El sistema utiliza una arquitectura políglota donde cada motor cumple una función especializada:

| Tecnología | Rol en el Ecosistema | Artefactos Principales |
| :--- | :--- | :--- |
| **MySQL 8.0** | Base de datos transaccional inicial en **3FN** (33 tablas). | `ARTESANOS_BASE_3FN_PA.sql` |
| **PostgreSQL 15+** | Versión migrada y ampliada con rutinas `PL/pgSQL`, `JSONB`, roles `NOLOGIN` y `SECURITY DEFINER`. | `postgresql/ARTESANOS_BASE_3FN_PG.sql` |
| **MongoDB 6+** | Base de datos documental para fichas técnicas dinámicas, reseñas anidadas y vectores de búsqueda semántica. | `mongodb/artesanias_db_no_relacional.js` |

---

## 📂 Estructura del Repositorio

```text
manos-de-sucre/
├── ARTESANOS_BASE_3FN_PA.sql                              # Script completo para MySQL 8 (DDL, DML, DCL, TCL, Vistas, SP, Triggers)
├── postgresql/
│   └── ARTESANOS_BASE_3FN_PG.sql                          # Esquema y lógica migrada/ampliada a PostgreSQL
├── mongodb/
│   └── artesanias_db_no_relacional.js                     # Script de despliegue, validación de esquema y consultas en MongoDB
├── Manos de Sucre — Documentación técnica de la base de datos.pdf
├── Reporte_Revision_BD_Manos_de_Sucre.pdf
├── modelos_base_proyect (2).pdf
└── README.md
```

---

## 🛠️ Requisitos Previos

Para ejecutar localmente todos los componentes del proyecto, asegúrate de contar con:

* **MySQL Server 8.0+** y **MySQL Workbench** (o cliente CLI `mysql`).
* **PostgreSQL 15+** y **pgAdmin 4** (o cliente CLI `psql`).
* **MongoDB Community Server 6.0+** (o cuenta gratuita en **MongoDB Atlas**) y **MongoDB Shell (`mongosh`)** / **MongoDB Compass**.

---

## 🚀 Guía de Ejecución Paso a Paso

### Entorno 1: MySQL 8.0 (Modelo Relacional Base)

Este entorno contiene la base de datos `artesanias_db` normalizada en 3FN, junto con las pruebas de los retos DDL, DML, DCL, TCL y objetos programables.

1. **Iniciar sesión en MySQL como administrador (`root`):**
   ```bash
   mysql -u root -p
   ```

2. **Ejecutar el script principal:**
   Desde la terminal:
   ```bash
   mysql -u root -p < ARTESANOS_BASE_3FN_PA.sql
   ```
   *O desde **MySQL Workbench**:*
   * Abre el archivo `ARTESANOS_BASE_3FN_PA.sql` (`File > Open SQL Script...`).
   * Presiona el ícono del rayo amarillo (**Execute the selected portion or everything**, `Ctrl + Shift + Enter`).

3. **Verificar la creación de objetos:**
   ```sql
   USE artesanias_db;
   SHOW TABLES;
   SHOW PROCEDURE STATUS WHERE Db = 'artesanias_db';
   SHOW FUNCTION STATUS WHERE Db = 'artesanias_db';
   SHOW TRIGGERS FROM artesanias_db;
   ```

4. **Probar el flujo de compra atómica (TCL + Procedimiento Almacenado):**
   ```sql
   -- Agregar producto al carrito del cliente 2
   CALL sp_agregar_item_carrito(2, 2, 1);

   -- Procesar compra integral con control de stock y pago
   CALL sp_procesar_compra_artesanal_integral(2, 2, 1, @id_pedido, @codigo, @mensaje);
   SELECT @id_pedido AS pedido_generado, @codigo AS estado, @mensaje AS detalle;
   ```
   *(Código `0` indica compra exitosa con descuento automático de stock y registro en movimientos de inventario).*

---

### Entorno 2: PostgreSQL 15+ (Modelo Ampliado y Migrado)

Este entorno adapta el esquema de MySQL a PostgreSQL incorporando `GENERATED BY DEFAULT AS IDENTITY`, tipos `JSONB`, manejo de excepciones en `PL/pgSQL` y seguridad basada en roles (`SECURITY DEFINER`).

1. **Crear la base de datos en PostgreSQL:**
   ```bash
   psql -U postgres -c "CREATE DATABASE artesanias_db;"
   ```

2. **Ejecutar el script de migración y despliegue:**
   ```bash
   psql -U postgres -d artesanias_db -f postgresql/ARTESANOS_BASE_3FN_PG.sql
   ```
   *(También puedes abrir `postgresql/ARTESANOS_BASE_3FN_PG.sql` desde la herramienta Query Tool de **pgAdmin 4** y ejecutarlo).*

3. **Validar la migración y las pruebas automatizadas:**
   ```sql
   -- Verificar tablas migradas en el esquema public
   SELECT table_name FROM information_schema.tables WHERE table_schema = 'public';

   -- Consultar vistas de negocio y KPIs
   SELECT * FROM v_catalogo_artesanal_disponible;
   SELECT * FROM v_resumen_ventas_artesanos;
   SELECT * FROM v_kpi_rotacion_inventario;

   -- Probar funciones escalares
   SELECT fn_consultar_stock_artesania(1);
   SELECT fn_porcentaje_participacion_artesano(1);
   SELECT fn_calcular_flete_pedido(1, 300000);
   ```

4. **Validar seguridad y control de acceso (DCL):**
   ```sql
   -- Verificar roles creados
   SELECT rolname FROM pg_roles WHERE rolname LIKE 'rol_%';
   ```

---

### Entorno 3: MongoDB (Catálogo Flexible y Embeddings Vectoriales)

Este script despliega la base de datos documental `manos_de_sucre_nosql` con reglas de validación JSON Schema, documentos anidados por categoría artesanal y la colección de búsquedas semánticas con vectores (*embeddings*).

1. **Conectarse mediante `mongosh` (local o Atlas):**
   ```bash
   mongosh "mongodb://localhost:27017"
   ```

2. **Ejecutar el script NoSQL:**
   ```bash
   mongosh "mongodb://localhost:27017" mongodb/artesanias_db_no_relacional.js
   ```
   *O dentro de la consola interactiva de `mongosh`:*
   ```javascript
   load("mongodb/artesanias_db_no_relacional.js")
   ```

3. **Ejecutar consultas de verificación en MongoDB:**
   ```javascript
   use manos_de_sucre_nosql;

   // Listar colecciones creadas
   show collections;

   // Consultar sombreros vueltiaos filtrando por atributos dinámicos anidados
   db.productos_catalogo.find({
     "categoria": "Tejeduría en Caña Flecha",
     "atributos_tecnicos.numero_vueltas": { $gte: 21 }
   }).pretty();

   // Consultar búsquedas semánticas y sus vectores registrados
   db.busquedas_semanticas.find({}, { texto_consulta: 1, metadatos_busqueda: 1 }).pretty();
   ```

---

## ☁️ Despliegue en la Nube (Render / Railway / MongoDB Atlas)

Si deseas desplegar la infraestructura en la nube (por ejemplo, **PostgreSQL en Render** y **MongoDB Atlas**):

1. **PostgreSQL en Render:**
   * Crea un nuevo servicio **PostgreSQL** en tu panel de Render.
   * Copia la **External Database URL** proporcionada por Render.
   * Ejecuta el script directamente hacia la nube desde tu terminal:
     ```bash
     psql "postgresql://USUARIO:PASSWORD@HOST.render.com/NOMBRE_BD" -f postgresql/ARTESANOS_BASE_3FN_PG.sql
     ```
2. **MongoDB Atlas:**
   * Crea un clúster gratuito (M0) en MongoDB Atlas y habilita el acceso IP (`0.0.0.0/0` para pruebas).
   * Copia tu cadena de conexión SRV y ejecuta:
     ```bash
     mongosh "mongodb+srv://USUARIO:PASSWORD@cluster.mongodb.net/manos_de_sucre_nosql" mongodb/artesanias_db_no_relacional.js
     ```

---

## ✅ Cobertura de Retos Técnicos

| Módulo | Implementación Destacada |
| :--- | :--- |
| **DDL e Índices** | Tabla `movimientos_inventario` con `CHECK (cantidad > 0)`, restricción de estados en `Producto`, `ON DELETE RESTRICT` en `Detalle_Pedido` e índice compuesto B-Tree `(id_producto, cantidad)`. |
| **DML (JOIN y Subconsultas)** | Reportes de fidelización, rentabilidad por técnica y materia prima (`> $50.000 COP`), detección de piezas sin ventas (`NOT EXISTS`), sello *Calidad y Preferencia* (`HAVING > AVG`) y subconsultas correlacionadas por técnica. |
| **DCL (Seguridad)** | Roles diferenciados (`rol_catalogo_publico`, `rol_gestor_ventas`, `rol_bodega_artesanal`, `rol_admin_artesanias`), principio de mínimo privilegio y revocación de `DELETE` verificada en diccionario de datos. |
| **TCL (Transacciones)** | Ventas atómicas (`START TRANSACTION` / `COMMIT`), anulación por falta de stock (`ROLLBACK`) y pedidos parciales de exportación con puntos de restauración (`SAVEPOINT sp_item1`). |
| **Objetos Programables** | Vistas de catálogo y rotación (`v_kpi_rotacion_inventario`), funciones (`fn_consultar_stock_artesania`, `fn_porcentaje_participacion_artesano`, `fn_calcular_flete_pedido`), procedimientos (`sp_procesar_compra_artesanal_integral`) y triggers de stock y auditoría de precios. |
| **NoSQL & Vectorial** | Esquema flexible en MongoDB para atributos heterogéneos y almacenamiento de *embeddings* para consultas semánticas en lenguaje natural. |
| **Migración SGBD** | Adaptación completa de MySQL 8 a PostgreSQL documentando diferencias de identidad, tipos (`ENUM` → `CHECK`, `JSON` → `JSONB`), delimitadores y manejo de errores. |

---

## 👥 Equipo de Desarrollo

Proyecto desarrollado para la asignatura **Bases de Datos** — Facultad de Ciencias Básicas, Ingenierías y Arquitectura (**CECAR**):

* **Karoll Dayana Romero Elías** — Líder de proyecto, análisis ODS 9 y calidad de datos
* **Gabriela Cristina Rivera Escobar** — Arquitecta relacional, modelado E-R, 3FN y DDL
* **Luis Alfonso Neira Álvarez** — Desarrollador SQL (DML, TCL, Vistas, Funciones, SP y Triggers)
* **Juan David Aguilar Cuiquillo** — Ingeniero de operaciones, seguridad DCL, nube y migración SGBD
* **Sebastián Mogollón Rueda** — Especialista NoSQL (MongoDB) y búsqueda semántica vectorial

**Docente:** María Angélica García Medina