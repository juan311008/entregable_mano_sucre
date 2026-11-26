DROP DATABASE IF EXISTS artesanias_db;
CREATE DATABASE artesanias_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE artesanias_db;

CREATE TABLE Departamento (
    id_departamento INT AUTO_INCREMENT PRIMARY KEY,
    nombre_departamento VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Municipio (
    id_municipio INT AUTO_INCREMENT PRIMARY KEY,
    nombre_municipio VARCHAR(100) NOT NULL,
    id_departamento INT NOT NULL,
    UNIQUE (nombre_municipio, id_departamento),
    FOREIGN KEY (id_departamento) REFERENCES Departamento(id_departamento)
);

CREATE TABLE Taller_Artesanal (
    id_taller INT AUTO_INCREMENT PRIMARY KEY,
    ubicacion VARCHAR(255) NOT NULL,
    capacidad_productiva INT NOT NULL CHECK (capacidad_productiva >= 0),
    id_municipio INT NOT NULL,
    FOREIGN KEY (id_municipio) REFERENCES Municipio(id_municipio)
);

CREATE TABLE Artesano (
    id_artesano INT AUTO_INCREMENT PRIMARY KEY,
    nombre_artesano VARCHAR(100) NOT NULL,
    apellido_artesano VARCHAR(100) NOT NULL,
    documento VARCHAR(20) UNIQUE NOT NULL,
    id_municipio_origen INT NOT NULL,
    id_taller INT,
    FOREIGN KEY (id_municipio_origen) REFERENCES Municipio(id_municipio),
    FOREIGN KEY (id_taller) REFERENCES Taller_Artesanal(id_taller)
);

CREATE TABLE Tecnica (
    id_tecnica INT AUTO_INCREMENT PRIMARY KEY,
    nombre_tecnica VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT
);

CREATE TABLE Artesano_Tecnica (
    id_artesano INT NOT NULL,
    id_tecnica INT NOT NULL,
    PRIMARY KEY (id_artesano, id_tecnica),
    FOREIGN KEY (id_artesano) REFERENCES Artesano(id_artesano) ON DELETE CASCADE,
    FOREIGN KEY (id_tecnica) REFERENCES Tecnica(id_tecnica) ON DELETE CASCADE
);

CREATE TABLE Feria (
    id_feria INT AUTO_INCREMENT PRIMARY KEY,
    nombre_feria VARCHAR(150) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    UNIQUE (nombre_feria, fecha_inicio),
    CHECK (fecha_fin >= fecha_inicio)
);

CREATE TABLE Participacion_Feria (
    id_feria INT NOT NULL,
    id_artesano INT NOT NULL,
    PRIMARY KEY (id_feria, id_artesano),
    FOREIGN KEY (id_feria) REFERENCES Feria(id_feria) ON DELETE CASCADE,
    FOREIGN KEY (id_artesano) REFERENCES Artesano(id_artesano) ON DELETE CASCADE
);

CREATE TABLE Categoria_Producto (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre_categoria VARCHAR(100) NOT NULL UNIQUE,
    descripcion_categoria TEXT
);

CREATE TABLE Producto (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre_producto VARCHAR(150) NOT NULL,
    precio_cop DECIMAL(12, 2) NOT NULL CHECK (precio_cop >= 0),
    stock_actual INT NOT NULL DEFAULT 0 CHECK (stock_actual >= 0),
    stock_minimo INT NOT NULL DEFAULT 5 CHECK (stock_minimo >= 0),
    estado_producto ENUM('Activo', 'Inactivo') NOT NULL DEFAULT 'Activo',
    id_categoria INT,
    id_artesano INT,
    id_tecnica INT,
    FOREIGN KEY (id_categoria) REFERENCES Categoria_Producto(id_categoria),
    FOREIGN KEY (id_artesano) REFERENCES Artesano(id_artesano),
    FOREIGN KEY (id_tecnica) REFERENCES Tecnica(id_tecnica)
);

CREATE TABLE Materia_Prima (
    id_materia INT AUTO_INCREMENT PRIMARY KEY,
    nombre_material VARCHAR(100) NOT NULL UNIQUE,
    tipo_fibra VARCHAR(100),
    descripcion TEXT
);

CREATE TABLE Producto_Materia_Prima (
    id_producto INT NOT NULL,
    id_materia INT NOT NULL,
    proporcion_uso VARCHAR(50),
    PRIMARY KEY (id_producto, id_materia),
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto) ON DELETE CASCADE,
    FOREIGN KEY (id_materia) REFERENCES Materia_Prima(id_materia) ON DELETE CASCADE
);

CREATE TABLE Atributo_Dinamico (
    id_atributo INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    nombre_atributo VARCHAR(50) NOT NULL,
    valor_atributo VARCHAR(100) NOT NULL,
    UNIQUE (id_producto, nombre_atributo),
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto) ON DELETE CASCADE
);

CREATE TABLE Inventario_Bodega (
    id_inventario INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT UNIQUE NOT NULL,
    ubicacion_bodega VARCHAR(100) NOT NULL,
    ultima_actualizacion DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
);

CREATE TABLE Movimiento_Inventario (
    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    tipo_movimiento ENUM('Entrada', 'Salida', 'Ajuste') NOT NULL,
    cantidad INT NOT NULL,
    fecha_movimiento DATETIME DEFAULT CURRENT_TIMESTAMP,
    observacion TEXT,
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
);

CREATE TABLE Cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre_cliente VARCHAR(100) NOT NULL,
    correo VARCHAR(150) UNIQUE NOT NULL,
    telefono VARCHAR(20)
);

CREATE TABLE Direccion_Envio (
    id_direccion INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    direccion_exacta VARCHAR(255) NOT NULL,
    id_municipio INT NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente) ON DELETE CASCADE,
    FOREIGN KEY (id_municipio) REFERENCES Municipio(id_municipio)
);

CREATE TABLE Carrito_Compras (
    id_carrito INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNIQUE NOT NULL,
    fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
);

CREATE TABLE Item_Carrito (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_carrito INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad_solicitada INT NOT NULL CHECK (cantidad_solicitada > 0),
    UNIQUE (id_carrito, id_producto),
    FOREIGN KEY (id_carrito) REFERENCES Carrito_Compras(id_carrito) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
);

CREATE TABLE Estado_Pedido (
    id_estado INT AUTO_INCREMENT PRIMARY KEY,
    nombre_estado VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_direccion INT NOT NULL,
    id_estado INT NOT NULL,
    fecha_pedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_direccion) REFERENCES Direccion_Envio(id_direccion),
    FOREIGN KEY (id_estado) REFERENCES Estado_Pedido(id_estado)
);

CREATE TABLE Metodo_Pago (
    id_metodo INT AUTO_INCREMENT PRIMARY KEY,
    tipo_pago VARCHAR(50) NOT NULL,
    pasarela VARCHAR(50) NOT NULL,
    UNIQUE (tipo_pago, pasarela)
);

CREATE TABLE Detalle_Pedido (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario_cop DECIMAL(12, 2) NOT NULL CHECK (precio_unitario_cop >= 0),
    UNIQUE (id_pedido, id_producto),
    FOREIGN KEY (id_pedido) REFERENCES Pedido(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
);

CREATE TABLE Transaccion_Pago (
    id_transaccion INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_metodo INT NOT NULL,
    fecha_pago DATETIME DEFAULT CURRENT_TIMESTAMP,
    estado_transaccion VARCHAR(50) NOT NULL,
    valor_pagado DECIMAL(12, 2) NOT NULL CHECK (valor_pagado >= 0),
    FOREIGN KEY (id_pedido) REFERENCES Pedido(id_pedido),
    FOREIGN KEY (id_metodo) REFERENCES Metodo_Pago(id_metodo)
);

CREATE TABLE Resena_Producto (
    id_resena INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    id_cliente INT NOT NULL,
    calificacion_estrellas INT CHECK (calificacion_estrellas BETWEEN 1 AND 5),
    comentarios TEXT,
    fecha_resena DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto),
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
);

CREATE TABLE Auditoria_Precios (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    precio_anterior_cop DECIMAL(12, 2),
    precio_nuevo_cop DECIMAL(12, 2),
    fecha_cambio DATETIME DEFAULT CURRENT_TIMESTAMP,
    usuario_db VARCHAR(50)
);

CREATE TABLE Auditoria_Artesano (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    id_artesano INT NOT NULL,
    fecha_cambio DATETIME DEFAULT CURRENT_TIMESTAMP,
    usuario_bd VARCHAR(50),
    detalle_cambio TEXT
);

CREATE TABLE Busqueda_Semantica (
    id_busqueda INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT,
    texto_consulta TEXT NOT NULL,
    embedding JSON,
    fecha_busqueda DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
);

CREATE TABLE Bitacora_Operacion (
    id_bitacora INT AUTO_INCREMENT PRIMARY KEY,
    tabla_afectada VARCHAR(64) NOT NULL,
    operacion ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    id_registro VARCHAR(100) NOT NULL,
    detalle TEXT,
    usuario_bd VARCHAR(100),
    fecha_operacion DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Alerta_Stock (
    id_alerta INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    stock_actual INT NOT NULL,
    stock_minimo INT NOT NULL,
    tipo_alerta ENUM('Stock bajo', 'Agotado') NOT NULL,
    fecha_alerta DATETIME DEFAULT CURRENT_TIMESTAMP,
    atendida BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
);

CREATE TABLE Registro_Consulta (
    id_registro INT AUTO_INCREMENT PRIMARY KEY,
    nombre_procedimiento VARCHAR(64) NOT NULL,
    parametro INT,
    usuario_bd VARCHAR(100),
    fecha_consulta DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Estadistica_Consulta (
    nombre_procedimiento VARCHAR(64) PRIMARY KEY,
    total_consultas INT NOT NULL DEFAULT 0,
    ultima_consulta DATETIME,
    ultimo_usuario VARCHAR(100)
);

DELIMITER //
-- FUNCIONES
CREATE FUNCTION fn_valor_inventario_producto(p_id_producto INT)
RETURNS DECIMAL(12, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12, 2);
    SELECT (precio_cop * stock_actual) INTO v_total
    FROM Producto
    WHERE id_producto = p_id_producto;
    RETURN IFNULL(v_total, 0.00);
END //

CREATE TRIGGER trg_auditoria_precio_producto
AFTER UPDATE ON Producto
FOR EACH ROW
BEGIN
    IF OLD.precio_cop <> NEW.precio_cop THEN
        INSERT INTO Auditoria_Precios (id_producto, precio_anterior_cop, precio_nuevo_cop, usuario_db)
        VALUES (OLD.id_producto, OLD.precio_cop, NEW.precio_cop, USER());
    END IF;
END //

CREATE PROCEDURE sp_registrar_departamento(
    IN  p_nombre VARCHAR(100),
    OUT p_id_departamento INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del departamento es obligatorio';
    END IF;
    IF EXISTS (SELECT 1 FROM Departamento WHERE nombre_departamento = TRIM(p_nombre)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El departamento ya existe';
    END IF;

    INSERT INTO Departamento (nombre_departamento) VALUES (TRIM(p_nombre));
    SET p_id_departamento = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_registrar_municipio(
    IN  p_nombre VARCHAR(100),
    IN  p_id_departamento INT,
    OUT p_id_municipio INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del municipio es obligatorio';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Departamento WHERE id_departamento = p_id_departamento) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El departamento no existe';
    END IF;
    IF EXISTS (SELECT 1 FROM Municipio
               WHERE nombre_municipio = TRIM(p_nombre) AND id_departamento = p_id_departamento) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El municipio ya existe en ese departamento';
    END IF;

    INSERT INTO Municipio (nombre_municipio, id_departamento) VALUES (TRIM(p_nombre), p_id_departamento);
    SET p_id_municipio = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_registrar_taller(
    IN  p_ubicacion VARCHAR(255),
    IN  p_capacidad_productiva INT,
    IN  p_id_municipio INT,
    OUT p_id_taller INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_ubicacion IS NULL OR TRIM(p_ubicacion) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ubicación del taller es obligatoria';
    END IF;
    IF p_capacidad_productiva IS NULL OR p_capacidad_productiva < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La capacidad productiva debe ser mayor o igual a 0';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Municipio WHERE id_municipio = p_id_municipio) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El municipio no existe';
    END IF;

    INSERT INTO Taller_Artesanal (ubicacion, capacidad_productiva, id_municipio)
    VALUES (TRIM(p_ubicacion), p_capacidad_productiva, p_id_municipio);
    SET p_id_taller = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_actualizar_taller(
    IN p_id_taller INT,
    IN p_ubicacion VARCHAR(255),
    IN p_capacidad_productiva INT,
    IN p_id_municipio INT
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Taller_Artesanal WHERE id_taller = p_id_taller) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El taller no existe';
    END IF;
    IF p_ubicacion IS NULL OR TRIM(p_ubicacion) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ubicación del taller es obligatoria';
    END IF;
    IF p_capacidad_productiva IS NULL OR p_capacidad_productiva < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La capacidad productiva debe ser mayor o igual a 0';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Municipio WHERE id_municipio = p_id_municipio) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El municipio no existe';
    END IF;

    UPDATE Taller_Artesanal
    SET ubicacion = TRIM(p_ubicacion),
        capacidad_productiva = p_capacidad_productiva,
        id_municipio = p_id_municipio
    WHERE id_taller = p_id_taller;
END //

CREATE PROCEDURE sp_registrar_artesano(
    IN  p_nombre VARCHAR(100),
    IN  p_apellido VARCHAR(100),
    IN  p_documento VARCHAR(20),
    IN  p_id_municipio_origen INT,
    IN  p_id_taller INT,
    OUT p_id_artesano INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_nombre IS NULL OR TRIM(p_nombre) = '' OR p_apellido IS NULL OR TRIM(p_apellido) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nombre y apellido del artesano son obligatorios';
    END IF;
    IF p_documento IS NULL OR TRIM(p_documento) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El documento del artesano es obligatorio';
    END IF;
    IF EXISTS (SELECT 1 FROM Artesano WHERE documento = TRIM(p_documento)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe un artesano con ese documento';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Municipio WHERE id_municipio = p_id_municipio_origen) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El municipio de origen no existe';
    END IF;
    IF p_id_taller IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Taller_Artesanal WHERE id_taller = p_id_taller) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El taller no existe';
    END IF;

    START TRANSACTION;
        INSERT INTO Artesano (nombre_artesano, apellido_artesano, documento, id_municipio_origen, id_taller)
        VALUES (TRIM(p_nombre), TRIM(p_apellido), TRIM(p_documento), p_id_municipio_origen, p_id_taller);
        SET p_id_artesano = LAST_INSERT_ID();

        INSERT INTO Auditoria_Artesano (id_artesano, usuario_bd, detalle_cambio)
        VALUES (p_id_artesano, USER(),
                CONCAT('Alta de artesano: ', TRIM(p_nombre), ' ', TRIM(p_apellido),
                       ' (doc ', TRIM(p_documento), ')'));
    COMMIT;
END //

CREATE PROCEDURE sp_actualizar_artesano(
    IN p_id_artesano INT,
    IN p_nombre VARCHAR(100),
    IN p_apellido VARCHAR(100),
    IN p_id_municipio_origen INT,
    IN p_id_taller INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_nombre VARCHAR(100);
    DECLARE v_apellido VARCHAR(100);
    DECLARE v_municipio INT;
    DECLARE v_taller INT;
    DECLARE v_detalle TEXT DEFAULT '';

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_nombre IS NULL OR TRIM(p_nombre) = '' OR p_apellido IS NULL OR TRIM(p_apellido) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nombre y apellido del artesano son obligatorios';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Municipio WHERE id_municipio = p_id_municipio_origen) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El municipio de origen no existe';
    END IF;
    IF p_id_taller IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Taller_Artesanal WHERE id_taller = p_id_taller) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El taller no existe';
    END IF;

    START TRANSACTION;
        SELECT nombre_artesano, apellido_artesano, id_municipio_origen, id_taller
          INTO v_nombre, v_apellido, v_municipio, v_taller
        FROM Artesano
        WHERE id_artesano = p_id_artesano
        FOR UPDATE;

        IF v_nombre IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El artesano no existe';
        END IF;

        IF v_nombre <> TRIM(p_nombre) THEN
            SET v_detalle = CONCAT(v_detalle, 'nombre: ', v_nombre, ' -> ', TRIM(p_nombre), '; ');
        END IF;
        IF v_apellido <> TRIM(p_apellido) THEN
            SET v_detalle = CONCAT(v_detalle, 'apellido: ', v_apellido, ' -> ', TRIM(p_apellido), '; ');
        END IF;
        IF v_municipio <> p_id_municipio_origen THEN
            SET v_detalle = CONCAT(v_detalle, 'municipio: ', v_municipio, ' -> ', p_id_municipio_origen, '; ');
        END IF;
        IF NOT (v_taller <=> p_id_taller) THEN
            SET v_detalle = CONCAT(v_detalle, 'taller: ', IFNULL(v_taller, 'ninguno'), ' -> ',
                                   IFNULL(p_id_taller, 'ninguno'), '; ');
        END IF;

        IF v_detalle <> '' THEN
            UPDATE Artesano
            SET nombre_artesano = TRIM(p_nombre),
                apellido_artesano = TRIM(p_apellido),
                id_municipio_origen = p_id_municipio_origen,
                id_taller = p_id_taller
            WHERE id_artesano = p_id_artesano;

            INSERT INTO Auditoria_Artesano (id_artesano, usuario_bd, detalle_cambio)
            VALUES (p_id_artesano, USER(), CONCAT('Actualización: ', v_detalle));
        END IF;
    COMMIT;
END //

CREATE PROCEDURE sp_registrar_tecnica(
    IN  p_nombre VARCHAR(100),
    IN  p_descripcion TEXT,
    OUT p_id_tecnica INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de la técnica es obligatorio';
    END IF;
    IF EXISTS (SELECT 1 FROM Tecnica WHERE nombre_tecnica = TRIM(p_nombre)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La técnica ya existe';
    END IF;

    INSERT INTO Tecnica (nombre_tecnica, descripcion) VALUES (TRIM(p_nombre), p_descripcion);
    SET p_id_tecnica = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_asignar_tecnica_artesano(
    IN p_id_artesano INT,
    IN p_id_tecnica INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM Artesano WHERE id_artesano = p_id_artesano) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El artesano no existe';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Tecnica WHERE id_tecnica = p_id_tecnica) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La técnica no existe';
    END IF;
    IF EXISTS (SELECT 1 FROM Artesano_Tecnica WHERE id_artesano = p_id_artesano AND id_tecnica = p_id_tecnica) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El artesano ya tiene asignada esa técnica';
    END IF;

    START TRANSACTION;
        INSERT INTO Artesano_Tecnica (id_artesano, id_tecnica) VALUES (p_id_artesano, p_id_tecnica);
        INSERT INTO Auditoria_Artesano (id_artesano, usuario_bd, detalle_cambio)
        VALUES (p_id_artesano, USER(), CONCAT('Técnica asignada: ', p_id_tecnica));
    COMMIT;
END //

CREATE PROCEDURE sp_quitar_tecnica_artesano(
    IN p_id_artesano INT,
    IN p_id_tecnica INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM Artesano_Tecnica WHERE id_artesano = p_id_artesano AND id_tecnica = p_id_tecnica) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El artesano no tiene asignada esa técnica';
    END IF;

    START TRANSACTION;
        DELETE FROM Artesano_Tecnica WHERE id_artesano = p_id_artesano AND id_tecnica = p_id_tecnica;
        INSERT INTO Auditoria_Artesano (id_artesano, usuario_bd, detalle_cambio)
        VALUES (p_id_artesano, USER(), CONCAT('Técnica retirada: ', p_id_tecnica));
    COMMIT;
END //

CREATE PROCEDURE sp_registrar_feria(
    IN  p_nombre VARCHAR(150),
    IN  p_fecha_inicio DATE,
    IN  p_fecha_fin DATE,
    OUT p_id_feria INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de la feria es obligatorio';
    END IF;
    IF p_fecha_inicio IS NULL OR p_fecha_fin IS NULL OR p_fecha_fin < p_fecha_inicio THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fechas de la feria inválidas (fin debe ser >= inicio)';
    END IF;
    IF EXISTS (SELECT 1 FROM Feria WHERE nombre_feria = TRIM(p_nombre) AND fecha_inicio = p_fecha_inicio) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe esa feria en esa fecha de inicio';
    END IF;

    INSERT INTO Feria (nombre_feria, fecha_inicio, fecha_fin)
    VALUES (TRIM(p_nombre), p_fecha_inicio, p_fecha_fin);
    SET p_id_feria = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_inscribir_artesano_feria(
    IN p_id_feria INT,
    IN p_id_artesano INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_fin DATE;

    SELECT fecha_fin INTO v_fin FROM Feria WHERE id_feria = p_id_feria;
    IF v_fin IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La feria no existe';
    END IF;
    IF v_fin < CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La feria ya terminó; no admite inscripciones';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Artesano WHERE id_artesano = p_id_artesano) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El artesano no existe';
    END IF;
    IF EXISTS (SELECT 1 FROM Participacion_Feria WHERE id_feria = p_id_feria AND id_artesano = p_id_artesano) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El artesano ya está inscrito en esa feria';
    END IF;

    INSERT INTO Participacion_Feria (id_feria, id_artesano) VALUES (p_id_feria, p_id_artesano);
END //

CREATE PROCEDURE sp_retirar_artesano_feria(
    IN p_id_feria INT,
    IN p_id_artesano INT
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Participacion_Feria WHERE id_feria = p_id_feria AND id_artesano = p_id_artesano) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El artesano no está inscrito en esa feria';
    END IF;

    DELETE FROM Participacion_Feria WHERE id_feria = p_id_feria AND id_artesano = p_id_artesano;
END //

CREATE PROCEDURE sp_registrar_categoria(
    IN  p_nombre VARCHAR(100),
    IN  p_descripcion TEXT,
    OUT p_id_categoria INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de la categoría es obligatorio';
    END IF;
    IF EXISTS (SELECT 1 FROM Categoria_Producto WHERE nombre_categoria = TRIM(p_nombre)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La categoría ya existe';
    END IF;

    INSERT INTO Categoria_Producto (nombre_categoria, descripcion_categoria)
    VALUES (TRIM(p_nombre), p_descripcion);
    SET p_id_categoria = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_registrar_materia_prima(
    IN  p_nombre VARCHAR(100),
    IN  p_tipo_fibra VARCHAR(100),
    IN  p_descripcion TEXT,
    OUT p_id_materia INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de la materia prima es obligatorio';
    END IF;
    IF EXISTS (SELECT 1 FROM Materia_Prima WHERE nombre_material = TRIM(p_nombre)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La materia prima ya existe';
    END IF;

    INSERT INTO Materia_Prima (nombre_material, tipo_fibra, descripcion)
    VALUES (TRIM(p_nombre), p_tipo_fibra, p_descripcion);
    SET p_id_materia = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_registrar_producto_completo(
    IN  p_nombre VARCHAR(150),
    IN  p_precio DECIMAL(12,2),
    IN  p_stock INT,
    IN  p_stock_min INT,
    IN  p_id_categoria INT,
    IN  p_bodega VARCHAR(100),
    OUT p_id_producto INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del producto es obligatorio';
    END IF;
    IF p_precio IS NULL OR p_precio < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio debe ser mayor o igual a 0';
    END IF;
    IF p_stock IS NULL OR p_stock < 0 OR p_stock_min IS NULL OR p_stock_min < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock y stock mínimo deben ser mayores o iguales a 0';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Categoria_Producto WHERE id_categoria = p_id_categoria) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La categoría no existe';
    END IF;
    IF p_bodega IS NULL OR TRIM(p_bodega) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ubicación en bodega es obligatoria';
    END IF;

    START TRANSACTION;
        INSERT INTO Producto (nombre_producto, precio_cop, stock_actual, stock_minimo, id_categoria)
        VALUES (TRIM(p_nombre), p_precio, p_stock, p_stock_min, p_id_categoria);
        SET p_id_producto = LAST_INSERT_ID();

        INSERT INTO Inventario_Bodega (id_producto, ubicacion_bodega)
        VALUES (p_id_producto, TRIM(p_bodega));

        IF p_stock > 0 THEN
            INSERT INTO Movimiento_Inventario (id_producto, tipo_movimiento, cantidad, observacion)
            VALUES (p_id_producto, 'Entrada', p_stock, 'Stock inicial al registrar el producto');
        END IF;
    COMMIT;
END //

CREATE PROCEDURE sp_actualizar_producto(
    IN p_id_producto INT,
    IN p_nombre VARCHAR(150),
    IN p_stock_min INT,
    IN p_id_categoria INT
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Producto WHERE id_producto = p_id_producto) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
    END IF;
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del producto es obligatorio';
    END IF;
    IF p_stock_min IS NULL OR p_stock_min < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El stock mínimo debe ser mayor o igual a 0';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Categoria_Producto WHERE id_categoria = p_id_categoria) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La categoría no existe';
    END IF;

    UPDATE Producto
    SET nombre_producto = TRIM(p_nombre),
        stock_minimo = p_stock_min,
        id_categoria = p_id_categoria
    WHERE id_producto = p_id_producto;
END //

CREATE PROCEDURE sp_cambiar_precio_producto(
    IN p_id_producto INT,
    IN p_nuevo_precio DECIMAL(12,2)
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Producto WHERE id_producto = p_id_producto) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
    END IF;
    IF p_nuevo_precio IS NULL OR p_nuevo_precio < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio debe ser mayor o igual a 0';
    END IF;

    UPDATE Producto SET precio_cop = p_nuevo_precio WHERE id_producto = p_id_producto;
END //

CREATE PROCEDURE sp_cambiar_estado_producto(
    IN p_id_producto INT,
    IN p_estado VARCHAR(10)
)
SQL SECURITY DEFINER
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM Producto WHERE id_producto = p_id_producto) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
    END IF;
    IF p_estado NOT IN ('Activo', 'Inactivo') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Estado inválido: use Activo o Inactivo';
    END IF;

    START TRANSACTION;
        UPDATE Producto SET estado_producto = p_estado WHERE id_producto = p_id_producto;
        IF p_estado = 'Inactivo' THEN
            DELETE FROM Item_Carrito WHERE id_producto = p_id_producto;
        END IF;
    COMMIT;
END //

CREATE PROCEDURE sp_asignar_materia_prima_producto(
    IN p_id_producto INT,
    IN p_id_materia INT,
    IN p_proporcion_uso VARCHAR(50)
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Producto WHERE id_producto = p_id_producto) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Materia_Prima WHERE id_materia = p_id_materia) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La materia prima no existe';
    END IF;

    INSERT INTO Producto_Materia_Prima (id_producto, id_materia, proporcion_uso)
    VALUES (p_id_producto, p_id_materia, p_proporcion_uso)
    ON DUPLICATE KEY UPDATE proporcion_uso = VALUES(proporcion_uso);
END //

CREATE PROCEDURE sp_quitar_materia_prima_producto(
    IN p_id_producto INT,
    IN p_id_materia INT
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Producto_Materia_Prima
                   WHERE id_producto = p_id_producto AND id_materia = p_id_materia) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no usa esa materia prima';
    END IF;

    DELETE FROM Producto_Materia_Prima WHERE id_producto = p_id_producto AND id_materia = p_id_materia;
END //

CREATE PROCEDURE sp_definir_atributo_producto(
    IN p_id_producto INT,
    IN p_nombre_atributo VARCHAR(50),
    IN p_valor_atributo VARCHAR(100)
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Producto WHERE id_producto = p_id_producto) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
    END IF;
    IF p_nombre_atributo IS NULL OR TRIM(p_nombre_atributo) = ''
       OR p_valor_atributo IS NULL OR TRIM(p_valor_atributo) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nombre y valor del atributo son obligatorios';
    END IF;

    INSERT INTO Atributo_Dinamico (id_producto, nombre_atributo, valor_atributo)
    VALUES (p_id_producto, LOWER(TRIM(p_nombre_atributo)), TRIM(p_valor_atributo))
    ON DUPLICATE KEY UPDATE valor_atributo = VALUES(valor_atributo);
END //

CREATE PROCEDURE sp_eliminar_atributo_producto(
    IN p_id_producto INT,
    IN p_nombre_atributo VARCHAR(50)
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Atributo_Dinamico
                   WHERE id_producto = p_id_producto AND nombre_atributo = LOWER(TRIM(p_nombre_atributo))) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no tiene ese atributo';
    END IF;

    DELETE FROM Atributo_Dinamico
    WHERE id_producto = p_id_producto AND nombre_atributo = LOWER(TRIM(p_nombre_atributo));
END //

CREATE PROCEDURE sp_actualizar_ubicacion_bodega(
    IN p_id_producto INT,
    IN p_ubicacion VARCHAR(100)
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Producto WHERE id_producto = p_id_producto) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
    END IF;
    IF p_ubicacion IS NULL OR TRIM(p_ubicacion) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ubicación en bodega es obligatoria';
    END IF;

    INSERT INTO Inventario_Bodega (id_producto, ubicacion_bodega)
    VALUES (p_id_producto, TRIM(p_ubicacion))
    ON DUPLICATE KEY UPDATE ubicacion_bodega = VALUES(ubicacion_bodega),
                            ultima_actualizacion = CURRENT_TIMESTAMP;
END //

CREATE PROCEDURE sp_registrar_entrada_inventario(
    IN p_id_producto INT,
    IN p_cantidad INT,
    IN p_observacion TEXT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_existe INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad de entrada debe ser mayor que 0';
    END IF;

    START TRANSACTION;
        SELECT COUNT(*) INTO v_existe FROM Producto WHERE id_producto = p_id_producto FOR UPDATE;
        IF v_existe = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
        END IF;

        UPDATE Producto SET stock_actual = stock_actual + p_cantidad WHERE id_producto = p_id_producto;

        INSERT INTO Movimiento_Inventario (id_producto, tipo_movimiento, cantidad, observacion)
        VALUES (p_id_producto, 'Entrada', p_cantidad, IFNULL(p_observacion, 'Entrada desde taller'));

        UPDATE Inventario_Bodega SET ultima_actualizacion = CURRENT_TIMESTAMP WHERE id_producto = p_id_producto;
    COMMIT;
END //

CREATE PROCEDURE sp_registrar_ajuste_inventario(
    IN p_id_producto INT,
    IN p_cantidad INT,
    IN p_observacion TEXT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_stock INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_cantidad IS NULL OR p_cantidad = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad del ajuste no puede ser 0';
    END IF;
    IF p_observacion IS NULL OR TRIM(p_observacion) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Todo ajuste debe indicar el motivo';
    END IF;

    START TRANSACTION;
        SELECT stock_actual INTO v_stock FROM Producto WHERE id_producto = p_id_producto FOR UPDATE;
        IF v_stock IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
        END IF;
        IF v_stock + p_cantidad < 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El ajuste dejaría el stock en negativo';
        END IF;

        UPDATE Producto SET stock_actual = stock_actual + p_cantidad WHERE id_producto = p_id_producto;

        INSERT INTO Movimiento_Inventario (id_producto, tipo_movimiento, cantidad, observacion)
        VALUES (p_id_producto, 'Ajuste', p_cantidad, TRIM(p_observacion));

        UPDATE Inventario_Bodega SET ultima_actualizacion = CURRENT_TIMESTAMP WHERE id_producto = p_id_producto;
    COMMIT;
END //

CREATE PROCEDURE sp_registrar_cliente(
    IN  p_nombre VARCHAR(100),
    IN  p_correo VARCHAR(150),
    IN  p_telefono VARCHAR(20),
    OUT p_id_cliente INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del cliente es obligatorio';
    END IF;
    IF p_correo IS NULL OR LOWER(TRIM(p_correo)) NOT LIKE '%_@_%._%' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El correo del cliente no es válido';
    END IF;
    IF EXISTS (SELECT 1 FROM Cliente WHERE correo = LOWER(TRIM(p_correo))) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe un cliente con ese correo';
    END IF;

    START TRANSACTION;
        INSERT INTO Cliente (nombre_cliente, correo, telefono)
        VALUES (TRIM(p_nombre), LOWER(TRIM(p_correo)), p_telefono);
        SET p_id_cliente = LAST_INSERT_ID();

        INSERT INTO Carrito_Compras (id_cliente) VALUES (p_id_cliente);
    COMMIT;
END //

CREATE PROCEDURE sp_actualizar_cliente(
    IN p_id_cliente INT,
    IN p_nombre VARCHAR(100),
    IN p_correo VARCHAR(150),
    IN p_telefono VARCHAR(20)
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Cliente WHERE id_cliente = p_id_cliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cliente no existe';
    END IF;
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del cliente es obligatorio';
    END IF;
    IF p_correo IS NULL OR LOWER(TRIM(p_correo)) NOT LIKE '%_@_%._%' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El correo del cliente no es válido';
    END IF;
    IF EXISTS (SELECT 1 FROM Cliente WHERE correo = LOWER(TRIM(p_correo)) AND id_cliente <> p_id_cliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ese correo ya pertenece a otro cliente';
    END IF;

    UPDATE Cliente
    SET nombre_cliente = TRIM(p_nombre),
        correo = LOWER(TRIM(p_correo)),
        telefono = p_telefono
    WHERE id_cliente = p_id_cliente;
END //

CREATE PROCEDURE sp_registrar_direccion_envio(
    IN  p_id_cliente INT,
    IN  p_direccion_exacta VARCHAR(255),
    IN  p_id_municipio INT,
    OUT p_id_direccion INT
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Cliente WHERE id_cliente = p_id_cliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cliente no existe';
    END IF;
    IF p_direccion_exacta IS NULL OR TRIM(p_direccion_exacta) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La dirección es obligatoria';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Municipio WHERE id_municipio = p_id_municipio) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El municipio no existe';
    END IF;

    INSERT INTO Direccion_Envio (id_cliente, direccion_exacta, id_municipio)
    VALUES (p_id_cliente, TRIM(p_direccion_exacta), p_id_municipio);
    SET p_id_direccion = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_agregar_item_carrito(
    IN p_id_cliente INT,
    IN p_id_producto INT,
    IN p_cantidad INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_id_carrito INT;
    DECLARE v_stock INT;
    DECLARE v_estado VARCHAR(10);
    DECLARE v_en_carrito INT DEFAULT 0;

    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad debe ser mayor que 0';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Cliente WHERE id_cliente = p_id_cliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cliente no existe';
    END IF;

    SELECT stock_actual, estado_producto INTO v_stock, v_estado
    FROM Producto WHERE id_producto = p_id_producto;
    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
    END IF;
    IF v_estado <> 'Activo' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no está disponible para la venta';
    END IF;

    INSERT IGNORE INTO Carrito_Compras (id_cliente) VALUES (p_id_cliente);
    SELECT id_carrito INTO v_id_carrito FROM Carrito_Compras WHERE id_cliente = p_id_cliente;

    SELECT IFNULL(SUM(cantidad_solicitada), 0) INTO v_en_carrito
    FROM Item_Carrito WHERE id_carrito = v_id_carrito AND id_producto = p_id_producto;

    IF v_en_carrito + p_cantidad > v_stock THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente para la cantidad solicitada';
    END IF;

    INSERT INTO Item_Carrito (id_carrito, id_producto, cantidad_solicitada)
    VALUES (v_id_carrito, p_id_producto, p_cantidad)
    ON DUPLICATE KEY UPDATE cantidad_solicitada = cantidad_solicitada + VALUES(cantidad_solicitada);
END //

CREATE PROCEDURE sp_actualizar_item_carrito(
    IN p_id_cliente INT,
    IN p_id_producto INT,
    IN p_cantidad INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_id_carrito INT;
    DECLARE v_stock INT;

    SELECT id_carrito INTO v_id_carrito FROM Carrito_Compras WHERE id_cliente = p_id_cliente;
    IF v_id_carrito IS NULL OR NOT EXISTS (SELECT 1 FROM Item_Carrito
                                           WHERE id_carrito = v_id_carrito AND id_producto = p_id_producto) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no está en el carrito del cliente';
    END IF;
    IF p_cantidad IS NULL OR p_cantidad < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad no puede ser negativa';
    END IF;

    IF p_cantidad = 0 THEN
        DELETE FROM Item_Carrito WHERE id_carrito = v_id_carrito AND id_producto = p_id_producto;
    ELSE
        SELECT stock_actual INTO v_stock FROM Producto WHERE id_producto = p_id_producto;
        IF p_cantidad > v_stock THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente para la cantidad solicitada';
        END IF;
        UPDATE Item_Carrito SET cantidad_solicitada = p_cantidad
        WHERE id_carrito = v_id_carrito AND id_producto = p_id_producto;
    END IF;
END //

CREATE PROCEDURE sp_quitar_item_carrito(
    IN p_id_cliente INT,
    IN p_id_producto INT
)
SQL SECURITY DEFINER
BEGIN
    CALL sp_actualizar_item_carrito(p_id_cliente, p_id_producto, 0);
END //

CREATE PROCEDURE sp_vaciar_carrito(
    IN p_id_cliente INT
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Cliente WHERE id_cliente = p_id_cliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cliente no existe';
    END IF;

    DELETE ic FROM Item_Carrito ic
    JOIN Carrito_Compras cc ON cc.id_carrito = ic.id_carrito
    WHERE cc.id_cliente = p_id_cliente;
END //

CREATE PROCEDURE sp_registrar_estado_pedido(
    IN  p_nombre VARCHAR(50),
    OUT p_id_estado INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del estado es obligatorio';
    END IF;
    IF EXISTS (SELECT 1 FROM Estado_Pedido WHERE nombre_estado = TRIM(p_nombre)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El estado de pedido ya existe';
    END IF;

    INSERT INTO Estado_Pedido (nombre_estado) VALUES (TRIM(p_nombre));
    SET p_id_estado = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_registrar_metodo_pago(
    IN  p_tipo_pago VARCHAR(50),
    IN  p_pasarela VARCHAR(50),
    OUT p_id_metodo INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_tipo_pago IS NULL OR TRIM(p_tipo_pago) = '' OR p_pasarela IS NULL OR TRIM(p_pasarela) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo de pago y pasarela son obligatorios';
    END IF;
    IF EXISTS (SELECT 1 FROM Metodo_Pago WHERE tipo_pago = TRIM(p_tipo_pago) AND pasarela = TRIM(p_pasarela)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El método de pago ya existe';
    END IF;

    INSERT INTO Metodo_Pago (tipo_pago, pasarela) VALUES (TRIM(p_tipo_pago), TRIM(p_pasarela));
    SET p_id_metodo = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_crear_cabecera_pedido(
    IN  p_id_direccion INT,
    OUT p_id_pedido INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_id_pendiente INT;

    IF NOT EXISTS (SELECT 1 FROM Direccion_Envio WHERE id_direccion = p_id_direccion) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La dirección de envío no existe';
    END IF;

    SELECT id_estado INTO v_id_pendiente FROM Estado_Pedido WHERE nombre_estado = 'Pendiente';
    IF v_id_pendiente IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No está configurado el estado Pendiente';
    END IF;

    INSERT INTO Pedido (id_direccion, id_estado) VALUES (p_id_direccion, v_id_pendiente);
    SET p_id_pedido = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_agregar_item_artesanal(
    IN p_id_pedido INT,
    IN p_id_producto INT,
    IN p_cantidad INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_estado_pedido VARCHAR(50);
    DECLARE v_stock INT;
    DECLARE v_precio DECIMAL(12,2);
    DECLARE v_estado_prod VARCHAR(10);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad debe ser mayor que 0';
    END IF;

    START TRANSACTION;
        SELECT ep.nombre_estado INTO v_estado_pedido
        FROM Pedido p JOIN Estado_Pedido ep ON ep.id_estado = p.id_estado
        WHERE p.id_pedido = p_id_pedido
        FOR UPDATE;

        IF v_estado_pedido IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pedido no existe';
        END IF;
        IF v_estado_pedido <> 'Pendiente' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se pueden agregar productos a pedidos Pendientes';
        END IF;

        SELECT stock_actual, precio_cop, estado_producto INTO v_stock, v_precio, v_estado_prod
        FROM Producto WHERE id_producto = p_id_producto
        FOR UPDATE;

        IF v_estado_prod IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
        END IF;
        IF v_estado_prod <> 'Activo' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no está disponible para la venta';
        END IF;
        IF v_stock < p_cantidad THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente para confirmar la venta';
        END IF;

        INSERT INTO Detalle_Pedido (id_pedido, id_producto, cantidad, precio_unitario_cop)
        VALUES (p_id_pedido, p_id_producto, p_cantidad, v_precio)
        ON DUPLICATE KEY UPDATE cantidad = cantidad + VALUES(cantidad);

        UPDATE Producto SET stock_actual = stock_actual - p_cantidad WHERE id_producto = p_id_producto;

        INSERT INTO Movimiento_Inventario (id_producto, tipo_movimiento, cantidad, observacion)
        VALUES (p_id_producto, 'Salida', p_cantidad, CONCAT('Venta - pedido #', p_id_pedido));
    COMMIT;
END //

CREATE PROCEDURE sp_procesar_compra_artesanal_integral(
    IN  p_id_cliente INT,
    IN  p_id_direccion INT,
    IN  p_id_metodo INT,
    OUT p_id_pedido INT,
    OUT p_codigo_respuesta INT,
    OUT p_mensaje VARCHAR(255)
)
SQL SECURITY DEFINER
proc: BEGIN
    DECLARE v_id_carrito INT;
    DECLARE v_items INT DEFAULT 0;
    DECLARE v_sin_stock INT DEFAULT 0;
    DECLARE v_producto_falla VARCHAR(150);
    DECLARE v_id_pendiente INT;
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_error TEXT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error = MESSAGE_TEXT;
        ROLLBACK;
        SET p_id_pedido = NULL;
        SET p_codigo_respuesta = 99;
        SET p_mensaje = LEFT(CONCAT('Error: ', v_error), 255);
    END;

    SET p_id_pedido = NULL;

    IF NOT EXISTS (SELECT 1 FROM Direccion_Envio
                   WHERE id_direccion = p_id_direccion AND id_cliente = p_id_cliente) THEN
        SET p_codigo_respuesta = 1;
        SET p_mensaje = 'El cliente no existe o la dirección no le pertenece';
        LEAVE proc;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Metodo_Pago WHERE id_metodo = p_id_metodo) THEN
        SET p_codigo_respuesta = 4;
        SET p_mensaje = 'El método de pago no existe';
        LEAVE proc;
    END IF;
    SELECT id_estado INTO v_id_pendiente FROM Estado_Pedido WHERE nombre_estado = 'Pendiente';

    START TRANSACTION;
        SELECT id_carrito INTO v_id_carrito
        FROM Carrito_Compras WHERE id_cliente = p_id_cliente
        FOR UPDATE;

        SELECT COUNT(*) INTO v_items FROM Item_Carrito WHERE id_carrito = v_id_carrito;
        IF v_id_carrito IS NULL OR v_items = 0 THEN
            ROLLBACK;
            SET p_codigo_respuesta = 2;
            SET p_mensaje = 'El carrito está vacío';
            LEAVE proc;
        END IF;

        SELECT COUNT(*) INTO v_items
        FROM Producto p
        JOIN Item_Carrito ic ON ic.id_producto = p.id_producto
        WHERE ic.id_carrito = v_id_carrito
        FOR UPDATE;

        SELECT COUNT(*), MIN(p.nombre_producto) INTO v_sin_stock, v_producto_falla
        FROM Item_Carrito ic
        JOIN Producto p ON p.id_producto = ic.id_producto
        WHERE ic.id_carrito = v_id_carrito
          AND (p.stock_actual < ic.cantidad_solicitada OR p.estado_producto <> 'Activo');

        IF v_sin_stock > 0 THEN
            ROLLBACK;
            SET p_codigo_respuesta = 3;
            SET p_mensaje = LEFT(CONCAT('Stock insuficiente o producto no disponible: ', v_producto_falla), 255);
            LEAVE proc;
        END IF;

        INSERT INTO Pedido (id_direccion, id_estado) VALUES (p_id_direccion, v_id_pendiente);
        SET p_id_pedido = LAST_INSERT_ID();

        INSERT INTO Detalle_Pedido (id_pedido, id_producto, cantidad, precio_unitario_cop)
        SELECT p_id_pedido, p.id_producto, ic.cantidad_solicitada, p.precio_cop
        FROM Item_Carrito ic
        JOIN Producto p ON p.id_producto = ic.id_producto
        WHERE ic.id_carrito = v_id_carrito;

        UPDATE Producto p
        JOIN Item_Carrito ic ON ic.id_producto = p.id_producto
        SET p.stock_actual = p.stock_actual - ic.cantidad_solicitada
        WHERE ic.id_carrito = v_id_carrito;

        INSERT INTO Movimiento_Inventario (id_producto, tipo_movimiento, cantidad, observacion)
        SELECT ic.id_producto, 'Salida', ic.cantidad_solicitada, CONCAT('Venta - pedido #', p_id_pedido)
        FROM Item_Carrito ic
        WHERE ic.id_carrito = v_id_carrito;

        SELECT SUM(cantidad * precio_unitario_cop) INTO v_total
        FROM Detalle_Pedido WHERE id_pedido = p_id_pedido;

        INSERT INTO Transaccion_Pago (id_pedido, id_metodo, estado_transaccion, valor_pagado)
        VALUES (p_id_pedido, p_id_metodo, 'Aprobado', v_total);

        DELETE FROM Item_Carrito WHERE id_carrito = v_id_carrito;
    COMMIT;

    SET p_codigo_respuesta = 0;
    SET p_mensaje = CONCAT('Compra registrada. Pedido #', p_id_pedido, ' por $', FORMAT(v_total, 2), ' COP');
END //

CREATE PROCEDURE sp_registrar_pago(
    IN  p_id_pedido INT,
    IN  p_id_metodo INT,
    IN  p_estado_transaccion VARCHAR(50),
    IN  p_valor_pagado DECIMAL(12,2),
    OUT p_id_transaccion INT
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_estado VARCHAR(50);
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_pagado DECIMAL(12,2);

    SELECT ep.nombre_estado INTO v_estado
    FROM Pedido p JOIN Estado_Pedido ep ON ep.id_estado = p.id_estado
    WHERE p.id_pedido = p_id_pedido;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pedido no existe';
    END IF;
    IF v_estado = 'Cancelado' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se pueden registrar pagos de un pedido cancelado';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Metodo_Pago WHERE id_metodo = p_id_metodo) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El método de pago no existe';
    END IF;
    IF p_estado_transaccion NOT IN ('Aprobado', 'Rechazado', 'Pendiente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Estado de transacción inválido: Aprobado, Rechazado o Pendiente';
    END IF;
    IF p_valor_pagado IS NULL OR p_valor_pagado <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El valor pagado debe ser mayor que 0';
    END IF;

    SELECT IFNULL(SUM(cantidad * precio_unitario_cop), 0) INTO v_total
    FROM Detalle_Pedido WHERE id_pedido = p_id_pedido;
    SELECT IFNULL(SUM(valor_pagado), 0) INTO v_pagado
    FROM Transaccion_Pago WHERE id_pedido = p_id_pedido AND estado_transaccion = 'Aprobado';

    IF p_estado_transaccion = 'Aprobado' AND v_pagado + p_valor_pagado > v_total THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pago supera el saldo pendiente del pedido';
    END IF;

    INSERT INTO Transaccion_Pago (id_pedido, id_metodo, estado_transaccion, valor_pagado)
    VALUES (p_id_pedido, p_id_metodo, p_estado_transaccion, p_valor_pagado);
    SET p_id_transaccion = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_cambiar_estado_pedido(
    IN p_id_pedido INT,
    IN p_nuevo_estado VARCHAR(50)
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_actual VARCHAR(50);
    DECLARE v_id_nuevo INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT id_estado INTO v_id_nuevo FROM Estado_Pedido WHERE nombre_estado = p_nuevo_estado;
    IF v_id_nuevo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El estado de pedido no existe';
    END IF;

    START TRANSACTION;
        SELECT ep.nombre_estado INTO v_actual
        FROM Pedido p JOIN Estado_Pedido ep ON ep.id_estado = p.id_estado
        WHERE p.id_pedido = p_id_pedido
        FOR UPDATE;

        IF v_actual IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pedido no existe';
        END IF;

        IF NOT ( (v_actual = 'Pendiente' AND p_nuevo_estado IN ('Enviado', 'Cancelado'))
              OR (v_actual = 'Enviado'   AND p_nuevo_estado = 'Entregado') ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transición de estado no permitida';
        END IF;

        IF p_nuevo_estado = 'Enviado' AND NOT EXISTS (SELECT 1 FROM Detalle_Pedido WHERE id_pedido = p_id_pedido) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede enviar un pedido sin productos';
        END IF;

        IF p_nuevo_estado = 'Cancelado' THEN
            UPDATE Producto pr
            JOIN Detalle_Pedido dp ON dp.id_producto = pr.id_producto
            SET pr.stock_actual = pr.stock_actual + dp.cantidad
            WHERE dp.id_pedido = p_id_pedido;

            INSERT INTO Movimiento_Inventario (id_producto, tipo_movimiento, cantidad, observacion)
            SELECT dp.id_producto, 'Entrada', dp.cantidad, CONCAT('Devolución por cancelación - pedido #', p_id_pedido)
            FROM Detalle_Pedido dp
            WHERE dp.id_pedido = p_id_pedido;

            UPDATE Transaccion_Pago
            SET estado_transaccion = 'Reembolso pendiente'
            WHERE id_pedido = p_id_pedido AND estado_transaccion = 'Aprobado';
        END IF;

        UPDATE Pedido SET id_estado = v_id_nuevo WHERE id_pedido = p_id_pedido;
    COMMIT;
END //

CREATE PROCEDURE sp_registrar_resena(
    IN  p_id_producto INT,
    IN  p_id_cliente INT,
    IN  p_calificacion INT,
    IN  p_comentarios TEXT,
    OUT p_id_resena INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_calificacion IS NULL OR p_calificacion NOT BETWEEN 1 AND 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La calificación debe estar entre 1 y 5 estrellas';
    END IF;
    IF NOT EXISTS (
        SELECT 1
        FROM Pedido p
        JOIN Direccion_Envio de ON de.id_direccion = p.id_direccion
        JOIN Estado_Pedido ep ON ep.id_estado = p.id_estado
        JOIN Detalle_Pedido dp ON dp.id_pedido = p.id_pedido
        WHERE de.id_cliente = p_id_cliente
          AND dp.id_producto = p_id_producto
          AND ep.nombre_estado = 'Entregado'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo puede reseñar un cliente que recibió el producto';
    END IF;
    IF EXISTS (SELECT 1 FROM Resena_Producto WHERE id_producto = p_id_producto AND id_cliente = p_id_cliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cliente ya reseñó este producto';
    END IF;

    INSERT INTO Resena_Producto (id_producto, id_cliente, calificacion_estrellas, comentarios)
    VALUES (p_id_producto, p_id_cliente, p_calificacion, p_comentarios);
    SET p_id_resena = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_registrar_busqueda_semantica(
    IN  p_id_cliente INT,
    IN  p_texto_consulta TEXT,
    IN  p_embedding JSON,
    OUT p_id_busqueda INT
)
SQL SECURITY DEFINER
BEGIN
    IF p_texto_consulta IS NULL OR TRIM(p_texto_consulta) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El texto de la consulta es obligatorio';
    END IF;
    IF p_id_cliente IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Cliente WHERE id_cliente = p_id_cliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cliente no existe';
    END IF;
    IF p_embedding IS NOT NULL AND JSON_TYPE(p_embedding) <> 'ARRAY' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El embedding debe ser un arreglo JSON de números';
    END IF;

    INSERT INTO Busqueda_Semantica (id_cliente, texto_consulta, embedding)
    VALUES (p_id_cliente, TRIM(p_texto_consulta), p_embedding);
    SET p_id_busqueda = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_consultar_catalogo(
    IN p_id_categoria INT
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    INSERT INTO Registro_Consulta (nombre_procedimiento, parametro)
    VALUES ('sp_consultar_catalogo', p_id_categoria);

    SELECT p.id_producto, p.nombre_producto, c.nombre_categoria, p.precio_cop, p.stock_actual,
           ROUND(AVG(r.calificacion_estrellas), 1) AS calificacion_promedio
    FROM Producto p
    LEFT JOIN Categoria_Producto c ON c.id_categoria = p.id_categoria
    LEFT JOIN Resena_Producto r ON r.id_producto = p.id_producto
    WHERE p.estado_producto = 'Activo'
      AND p.stock_actual > 0
      AND (p_id_categoria IS NULL OR p.id_categoria = p_id_categoria)
    GROUP BY p.id_producto, p.nombre_producto, c.nombre_categoria, p.precio_cop, p.stock_actual
    ORDER BY p.nombre_producto;
END //

CREATE PROCEDURE sp_consultar_ficha_producto(
    IN p_id_producto INT
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    INSERT INTO Registro_Consulta (nombre_procedimiento, parametro)
    VALUES ('sp_consultar_ficha_producto', p_id_producto);

    SELECT p.*, c.nombre_categoria, ib.ubicacion_bodega
    FROM Producto p
    LEFT JOIN Categoria_Producto c ON c.id_categoria = p.id_categoria
    LEFT JOIN Inventario_Bodega ib ON ib.id_producto = p.id_producto
    WHERE p.id_producto = p_id_producto;

    SELECT nombre_atributo, valor_atributo
    FROM Atributo_Dinamico WHERE id_producto = p_id_producto
    ORDER BY nombre_atributo;

    SELECT mp.nombre_material, mp.tipo_fibra, pmp.proporcion_uso
    FROM Producto_Materia_Prima pmp
    JOIN Materia_Prima mp ON mp.id_materia = pmp.id_materia
    WHERE pmp.id_producto = p_id_producto;
END //

CREATE PROCEDURE sp_consultar_carrito(
    IN p_id_cliente INT
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    INSERT INTO Registro_Consulta (nombre_procedimiento, parametro)
    VALUES ('sp_consultar_carrito', p_id_cliente);

    SELECT p.id_producto, p.nombre_producto, ic.cantidad_solicitada, p.precio_cop,
           ic.cantidad_solicitada * p.precio_cop AS subtotal_cop,
           (p.stock_actual >= ic.cantidad_solicitada AND p.estado_producto = 'Activo') AS disponible
    FROM Carrito_Compras cc
    JOIN Item_Carrito ic ON ic.id_carrito = cc.id_carrito
    JOIN Producto p ON p.id_producto = ic.id_producto
    WHERE cc.id_cliente = p_id_cliente;
END //

CREATE PROCEDURE sp_consultar_pedido(
    IN p_id_pedido INT
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    INSERT INTO Registro_Consulta (nombre_procedimiento, parametro)
    VALUES ('sp_consultar_pedido', p_id_pedido);

    SELECT * FROM vw_reporte_pedidos_cliente WHERE id_pedido = p_id_pedido;

    SELECT dp.id_producto, pr.nombre_producto, dp.cantidad, dp.precio_unitario_cop,
           dp.cantidad * dp.precio_unitario_cop AS subtotal_cop
    FROM Detalle_Pedido dp
    JOIN Producto pr ON pr.id_producto = dp.id_producto
    WHERE dp.id_pedido = p_id_pedido;

    SELECT tp.id_transaccion, mp.tipo_pago, mp.pasarela, tp.estado_transaccion, tp.valor_pagado, tp.fecha_pago
    FROM Transaccion_Pago tp
    JOIN Metodo_Pago mp ON mp.id_metodo = tp.id_metodo
    WHERE tp.id_pedido = p_id_pedido;
END //

CREATE PROCEDURE sp_historial_pedidos_cliente(
    IN p_id_cliente INT
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    INSERT INTO Registro_Consulta (nombre_procedimiento, parametro)
    VALUES ('sp_historial_pedidos_cliente', p_id_cliente);

    SELECT * FROM vw_reporte_pedidos_cliente
    WHERE id_cliente = p_id_cliente
    ORDER BY fecha_pedido DESC;
END //

CREATE PROCEDURE sp_consultar_kardex_producto(
    IN p_id_producto INT
)
SQL SECURITY DEFINER
MODIFIES SQL DATA
BEGIN
    INSERT INTO Registro_Consulta (nombre_procedimiento, parametro)
    VALUES ('sp_consultar_kardex_producto', p_id_producto);

    SELECT id_movimiento, fecha_movimiento, tipo_movimiento, cantidad, observacion,
           SUM(CASE WHEN tipo_movimiento = 'Salida' THEN -cantidad ELSE cantidad END)
               OVER (ORDER BY id_movimiento) AS saldo
    FROM Movimiento_Inventario
    WHERE id_producto = p_id_producto
    ORDER BY id_movimiento;
END //

CREATE TRIGGER trg_bitacora_bi
BEFORE INSERT ON Bitacora_Operacion
FOR EACH ROW
BEGIN
    IF IFNULL(TRIM(NEW.tabla_afectada), '') = '' OR IFNULL(TRIM(NEW.id_registro), '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La bitácora requiere tabla e identificador del registro';
    END IF;
    SET NEW.usuario_bd = IFNULL(NEW.usuario_bd, USER());
    SET NEW.fecha_operacion = NOW();
END //

CREATE TRIGGER trg_bitacora_bu
BEFORE UPDATE ON Bitacora_Operacion
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La bitácora de operaciones no se puede modificar';
END //

CREATE TRIGGER trg_bitacora_bd
BEFORE DELETE ON Bitacora_Operacion
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La bitácora de operaciones no se puede eliminar';
END //

CREATE TRIGGER trg_auditoria_precios_bi
BEFORE INSERT ON Auditoria_Precios
FOR EACH ROW
BEGIN
    IF NEW.precio_nuevo_cop IS NULL OR NEW.precio_nuevo_cop < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La auditoría de precios requiere un precio nuevo válido';
    END IF;
    SET NEW.usuario_db = IFNULL(NEW.usuario_db, USER());
    SET NEW.fecha_cambio = NOW();
END //

CREATE TRIGGER trg_auditoria_precios_bu
BEFORE UPDATE ON Auditoria_Precios
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La auditoría de precios no se puede modificar';
END //

CREATE TRIGGER trg_auditoria_precios_bd
BEFORE DELETE ON Auditoria_Precios
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La auditoría de precios no se puede eliminar';
END //

CREATE TRIGGER trg_auditoria_artesano_bi
BEFORE INSERT ON Auditoria_Artesano
FOR EACH ROW
BEGIN
    IF IFNULL(TRIM(NEW.detalle_cambio), '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La auditoría de artesanos requiere el detalle del cambio';
    END IF;
    SET NEW.usuario_bd = IFNULL(NEW.usuario_bd, USER());
    SET NEW.fecha_cambio = NOW();
END //

CREATE TRIGGER trg_auditoria_artesano_bu
BEFORE UPDATE ON Auditoria_Artesano
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La auditoría de artesanos no se puede modificar';
END //

CREATE TRIGGER trg_auditoria_artesano_bd
BEFORE DELETE ON Auditoria_Artesano
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La auditoría de artesanos no se puede eliminar';
END //

CREATE TRIGGER trg_departamento_bi
BEFORE INSERT ON Departamento
FOR EACH ROW
BEGIN
    SET NEW.nombre_departamento = TRIM(NEW.nombre_departamento);
    IF IFNULL(NEW.nombre_departamento, '') = '' OR NEW.nombre_departamento REGEXP '[0-9]' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nombre de departamento inválido: no puede estar vacío ni contener números';
    END IF;
END //

CREATE TRIGGER trg_departamento_ai
AFTER INSERT ON Departamento
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Departamento', 'INSERT', NEW.id_departamento, CONCAT('Alta de departamento: ', NEW.nombre_departamento));
END //

CREATE TRIGGER trg_municipio_bi
BEFORE INSERT ON Municipio
FOR EACH ROW
BEGIN
    SET NEW.nombre_municipio = TRIM(NEW.nombre_municipio);
    IF IFNULL(NEW.nombre_municipio, '') = '' OR NEW.nombre_municipio REGEXP '[0-9]' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nombre de municipio inválido: no puede estar vacío ni contener números';
    END IF;
END //

CREATE TRIGGER trg_municipio_ai
AFTER INSERT ON Municipio
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Municipio', 'INSERT', NEW.id_municipio,
            CONCAT('Alta de municipio: ', NEW.nombre_municipio, ' (departamento ', NEW.id_departamento, ')'));
END //

CREATE TRIGGER trg_taller_bi
BEFORE INSERT ON Taller_Artesanal
FOR EACH ROW
BEGIN
    SET NEW.ubicacion = TRIM(NEW.ubicacion);
    IF CHAR_LENGTH(IFNULL(NEW.ubicacion, '')) < 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ubicación del taller debe tener al menos 5 caracteres';
    END IF;
    IF NEW.capacidad_productiva IS NULL OR NEW.capacidad_productiva < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La capacidad productiva debe ser mayor o igual a 0';
    END IF;
END //

CREATE TRIGGER trg_taller_ai
AFTER INSERT ON Taller_Artesanal
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Taller_Artesanal', 'INSERT', NEW.id_taller,
            CONCAT('Alta de taller: ', NEW.ubicacion, ' | capacidad ', NEW.capacidad_productiva,
                   ' | municipio ', NEW.id_municipio));
END //

CREATE TRIGGER trg_taller_bu
BEFORE UPDATE ON Taller_Artesanal
FOR EACH ROW
BEGIN
    SET NEW.ubicacion = TRIM(NEW.ubicacion);
    IF CHAR_LENGTH(IFNULL(NEW.ubicacion, '')) < 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ubicación del taller debe tener al menos 5 caracteres';
    END IF;
    IF NEW.capacidad_productiva IS NULL OR NEW.capacidad_productiva < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La capacidad productiva debe ser mayor o igual a 0';
    END IF;
END //

CREATE TRIGGER trg_taller_au
AFTER UPDATE ON Taller_Artesanal
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Taller_Artesanal', 'UPDATE', NEW.id_taller,
            CONCAT('ubicación: ', OLD.ubicacion, ' -> ', NEW.ubicacion,
                   ' | capacidad: ', OLD.capacidad_productiva, ' -> ', NEW.capacidad_productiva,
                   ' | municipio: ', OLD.id_municipio, ' -> ', NEW.id_municipio));
END //

CREATE TRIGGER trg_artesano_bi
BEFORE INSERT ON Artesano
FOR EACH ROW
BEGIN
    SET NEW.nombre_artesano = TRIM(NEW.nombre_artesano);
    SET NEW.apellido_artesano = TRIM(NEW.apellido_artesano);
    SET NEW.documento = TRIM(NEW.documento);
    IF IFNULL(NEW.nombre_artesano, '') = '' OR IFNULL(NEW.apellido_artesano, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nombre y apellido del artesano son obligatorios';
    END IF;
    IF IFNULL(NEW.documento, '') NOT REGEXP '^[0-9]{6,12}$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El documento del artesano debe tener entre 6 y 12 dígitos numéricos';
    END IF;
END //

CREATE TRIGGER trg_artesano_ai
AFTER INSERT ON Artesano
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Artesano', 'INSERT', NEW.id_artesano,
            CONCAT('Alta: ', NEW.nombre_artesano, ' ', NEW.apellido_artesano, ' | doc ', NEW.documento,
                   ' | taller ', IFNULL(NEW.id_taller, 'ninguno')));
END //

CREATE TRIGGER trg_artesano_bu
BEFORE UPDATE ON Artesano
FOR EACH ROW
BEGIN
    IF NEW.documento <> OLD.documento THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El documento del artesano no se puede modificar';
    END IF;
    SET NEW.nombre_artesano = TRIM(NEW.nombre_artesano);
    SET NEW.apellido_artesano = TRIM(NEW.apellido_artesano);
    IF IFNULL(NEW.nombre_artesano, '') = '' OR IFNULL(NEW.apellido_artesano, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nombre y apellido del artesano son obligatorios';
    END IF;
END //

CREATE TRIGGER trg_artesano_au
AFTER UPDATE ON Artesano
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Artesano', 'UPDATE', NEW.id_artesano,
            CONCAT('nombre: ', OLD.nombre_artesano, ' ', OLD.apellido_artesano, ' -> ',
                   NEW.nombre_artesano, ' ', NEW.apellido_artesano,
                   ' | municipio: ', OLD.id_municipio_origen, ' -> ', NEW.id_municipio_origen,
                   ' | taller: ', IFNULL(OLD.id_taller, 'ninguno'), ' -> ', IFNULL(NEW.id_taller, 'ninguno')));
END //

CREATE TRIGGER trg_tecnica_bi
BEFORE INSERT ON Tecnica
FOR EACH ROW
BEGIN
    SET NEW.nombre_tecnica = TRIM(NEW.nombre_tecnica);
    SET NEW.descripcion = NULLIF(TRIM(NEW.descripcion), '');
    IF CHAR_LENGTH(IFNULL(NEW.nombre_tecnica, '')) < 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de la técnica debe tener al menos 3 caracteres';
    END IF;
END //

CREATE TRIGGER trg_tecnica_ai
AFTER INSERT ON Tecnica
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Tecnica', 'INSERT', NEW.id_tecnica, CONCAT('Alta de técnica: ', NEW.nombre_tecnica));
END //

CREATE TRIGGER trg_artesano_tecnica_ai
AFTER INSERT ON Artesano_Tecnica
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Artesano_Tecnica', 'INSERT', CONCAT(NEW.id_artesano, '-', NEW.id_tecnica),
            CONCAT('Técnica ', NEW.id_tecnica, ' asignada al artesano ', NEW.id_artesano));
END //

CREATE TRIGGER trg_artesano_tecnica_bd
BEFORE DELETE ON Artesano_Tecnica
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM Artesano_Tecnica WHERE id_artesano = OLD.id_artesano) = 1
       AND EXISTS (SELECT 1
                   FROM Participacion_Feria pf
                   JOIN Feria f ON f.id_feria = pf.id_feria
                   WHERE pf.id_artesano = OLD.id_artesano
                     AND f.fecha_fin >= CURDATE()) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede retirar la única técnica de un artesano inscrito en una feria vigente';
    END IF;
END //

CREATE TRIGGER trg_artesano_tecnica_ad
AFTER DELETE ON Artesano_Tecnica
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Artesano_Tecnica', 'DELETE', CONCAT(OLD.id_artesano, '-', OLD.id_tecnica),
            CONCAT('Técnica ', OLD.id_tecnica, ' retirada del artesano ', OLD.id_artesano));
END //

CREATE TRIGGER trg_feria_bi
BEFORE INSERT ON Feria
FOR EACH ROW
BEGIN
    SET NEW.nombre_feria = TRIM(NEW.nombre_feria);
    IF IFNULL(NEW.nombre_feria, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de la feria es obligatorio';
    END IF;
    IF NEW.fecha_inicio IS NULL OR NEW.fecha_fin IS NULL OR NEW.fecha_fin < NEW.fecha_inicio THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fechas de la feria inválidas (fin debe ser >= inicio)';
    END IF;
    IF DATEDIFF(NEW.fecha_fin, NEW.fecha_inicio) > 90 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una feria no puede durar más de 90 días';
    END IF;
END //

CREATE TRIGGER trg_feria_ai
AFTER INSERT ON Feria
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Feria', 'INSERT', NEW.id_feria,
            CONCAT('Alta de feria: ', NEW.nombre_feria, ' del ', NEW.fecha_inicio, ' al ', NEW.fecha_fin));
END //

CREATE TRIGGER trg_participacion_feria_bi
BEFORE INSERT ON Participacion_Feria
FOR EACH ROW
BEGIN
    DECLARE v_fin DATE;

    SELECT fecha_fin INTO v_fin FROM Feria WHERE id_feria = NEW.id_feria;
    IF v_fin IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La feria no existe';
    END IF;
    IF v_fin < CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La feria ya terminó; no admite inscripciones';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Artesano_Tecnica WHERE id_artesano = NEW.id_artesano) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El artesano debe tener al menos una técnica registrada para participar en una feria';
    END IF;
END //

CREATE TRIGGER trg_participacion_feria_ai
AFTER INSERT ON Participacion_Feria
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Participacion_Feria', 'INSERT', CONCAT(NEW.id_feria, '-', NEW.id_artesano),
            CONCAT('Artesano ', NEW.id_artesano, ' inscrito en la feria ', NEW.id_feria));
END //

CREATE TRIGGER trg_participacion_feria_bd
BEFORE DELETE ON Participacion_Feria
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM Feria WHERE id_feria = OLD.id_feria AND fecha_inicio <= CURDATE()) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede retirar a un artesano de una feria que ya inició';
    END IF;
END //

CREATE TRIGGER trg_participacion_feria_ad
AFTER DELETE ON Participacion_Feria
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Participacion_Feria', 'DELETE', CONCAT(OLD.id_feria, '-', OLD.id_artesano),
            CONCAT('Artesano ', OLD.id_artesano, ' retirado de la feria ', OLD.id_feria));
END //

CREATE TRIGGER trg_categoria_bi
BEFORE INSERT ON Categoria_Producto
FOR EACH ROW
BEGIN
    SET NEW.nombre_categoria = TRIM(NEW.nombre_categoria);
    SET NEW.descripcion_categoria = NULLIF(TRIM(NEW.descripcion_categoria), '');
    IF CHAR_LENGTH(IFNULL(NEW.nombre_categoria, '')) < 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de la categoría debe tener al menos 3 caracteres';
    END IF;
END //

CREATE TRIGGER trg_categoria_ai
AFTER INSERT ON Categoria_Producto
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Categoria_Producto', 'INSERT', NEW.id_categoria, CONCAT('Alta de categoría: ', NEW.nombre_categoria));
END //

CREATE TRIGGER trg_materia_prima_bi
BEFORE INSERT ON Materia_Prima
FOR EACH ROW
BEGIN
    SET NEW.nombre_material = TRIM(NEW.nombre_material);
    SET NEW.tipo_fibra = NULLIF(TRIM(NEW.tipo_fibra), '');
    SET NEW.descripcion = NULLIF(TRIM(NEW.descripcion), '');
    IF CHAR_LENGTH(IFNULL(NEW.nombre_material, '')) < 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de la materia prima debe tener al menos 3 caracteres';
    END IF;
END //

CREATE TRIGGER trg_materia_prima_ai
AFTER INSERT ON Materia_Prima
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Materia_Prima', 'INSERT', NEW.id_materia,
            CONCAT('Alta de materia prima: ', NEW.nombre_material, ' (', IFNULL(NEW.tipo_fibra, 'sin tipo'), ')'));
END //

CREATE TRIGGER trg_producto_bi
BEFORE INSERT ON Producto
FOR EACH ROW
BEGIN
    SET NEW.nombre_producto = TRIM(NEW.nombre_producto);
    IF IFNULL(NEW.nombre_producto, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del producto es obligatorio';
    END IF;
    IF NEW.precio_cop IS NULL OR NEW.precio_cop <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un producto nuevo debe tener un precio mayor que 0';
    END IF;
    IF NEW.estado_producto = 'Activo' AND NEW.id_categoria IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un producto activo debe tener categoría';
    END IF;
END //

CREATE TRIGGER trg_producto_ai
AFTER INSERT ON Producto
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Producto', 'INSERT', NEW.id_producto,
            CONCAT('Alta: ', NEW.nombre_producto, ' | precio ', NEW.precio_cop,
                   ' | stock ', NEW.stock_actual, ' | mínimo ', NEW.stock_minimo));

    IF NEW.stock_actual <= NEW.stock_minimo THEN
        INSERT INTO Alerta_Stock (id_producto, stock_actual, stock_minimo, tipo_alerta)
        VALUES (NEW.id_producto, NEW.stock_actual, NEW.stock_minimo,
                IF(NEW.stock_actual = 0, 'Agotado', 'Stock bajo'));
    END IF;
END //

CREATE TRIGGER trg_producto_bu
BEFORE UPDATE ON Producto
FOR EACH ROW
BEGIN
    SET NEW.nombre_producto = TRIM(NEW.nombre_producto);
    IF IFNULL(NEW.nombre_producto, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del producto es obligatorio';
    END IF;
    IF NEW.estado_producto = 'Activo' AND NEW.id_categoria IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un producto activo debe tener categoría';
    END IF;
    IF NEW.stock_actual < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El stock del producto no puede quedar negativo';
    END IF;
    IF NEW.precio_cop <> OLD.precio_cop AND OLD.precio_cop > 0
       AND ABS(NEW.precio_cop - OLD.precio_cop) / OLD.precio_cop > 0.5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La variación de precio no puede superar el 50% en un solo cambio';
    END IF;
END //

CREATE TRIGGER trg_producto_au
AFTER UPDATE ON Producto
FOR EACH ROW
BEGIN
    DECLARE v_detalle TEXT;

    SET v_detalle = CONCAT_WS(' | ',
        IF(OLD.nombre_producto <> NEW.nombre_producto,
           CONCAT('nombre: ', OLD.nombre_producto, ' -> ', NEW.nombre_producto), NULL),
        IF(OLD.stock_actual <> NEW.stock_actual,
           CONCAT('stock: ', OLD.stock_actual, ' -> ', NEW.stock_actual), NULL),
        IF(OLD.stock_minimo <> NEW.stock_minimo,
           CONCAT('stock mínimo: ', OLD.stock_minimo, ' -> ', NEW.stock_minimo), NULL),
        IF(OLD.estado_producto <> NEW.estado_producto,
           CONCAT('estado: ', OLD.estado_producto, ' -> ', NEW.estado_producto), NULL),
        IF(NOT (OLD.id_categoria <=> NEW.id_categoria),
           CONCAT('categoría: ', IFNULL(OLD.id_categoria, 'ninguna'), ' -> ', IFNULL(NEW.id_categoria, 'ninguna')), NULL),
        IF(NOT (OLD.id_artesano <=> NEW.id_artesano),
           CONCAT('artesano: ', IFNULL(OLD.id_artesano, 'ninguno'), ' -> ', IFNULL(NEW.id_artesano, 'ninguno')), NULL),
        IF(NOT (OLD.id_tecnica <=> NEW.id_tecnica),
           CONCAT('técnica: ', IFNULL(OLD.id_tecnica, 'ninguna'), ' -> ', IFNULL(NEW.id_tecnica, 'ninguna')), NULL),
        IF(OLD.precio_cop <> NEW.precio_cop,
           CONCAT('precio: ', OLD.precio_cop, ' -> ', NEW.precio_cop), NULL));

    IF v_detalle <> '' THEN
        INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
        VALUES ('Producto', 'UPDATE', NEW.id_producto, v_detalle);
    END IF;

    IF NEW.stock_actual <= NEW.stock_minimo
       AND (OLD.stock_actual > OLD.stock_minimo OR (NEW.stock_actual = 0 AND OLD.stock_actual > 0)) THEN
        INSERT INTO Alerta_Stock (id_producto, stock_actual, stock_minimo, tipo_alerta)
        VALUES (NEW.id_producto, NEW.stock_actual, NEW.stock_minimo,
                IF(NEW.stock_actual = 0, 'Agotado', 'Stock bajo'));
    END IF;
END //

CREATE TRIGGER trg_producto_materia_bi
BEFORE INSERT ON Producto_Materia_Prima
FOR EACH ROW
BEGIN
    DECLARE v_suma INT;

    SET NEW.proporcion_uso = NULLIF(REPLACE(NEW.proporcion_uso, ' ', ''), '');
    IF NEW.proporcion_uso IS NOT NULL THEN
        IF NEW.proporcion_uso NOT REGEXP '^[0-9]{1,3}%$'
           OR CAST(REPLACE(NEW.proporcion_uso, '%', '') AS UNSIGNED) NOT BETWEEN 1 AND 100 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La proporción de uso debe tener el formato N% con N entre 1 y 100';
        END IF;

        SELECT IFNULL(SUM(CAST(REPLACE(proporcion_uso, '%', '') AS UNSIGNED)), 0) INTO v_suma
        FROM Producto_Materia_Prima
        WHERE id_producto = NEW.id_producto
          AND id_materia <> NEW.id_materia
          AND proporcion_uso IS NOT NULL;

        IF v_suma + CAST(REPLACE(NEW.proporcion_uso, '%', '') AS UNSIGNED) > 100 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La suma de proporciones de materia prima del producto supera el 100%';
        END IF;
    END IF;
END //

CREATE TRIGGER trg_producto_materia_ai
AFTER INSERT ON Producto_Materia_Prima
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Producto_Materia_Prima', 'INSERT', CONCAT(NEW.id_producto, '-', NEW.id_materia),
            CONCAT('Materia ', NEW.id_materia, ' asignada al producto ', NEW.id_producto,
                   ' (', IFNULL(NEW.proporcion_uso, 'sin proporción'), ')'));
END //

CREATE TRIGGER trg_producto_materia_bu
BEFORE UPDATE ON Producto_Materia_Prima
FOR EACH ROW
BEGIN
    DECLARE v_suma INT;

    SET NEW.proporcion_uso = NULLIF(REPLACE(NEW.proporcion_uso, ' ', ''), '');
    IF NEW.proporcion_uso IS NOT NULL THEN
        IF NEW.proporcion_uso NOT REGEXP '^[0-9]{1,3}%$'
           OR CAST(REPLACE(NEW.proporcion_uso, '%', '') AS UNSIGNED) NOT BETWEEN 1 AND 100 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La proporción de uso debe tener el formato N% con N entre 1 y 100';
        END IF;

        SELECT IFNULL(SUM(CAST(REPLACE(proporcion_uso, '%', '') AS UNSIGNED)), 0) INTO v_suma
        FROM Producto_Materia_Prima
        WHERE id_producto = NEW.id_producto
          AND id_materia <> NEW.id_materia
          AND proporcion_uso IS NOT NULL;

        IF v_suma + CAST(REPLACE(NEW.proporcion_uso, '%', '') AS UNSIGNED) > 100 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La suma de proporciones de materia prima del producto supera el 100%';
        END IF;
    END IF;
END //

CREATE TRIGGER trg_producto_materia_au
AFTER UPDATE ON Producto_Materia_Prima
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Producto_Materia_Prima', 'UPDATE', CONCAT(NEW.id_producto, '-', NEW.id_materia),
            CONCAT('proporción: ', IFNULL(OLD.proporcion_uso, 'sin proporción'), ' -> ',
                   IFNULL(NEW.proporcion_uso, 'sin proporción')));
END //

CREATE TRIGGER trg_producto_materia_bd
BEFORE DELETE ON Producto_Materia_Prima
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM Producto_Materia_Prima WHERE id_producto = OLD.id_producto) = 1
       AND EXISTS (SELECT 1 FROM Producto WHERE id_producto = OLD.id_producto AND estado_producto = 'Activo') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un producto activo debe conservar al menos una materia prima';
    END IF;
END //

CREATE TRIGGER trg_producto_materia_ad
AFTER DELETE ON Producto_Materia_Prima
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Producto_Materia_Prima', 'DELETE', CONCAT(OLD.id_producto, '-', OLD.id_materia),
            CONCAT('Materia ', OLD.id_materia, ' retirada del producto ', OLD.id_producto));
END //

CREATE TRIGGER trg_atributo_bi
BEFORE INSERT ON Atributo_Dinamico
FOR EACH ROW
BEGIN
    SET NEW.nombre_atributo = LOWER(TRIM(NEW.nombre_atributo));
    SET NEW.valor_atributo = TRIM(NEW.valor_atributo);
    IF IFNULL(NEW.nombre_atributo, '') NOT REGEXP '^[a-z][a-z0-9_]*$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del atributo solo admite minúsculas, números y guion bajo';
    END IF;
    IF IFNULL(NEW.valor_atributo, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El valor del atributo es obligatorio';
    END IF;
END //

CREATE TRIGGER trg_atributo_ai
AFTER INSERT ON Atributo_Dinamico
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Atributo_Dinamico', 'INSERT', NEW.id_atributo,
            CONCAT('Producto ', NEW.id_producto, ': ', NEW.nombre_atributo, ' = ', NEW.valor_atributo));
END //

CREATE TRIGGER trg_atributo_bu
BEFORE UPDATE ON Atributo_Dinamico
FOR EACH ROW
BEGIN
    IF NEW.id_producto <> OLD.id_producto THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un atributo no se puede mover a otro producto';
    END IF;
    SET NEW.nombre_atributo = LOWER(TRIM(NEW.nombre_atributo));
    SET NEW.valor_atributo = TRIM(NEW.valor_atributo);
    IF IFNULL(NEW.nombre_atributo, '') NOT REGEXP '^[a-z][a-z0-9_]*$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del atributo solo admite minúsculas, números y guion bajo';
    END IF;
    IF IFNULL(NEW.valor_atributo, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El valor del atributo es obligatorio';
    END IF;
END //

CREATE TRIGGER trg_atributo_au
AFTER UPDATE ON Atributo_Dinamico
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Atributo_Dinamico', 'UPDATE', NEW.id_atributo,
            CONCAT('Producto ', NEW.id_producto, ': ', NEW.nombre_atributo, ' = ',
                   OLD.valor_atributo, ' -> ', NEW.valor_atributo));
END //

CREATE TRIGGER trg_atributo_bd
BEFORE DELETE ON Atributo_Dinamico
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM Atributo_Dinamico WHERE id_producto = OLD.id_producto) = 1
       AND EXISTS (SELECT 1 FROM Producto WHERE id_producto = OLD.id_producto AND estado_producto = 'Activo') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un producto activo debe conservar al menos un atributo en su ficha';
    END IF;
END //

CREATE TRIGGER trg_atributo_ad
AFTER DELETE ON Atributo_Dinamico
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Atributo_Dinamico', 'DELETE', OLD.id_atributo,
            CONCAT('Producto ', OLD.id_producto, ': eliminado ', OLD.nombre_atributo, ' = ', OLD.valor_atributo));
END //

CREATE TRIGGER trg_inventario_bodega_bi
BEFORE INSERT ON Inventario_Bodega
FOR EACH ROW
BEGIN
    SET NEW.ubicacion_bodega = TRIM(NEW.ubicacion_bodega);
    IF IFNULL(NEW.ubicacion_bodega, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ubicación en bodega es obligatoria';
    END IF;
    SET NEW.ultima_actualizacion = NOW();
END //

CREATE TRIGGER trg_inventario_bodega_ai
AFTER INSERT ON Inventario_Bodega
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Inventario_Bodega', 'INSERT', NEW.id_inventario,
            CONCAT('Producto ', NEW.id_producto, ' ubicado en ', NEW.ubicacion_bodega));
END //

CREATE TRIGGER trg_inventario_bodega_bu
BEFORE UPDATE ON Inventario_Bodega
FOR EACH ROW
BEGIN
    IF NEW.id_producto <> OLD.id_producto THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El registro de bodega no se puede reasignar a otro producto';
    END IF;
    SET NEW.ubicacion_bodega = TRIM(NEW.ubicacion_bodega);
    IF IFNULL(NEW.ubicacion_bodega, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ubicación en bodega es obligatoria';
    END IF;
    SET NEW.ultima_actualizacion = NOW();
END //

CREATE TRIGGER trg_inventario_bodega_au
AFTER UPDATE ON Inventario_Bodega
FOR EACH ROW
BEGIN
    IF OLD.ubicacion_bodega <> NEW.ubicacion_bodega THEN
        INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
        VALUES ('Inventario_Bodega', 'UPDATE', NEW.id_inventario,
                CONCAT('Producto ', NEW.id_producto, ': ', OLD.ubicacion_bodega, ' -> ', NEW.ubicacion_bodega));
    END IF;
END //

CREATE TRIGGER trg_movimiento_bi
BEFORE INSERT ON Movimiento_Inventario
FOR EACH ROW
BEGIN
    IF NEW.cantidad IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad del movimiento es obligatoria';
    END IF;
    IF NEW.tipo_movimiento IN ('Entrada', 'Salida') AND NEW.cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Entradas y salidas deben tener cantidad mayor que 0';
    END IF;
    IF NEW.tipo_movimiento = 'Ajuste' AND NEW.cantidad = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un ajuste no puede tener cantidad 0';
    END IF;
    IF NEW.tipo_movimiento = 'Ajuste' AND IFNULL(TRIM(NEW.observacion), '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Todo ajuste debe indicar el motivo';
    END IF;
    SET NEW.observacion = NULLIF(TRIM(NEW.observacion), '');
    SET NEW.fecha_movimiento = NOW();
END //

CREATE TRIGGER trg_movimiento_ai
AFTER INSERT ON Movimiento_Inventario
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Movimiento_Inventario', 'INSERT', NEW.id_movimiento,
            CONCAT(NEW.tipo_movimiento, ' de ', NEW.cantidad, ' und. del producto ', NEW.id_producto,
                   IFNULL(CONCAT(' | ', NEW.observacion), '')));
END //

CREATE TRIGGER trg_movimiento_bu
BEFORE UPDATE ON Movimiento_Inventario
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Los movimientos de inventario no se pueden modificar; registre un ajuste';
END //

CREATE TRIGGER trg_movimiento_bd
BEFORE DELETE ON Movimiento_Inventario
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Los movimientos de inventario no se pueden eliminar; registre un ajuste';
END //

CREATE TRIGGER trg_cliente_bi
BEFORE INSERT ON Cliente
FOR EACH ROW
BEGIN
    SET NEW.nombre_cliente = TRIM(NEW.nombre_cliente);
    SET NEW.correo = LOWER(TRIM(NEW.correo));
    SET NEW.telefono = NULLIF(REPLACE(TRIM(NEW.telefono), ' ', ''), '');
    IF IFNULL(NEW.nombre_cliente, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del cliente es obligatorio';
    END IF;
    IF IFNULL(NEW.correo, '') NOT REGEXP '^[^@[:space:]]+@[^@[:space:]]+\\.[a-z]{2,}$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El correo del cliente no tiene un formato válido';
    END IF;
    IF NEW.telefono IS NOT NULL AND NEW.telefono NOT REGEXP '^\\+?[0-9]{7,15}$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El teléfono debe tener entre 7 y 15 dígitos';
    END IF;
END //

CREATE TRIGGER trg_cliente_ai
AFTER INSERT ON Cliente
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Cliente', 'INSERT', NEW.id_cliente, CONCAT('Alta de cliente: ', NEW.nombre_cliente, ' <', NEW.correo, '>'));
END //

CREATE TRIGGER trg_cliente_bu
BEFORE UPDATE ON Cliente
FOR EACH ROW
BEGIN
    SET NEW.nombre_cliente = TRIM(NEW.nombre_cliente);
    SET NEW.correo = LOWER(TRIM(NEW.correo));
    SET NEW.telefono = NULLIF(REPLACE(TRIM(NEW.telefono), ' ', ''), '');
    IF IFNULL(NEW.nombre_cliente, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del cliente es obligatorio';
    END IF;
    IF IFNULL(NEW.correo, '') NOT REGEXP '^[^@[:space:]]+@[^@[:space:]]+\\.[a-z]{2,}$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El correo del cliente no tiene un formato válido';
    END IF;
    IF NEW.telefono IS NOT NULL AND NEW.telefono NOT REGEXP '^\\+?[0-9]{7,15}$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El teléfono debe tener entre 7 y 15 dígitos';
    END IF;
END //

CREATE TRIGGER trg_cliente_au
AFTER UPDATE ON Cliente
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Cliente', 'UPDATE', NEW.id_cliente,
            CONCAT('nombre: ', OLD.nombre_cliente, ' -> ', NEW.nombre_cliente,
                   ' | correo: ', OLD.correo, ' -> ', NEW.correo,
                   ' | teléfono: ', IFNULL(OLD.telefono, 'ninguno'), ' -> ', IFNULL(NEW.telefono, 'ninguno')));
END //

CREATE TRIGGER trg_direccion_bi
BEFORE INSERT ON Direccion_Envio
FOR EACH ROW
BEGIN
    SET NEW.direccion_exacta = TRIM(NEW.direccion_exacta);
    IF CHAR_LENGTH(IFNULL(NEW.direccion_exacta, '')) < 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La dirección debe tener al menos 5 caracteres';
    END IF;
    IF (SELECT COUNT(*) FROM Direccion_Envio WHERE id_cliente = NEW.id_cliente) >= 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un cliente no puede tener más de 5 direcciones de envío';
    END IF;
END //

CREATE TRIGGER trg_direccion_ai
AFTER INSERT ON Direccion_Envio
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Direccion_Envio', 'INSERT', NEW.id_direccion,
            CONCAT('Cliente ', NEW.id_cliente, ': ', NEW.direccion_exacta, ' (municipio ', NEW.id_municipio, ')'));
END //

CREATE TRIGGER trg_carrito_bi
BEFORE INSERT ON Carrito_Compras
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Cliente WHERE id_cliente = NEW.id_cliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede crear un carrito para un cliente inexistente';
    END IF;
    SET NEW.fecha_creacion = NOW();
END //

CREATE TRIGGER trg_carrito_ai
AFTER INSERT ON Carrito_Compras
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Carrito_Compras', 'INSERT', NEW.id_carrito, CONCAT('Carrito creado para el cliente ', NEW.id_cliente));
END //

CREATE TRIGGER trg_item_carrito_bi
BEFORE INSERT ON Item_Carrito
FOR EACH ROW
BEGIN
    DECLARE v_stock INT;
    DECLARE v_estado VARCHAR(10);

    SELECT stock_actual, estado_producto INTO v_stock, v_estado
    FROM Producto WHERE id_producto = NEW.id_producto;

    IF v_estado IS NULL OR v_estado <> 'Activo' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se pueden agregar al carrito productos activos';
    END IF;
    IF NEW.cantidad_solicitada IS NULL OR NEW.cantidad_solicitada <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad solicitada debe ser mayor que 0';
    END IF;
    IF NEW.cantidad_solicitada > v_stock THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad solicitada supera el stock disponible';
    END IF;
END //

CREATE TRIGGER trg_item_carrito_ai
AFTER INSERT ON Item_Carrito
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Item_Carrito', 'INSERT', NEW.id_item,
            CONCAT('Carrito ', NEW.id_carrito, ': producto ', NEW.id_producto, ' x', NEW.cantidad_solicitada));
END //

CREATE TRIGGER trg_item_carrito_bu
BEFORE UPDATE ON Item_Carrito
FOR EACH ROW
BEGIN
    DECLARE v_stock INT;

    IF NEW.id_carrito <> OLD.id_carrito OR NEW.id_producto <> OLD.id_producto THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un ítem del carrito no puede cambiar de carrito ni de producto';
    END IF;

    SELECT stock_actual INTO v_stock FROM Producto WHERE id_producto = NEW.id_producto;
    IF NEW.cantidad_solicitada > v_stock THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cantidad solicitada supera el stock disponible';
    END IF;
END //

CREATE TRIGGER trg_item_carrito_au
AFTER UPDATE ON Item_Carrito
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Item_Carrito', 'UPDATE', NEW.id_item,
            CONCAT('Carrito ', NEW.id_carrito, ': producto ', NEW.id_producto, ' cantidad ',
                   OLD.cantidad_solicitada, ' -> ', NEW.cantidad_solicitada));
END //

CREATE TRIGGER trg_item_carrito_bd
BEFORE DELETE ON Item_Carrito
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Carrito_Compras WHERE id_carrito = OLD.id_carrito) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El ítem no pertenece a un carrito válido';
    END IF;
END //

CREATE TRIGGER trg_item_carrito_ad
AFTER DELETE ON Item_Carrito
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Item_Carrito', 'DELETE', OLD.id_item,
            CONCAT('Carrito ', OLD.id_carrito, ': retirado producto ', OLD.id_producto, ' x', OLD.cantidad_solicitada));
END //

CREATE TRIGGER trg_estado_pedido_bi
BEFORE INSERT ON Estado_Pedido
FOR EACH ROW
BEGIN
    SET NEW.nombre_estado = TRIM(NEW.nombre_estado);
    IF IFNULL(NEW.nombre_estado, '') = '' OR NEW.nombre_estado REGEXP '[0-9]' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nombre de estado inválido: no puede estar vacío ni contener números';
    END IF;
END //

CREATE TRIGGER trg_estado_pedido_ai
AFTER INSERT ON Estado_Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Estado_Pedido', 'INSERT', NEW.id_estado, CONCAT('Alta de estado: ', NEW.nombre_estado));
END //

CREATE TRIGGER trg_estado_pedido_bu
BEFORE UPDATE ON Estado_Pedido
FOR EACH ROW
BEGIN
    IF OLD.nombre_estado IN ('Pendiente', 'Enviado', 'Entregado', 'Cancelado')
       AND NEW.nombre_estado <> OLD.nombre_estado THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Los estados base del flujo de pedidos no se pueden renombrar';
    END IF;
END //

CREATE TRIGGER trg_estado_pedido_bd
BEFORE DELETE ON Estado_Pedido
FOR EACH ROW
BEGIN
    IF OLD.nombre_estado IN ('Pendiente', 'Enviado', 'Entregado', 'Cancelado') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Los estados base del flujo de pedidos no se pueden eliminar';
    END IF;
END //

CREATE TRIGGER trg_metodo_pago_bi
BEFORE INSERT ON Metodo_Pago
FOR EACH ROW
BEGIN
    SET NEW.tipo_pago = TRIM(NEW.tipo_pago);
    SET NEW.pasarela = TRIM(NEW.pasarela);
    IF IFNULL(NEW.tipo_pago, '') = '' OR IFNULL(NEW.pasarela, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo de pago y pasarela son obligatorios';
    END IF;
END //

CREATE TRIGGER trg_metodo_pago_ai
AFTER INSERT ON Metodo_Pago
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Metodo_Pago', 'INSERT', NEW.id_metodo, CONCAT('Alta de método de pago: ', NEW.tipo_pago, ' / ', NEW.pasarela));
END //

CREATE TRIGGER trg_pedido_bi
BEFORE INSERT ON Pedido
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Estado_Pedido WHERE id_estado = NEW.id_estado AND nombre_estado = 'Pendiente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Todo pedido debe crearse en estado Pendiente';
    END IF;
    SET NEW.fecha_pedido = NOW();
END //

CREATE TRIGGER trg_pedido_ai
AFTER INSERT ON Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Pedido', 'INSERT', NEW.id_pedido, CONCAT('Pedido creado con dirección ', NEW.id_direccion));
END //

CREATE TRIGGER trg_pedido_bu
BEFORE UPDATE ON Pedido
FOR EACH ROW
BEGIN
    DECLARE v_actual VARCHAR(50);
    DECLARE v_nuevo VARCHAR(50);

    SELECT nombre_estado INTO v_actual FROM Estado_Pedido WHERE id_estado = OLD.id_estado;
    SELECT nombre_estado INTO v_nuevo FROM Estado_Pedido WHERE id_estado = NEW.id_estado;

    IF NEW.fecha_pedido <> OLD.fecha_pedido THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La fecha del pedido no se puede modificar';
    END IF;
    IF NEW.id_direccion <> OLD.id_direccion AND v_actual <> 'Pendiente' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se puede cambiar la dirección de un pedido Pendiente';
    END IF;
    IF NEW.id_estado <> OLD.id_estado
       AND NOT ( (v_actual = 'Pendiente' AND v_nuevo IN ('Enviado', 'Cancelado'))
              OR (v_actual = 'Enviado'   AND v_nuevo = 'Entregado') ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transición de estado del pedido no permitida';
    END IF;
END //

CREATE TRIGGER trg_pedido_au
AFTER UPDATE ON Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Pedido', 'UPDATE', NEW.id_pedido,
            CONCAT('estado: ',
                   (SELECT nombre_estado FROM Estado_Pedido WHERE id_estado = OLD.id_estado), ' -> ',
                   (SELECT nombre_estado FROM Estado_Pedido WHERE id_estado = NEW.id_estado),
                   ' | dirección: ', OLD.id_direccion, ' -> ', NEW.id_direccion));
END //

CREATE TRIGGER trg_detalle_pedido_bi
BEFORE INSERT ON Detalle_Pedido
FOR EACH ROW
BEGIN
    DECLARE v_precio DECIMAL(12, 2);

    IF NOT EXISTS (SELECT 1
                   FROM Pedido p
                   JOIN Estado_Pedido ep ON ep.id_estado = p.id_estado
                   WHERE p.id_pedido = NEW.id_pedido AND ep.nombre_estado = 'Pendiente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se pueden agregar productos a pedidos en estado Pendiente';
    END IF;

    SELECT precio_cop INTO v_precio FROM Producto WHERE id_producto = NEW.id_producto;
    IF NEW.precio_unitario_cop IS NULL THEN
        SET NEW.precio_unitario_cop = v_precio;
    END IF;
    IF NEW.precio_unitario_cop <> v_precio THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio unitario debe coincidir con el precio vigente del producto';
    END IF;
END //

CREATE TRIGGER trg_detalle_pedido_ai
AFTER INSERT ON Detalle_Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Detalle_Pedido', 'INSERT', NEW.id_detalle,
            CONCAT('Pedido ', NEW.id_pedido, ': producto ', NEW.id_producto, ' x', NEW.cantidad,
                   ' a $', NEW.precio_unitario_cop));
END //

CREATE TRIGGER trg_detalle_pedido_bu
BEFORE UPDATE ON Detalle_Pedido
FOR EACH ROW
BEGIN
    IF NEW.id_pedido <> OLD.id_pedido OR NEW.id_producto <> OLD.id_producto THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un detalle no puede cambiar de pedido ni de producto';
    END IF;
    IF NEW.precio_unitario_cop <> OLD.precio_unitario_cop THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El precio unitario de un detalle no se puede modificar';
    END IF;
    IF NOT EXISTS (SELECT 1
                   FROM Pedido p
                   JOIN Estado_Pedido ep ON ep.id_estado = p.id_estado
                   WHERE p.id_pedido = NEW.id_pedido AND ep.nombre_estado = 'Pendiente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se puede modificar el detalle de pedidos en estado Pendiente';
    END IF;
END //

CREATE TRIGGER trg_detalle_pedido_au
AFTER UPDATE ON Detalle_Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Detalle_Pedido', 'UPDATE', NEW.id_detalle,
            CONCAT('Pedido ', NEW.id_pedido, ': producto ', NEW.id_producto, ' cantidad ',
                   OLD.cantidad, ' -> ', NEW.cantidad));
END //

CREATE TRIGGER trg_transaccion_bi
BEFORE INSERT ON Transaccion_Pago
FOR EACH ROW
BEGIN
    DECLARE v_estado VARCHAR(50);
    DECLARE v_total DECIMAL(12, 2);
    DECLARE v_pagado DECIMAL(12, 2);

    IF NEW.estado_transaccion NOT IN ('Aprobado', 'Rechazado', 'Pendiente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una transacción nueva solo puede ser Aprobado, Rechazado o Pendiente';
    END IF;
    IF NEW.valor_pagado IS NULL OR NEW.valor_pagado <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El valor pagado debe ser mayor que 0';
    END IF;

    SELECT ep.nombre_estado INTO v_estado
    FROM Pedido p JOIN Estado_Pedido ep ON ep.id_estado = p.id_estado
    WHERE p.id_pedido = NEW.id_pedido;
    IF v_estado = 'Cancelado' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se pueden registrar pagos de un pedido cancelado';
    END IF;

    IF NEW.estado_transaccion = 'Aprobado' THEN
        SELECT IFNULL(SUM(cantidad * precio_unitario_cop), 0) INTO v_total
        FROM Detalle_Pedido WHERE id_pedido = NEW.id_pedido;
        SELECT IFNULL(SUM(valor_pagado), 0) INTO v_pagado
        FROM Transaccion_Pago WHERE id_pedido = NEW.id_pedido AND estado_transaccion = 'Aprobado';
        IF v_pagado + NEW.valor_pagado > v_total THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pago aprobado supera el saldo pendiente del pedido';
        END IF;
    END IF;

    SET NEW.fecha_pago = NOW();
END //

CREATE TRIGGER trg_transaccion_ai
AFTER INSERT ON Transaccion_Pago
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Transaccion_Pago', 'INSERT', NEW.id_transaccion,
            CONCAT('Pedido ', NEW.id_pedido, ': pago ', NEW.estado_transaccion, ' por $', NEW.valor_pagado,
                   ' con método ', NEW.id_metodo));
END //

CREATE TRIGGER trg_transaccion_bu
BEFORE UPDATE ON Transaccion_Pago
FOR EACH ROW
BEGIN
    IF NEW.id_pedido <> OLD.id_pedido OR NEW.id_metodo <> OLD.id_metodo
       OR NEW.valor_pagado <> OLD.valor_pagado OR NEW.fecha_pago <> OLD.fecha_pago THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'De una transacción solo se puede cambiar su estado';
    END IF;
    IF NEW.estado_transaccion <> OLD.estado_transaccion
       AND NOT ( (OLD.estado_transaccion = 'Pendiente' AND NEW.estado_transaccion IN ('Aprobado', 'Rechazado'))
              OR (OLD.estado_transaccion = 'Aprobado' AND NEW.estado_transaccion = 'Reembolso pendiente')
              OR (OLD.estado_transaccion = 'Reembolso pendiente' AND NEW.estado_transaccion = 'Reembolsado') ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transición de estado de la transacción no permitida';
    END IF;
END //

CREATE TRIGGER trg_transaccion_au
AFTER UPDATE ON Transaccion_Pago
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Transaccion_Pago', 'UPDATE', NEW.id_transaccion,
            CONCAT('Pedido ', NEW.id_pedido, ': estado ', OLD.estado_transaccion, ' -> ', NEW.estado_transaccion));
END //

CREATE TRIGGER trg_resena_bi
BEFORE INSERT ON Resena_Producto
FOR EACH ROW
BEGIN
    IF NEW.calificacion_estrellas IS NULL OR NEW.calificacion_estrellas NOT BETWEEN 1 AND 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La calificación debe estar entre 1 y 5 estrellas';
    END IF;
    IF NOT EXISTS (
        SELECT 1
        FROM Pedido p
        JOIN Direccion_Envio de ON de.id_direccion = p.id_direccion
        JOIN Estado_Pedido ep ON ep.id_estado = p.id_estado
        JOIN Detalle_Pedido dp ON dp.id_pedido = p.id_pedido
        WHERE de.id_cliente = NEW.id_cliente
          AND dp.id_producto = NEW.id_producto
          AND ep.nombre_estado = 'Entregado'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo puede reseñar un cliente que recibió el producto';
    END IF;
    IF EXISTS (SELECT 1 FROM Resena_Producto WHERE id_producto = NEW.id_producto AND id_cliente = NEW.id_cliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cliente ya reseñó este producto';
    END IF;
    SET NEW.comentarios = NULLIF(TRIM(NEW.comentarios), '');
    SET NEW.fecha_resena = NOW();
END //

CREATE TRIGGER trg_resena_ai
AFTER INSERT ON Resena_Producto
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Resena_Producto', 'INSERT', NEW.id_resena,
            CONCAT('Cliente ', NEW.id_cliente, ' calificó el producto ', NEW.id_producto,
                   ' con ', NEW.calificacion_estrellas, ' estrellas'));
END //

CREATE TRIGGER trg_busqueda_bi
BEFORE INSERT ON Busqueda_Semantica
FOR EACH ROW
BEGIN
    SET NEW.texto_consulta = TRIM(NEW.texto_consulta);
    IF IFNULL(NEW.texto_consulta, '') = '' OR CHAR_LENGTH(NEW.texto_consulta) > 500 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El texto de la consulta debe tener entre 1 y 500 caracteres';
    END IF;
    IF NEW.embedding IS NOT NULL
       AND (JSON_TYPE(NEW.embedding) <> 'ARRAY' OR JSON_LENGTH(NEW.embedding) = 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El embedding debe ser un arreglo JSON no vacío';
    END IF;
    SET NEW.fecha_busqueda = NOW();
END //

CREATE TRIGGER trg_busqueda_ai
AFTER INSERT ON Busqueda_Semantica
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_Operacion (tabla_afectada, operacion, id_registro, detalle)
    VALUES ('Busqueda_Semantica', 'INSERT', NEW.id_busqueda,
            CONCAT('Cliente ', IFNULL(NEW.id_cliente, 'anónimo'), ': ', LEFT(NEW.texto_consulta, 100)));
END //

CREATE TRIGGER trg_registro_consulta_bi
BEFORE INSERT ON Registro_Consulta
FOR EACH ROW
BEGIN
    IF NEW.nombre_procedimiento IS NULL OR NEW.nombre_procedimiento NOT IN (
        'sp_consultar_catalogo', 'sp_consultar_ficha_producto', 'sp_consultar_carrito',
        'sp_consultar_pedido', 'sp_historial_pedidos_cliente', 'sp_consultar_kardex_producto') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Procedimiento de consulta no reconocido';
    END IF;
    SET NEW.usuario_bd = USER();
    SET NEW.fecha_consulta = NOW();
END //

CREATE TRIGGER trg_registro_consulta_ai
AFTER INSERT ON Registro_Consulta
FOR EACH ROW
BEGIN
    INSERT INTO Estadistica_Consulta (nombre_procedimiento, total_consultas, ultima_consulta, ultimo_usuario)
    VALUES (NEW.nombre_procedimiento, 1, NEW.fecha_consulta, NEW.usuario_bd)
    ON DUPLICATE KEY UPDATE total_consultas = total_consultas + 1,
                            ultima_consulta = VALUES(ultima_consulta),
                            ultimo_usuario = VALUES(ultimo_usuario);
END //

CREATE TRIGGER trg_registro_consulta_bu
BEFORE UPDATE ON Registro_Consulta
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El registro de consultas no se puede modificar';
END //

CREATE TRIGGER trg_registro_consulta_bd
BEFORE DELETE ON Registro_Consulta
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El registro de consultas no se puede eliminar';
END //

DELIMITER ;

CREATE VIEW vw_catalogo_activo AS
SELECT id_producto, nombre_producto, precio_cop, stock_actual
FROM Producto
WHERE estado_producto = 'Activo' AND stock_actual > 0;

CREATE VIEW vw_reporte_pedidos_cliente AS
SELECT c.id_cliente, c.nombre_cliente, p.id_pedido, p.fecha_pedido, ep.nombre_estado,
       m.nombre_municipio AS ciudad_destino, d.nombre_departamento AS departamento_destino,
       COALESCE(SUM(dp.cantidad * dp.precio_unitario_cop), 0) AS monto_total_cop
FROM Pedido p
JOIN Direccion_Envio de ON p.id_direccion = de.id_direccion
JOIN Cliente c ON de.id_cliente = c.id_cliente
JOIN Municipio m ON de.id_municipio = m.id_municipio
JOIN Departamento d ON m.id_departamento = d.id_departamento
JOIN Estado_Pedido ep ON p.id_estado = ep.id_estado
LEFT JOIN Detalle_Pedido dp ON dp.id_pedido = p.id_pedido
GROUP BY c.id_cliente, c.nombre_cliente, p.id_pedido, p.fecha_pedido, ep.nombre_estado,
         m.nombre_municipio, d.nombre_departamento;

CREATE VIEW vw_alerta_inventario_critico AS
SELECT p.id_producto, p.nombre_producto, p.stock_actual, p.stock_minimo, ib.ubicacion_bodega,
       CASE WHEN p.stock_actual = 0 THEN 'Agotado' ELSE 'Stock bajo' END AS situacion_stock
FROM Producto p
LEFT JOIN Inventario_Bodega ib ON p.id_producto = ib.id_producto
WHERE p.stock_actual <= p.stock_minimo;

-- =====================================================================
-- BITÁCORA GENERAL DE LA BASE DE DATOS (Bitacora_BD)
-- Registra cada INSERT, UPDATE y DELETE de todas las tablas de negocio,
-- guardando la fila completa antes y después del cambio (JSON), las
-- columnas modificadas, el usuario que conectó, el usuario efectivo,
-- el id de conexión y la fecha con microsegundos.
-- La bitácora es de solo inserción: no se puede modificar ni borrar.
-- Nota: las filas borradas por ON DELETE CASCADE no disparan triggers
-- en MySQL, por eso no quedan registradas aquí.
-- =====================================================================

CREATE TABLE Bitacora_BD (
    id_bitacora BIGINT AUTO_INCREMENT PRIMARY KEY,
    tabla_afectada VARCHAR(64) NOT NULL,
    operacion ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    id_registro VARCHAR(100) NOT NULL,
    datos_anteriores JSON NULL,
    datos_nuevos JSON NULL,
    columnas_modificadas VARCHAR(1000) NULL,
    usuario_conexion VARCHAR(100) NOT NULL,
    usuario_efectivo VARCHAR(100) NOT NULL,
    id_conexion BIGINT UNSIGNED NOT NULL,
    fecha_operacion DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    INDEX idx_bitacora_tabla_registro (tabla_afectada, id_registro),
    INDEX idx_bitacora_fecha (fecha_operacion),
    INDEX idx_bitacora_usuario (usuario_conexion)
);

DELIMITER //

CREATE TRIGGER trg_bitacora_bd_bi
BEFORE INSERT ON Bitacora_BD
FOR EACH ROW
BEGIN
    IF IFNULL(TRIM(NEW.tabla_afectada), '') = '' OR IFNULL(TRIM(NEW.id_registro), '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La bitácora general requiere tabla e identificador del registro';
    END IF;
    SET NEW.usuario_conexion = USER();
    SET NEW.usuario_efectivo = CURRENT_USER();
    SET NEW.id_conexion = CONNECTION_ID();
    SET NEW.fecha_operacion = NOW(6);
END //

CREATE TRIGGER trg_bitacora_bd_bu
BEFORE UPDATE ON Bitacora_BD
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La bitácora general no se puede modificar';
END //

CREATE TRIGGER trg_bitacora_bd_bd
BEFORE DELETE ON Bitacora_BD
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La bitácora general no se puede eliminar';
END //

-- Departamento
CREATE TRIGGER trg_bit_departamento_ai
AFTER INSERT ON Departamento
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Departamento', 'INSERT', NEW.id_departamento, NULL,
            JSON_OBJECT('id_departamento', NEW.id_departamento, 'nombre_departamento', NEW.nombre_departamento));
END //

CREATE TRIGGER trg_bit_departamento_au
AFTER UPDATE ON Departamento
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_departamento <=> NEW.id_departamento, NULL, 'id_departamento'),
        IF(OLD.nombre_departamento <=> NEW.nombre_departamento, NULL, 'nombre_departamento'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Departamento', 'UPDATE', NEW.id_departamento,
                JSON_OBJECT('id_departamento', OLD.id_departamento, 'nombre_departamento', OLD.nombre_departamento),
                JSON_OBJECT('id_departamento', NEW.id_departamento, 'nombre_departamento', NEW.nombre_departamento),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_departamento_ad
AFTER DELETE ON Departamento
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Departamento', 'DELETE', OLD.id_departamento,
            JSON_OBJECT('id_departamento', OLD.id_departamento, 'nombre_departamento', OLD.nombre_departamento), NULL);
END //

-- Municipio
CREATE TRIGGER trg_bit_municipio_ai
AFTER INSERT ON Municipio
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Municipio', 'INSERT', NEW.id_municipio, NULL,
            JSON_OBJECT('id_municipio', NEW.id_municipio, 'nombre_municipio', NEW.nombre_municipio, 'id_departamento', NEW.id_departamento));
END //

CREATE TRIGGER trg_bit_municipio_au
AFTER UPDATE ON Municipio
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_municipio <=> NEW.id_municipio, NULL, 'id_municipio'),
        IF(OLD.nombre_municipio <=> NEW.nombre_municipio, NULL, 'nombre_municipio'),
        IF(OLD.id_departamento <=> NEW.id_departamento, NULL, 'id_departamento'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Municipio', 'UPDATE', NEW.id_municipio,
                JSON_OBJECT('id_municipio', OLD.id_municipio, 'nombre_municipio', OLD.nombre_municipio, 'id_departamento', OLD.id_departamento),
                JSON_OBJECT('id_municipio', NEW.id_municipio, 'nombre_municipio', NEW.nombre_municipio, 'id_departamento', NEW.id_departamento),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_municipio_ad
AFTER DELETE ON Municipio
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Municipio', 'DELETE', OLD.id_municipio,
            JSON_OBJECT('id_municipio', OLD.id_municipio, 'nombre_municipio', OLD.nombre_municipio, 'id_departamento', OLD.id_departamento), NULL);
END //

-- Taller_Artesanal
CREATE TRIGGER trg_bit_taller_artesanal_ai
AFTER INSERT ON Taller_Artesanal
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Taller_Artesanal', 'INSERT', NEW.id_taller, NULL,
            JSON_OBJECT('id_taller', NEW.id_taller, 'ubicacion', NEW.ubicacion, 'capacidad_productiva', NEW.capacidad_productiva, 'id_municipio', NEW.id_municipio));
END //

CREATE TRIGGER trg_bit_taller_artesanal_au
AFTER UPDATE ON Taller_Artesanal
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_taller <=> NEW.id_taller, NULL, 'id_taller'),
        IF(OLD.ubicacion <=> NEW.ubicacion, NULL, 'ubicacion'),
        IF(OLD.capacidad_productiva <=> NEW.capacidad_productiva, NULL, 'capacidad_productiva'),
        IF(OLD.id_municipio <=> NEW.id_municipio, NULL, 'id_municipio'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Taller_Artesanal', 'UPDATE', NEW.id_taller,
                JSON_OBJECT('id_taller', OLD.id_taller, 'ubicacion', OLD.ubicacion, 'capacidad_productiva', OLD.capacidad_productiva, 'id_municipio', OLD.id_municipio),
                JSON_OBJECT('id_taller', NEW.id_taller, 'ubicacion', NEW.ubicacion, 'capacidad_productiva', NEW.capacidad_productiva, 'id_municipio', NEW.id_municipio),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_taller_artesanal_ad
AFTER DELETE ON Taller_Artesanal
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Taller_Artesanal', 'DELETE', OLD.id_taller,
            JSON_OBJECT('id_taller', OLD.id_taller, 'ubicacion', OLD.ubicacion, 'capacidad_productiva', OLD.capacidad_productiva, 'id_municipio', OLD.id_municipio), NULL);
END //

-- Artesano
CREATE TRIGGER trg_bit_artesano_ai
AFTER INSERT ON Artesano
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Artesano', 'INSERT', NEW.id_artesano, NULL,
            JSON_OBJECT('id_artesano', NEW.id_artesano, 'nombre_artesano', NEW.nombre_artesano, 'apellido_artesano', NEW.apellido_artesano, 'documento', NEW.documento, 'id_municipio_origen', NEW.id_municipio_origen, 'id_taller', NEW.id_taller));
END //

CREATE TRIGGER trg_bit_artesano_au
AFTER UPDATE ON Artesano
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_artesano <=> NEW.id_artesano, NULL, 'id_artesano'),
        IF(OLD.nombre_artesano <=> NEW.nombre_artesano, NULL, 'nombre_artesano'),
        IF(OLD.apellido_artesano <=> NEW.apellido_artesano, NULL, 'apellido_artesano'),
        IF(OLD.documento <=> NEW.documento, NULL, 'documento'),
        IF(OLD.id_municipio_origen <=> NEW.id_municipio_origen, NULL, 'id_municipio_origen'),
        IF(OLD.id_taller <=> NEW.id_taller, NULL, 'id_taller'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Artesano', 'UPDATE', NEW.id_artesano,
                JSON_OBJECT('id_artesano', OLD.id_artesano, 'nombre_artesano', OLD.nombre_artesano, 'apellido_artesano', OLD.apellido_artesano, 'documento', OLD.documento, 'id_municipio_origen', OLD.id_municipio_origen, 'id_taller', OLD.id_taller),
                JSON_OBJECT('id_artesano', NEW.id_artesano, 'nombre_artesano', NEW.nombre_artesano, 'apellido_artesano', NEW.apellido_artesano, 'documento', NEW.documento, 'id_municipio_origen', NEW.id_municipio_origen, 'id_taller', NEW.id_taller),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_artesano_ad
AFTER DELETE ON Artesano
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Artesano', 'DELETE', OLD.id_artesano,
            JSON_OBJECT('id_artesano', OLD.id_artesano, 'nombre_artesano', OLD.nombre_artesano, 'apellido_artesano', OLD.apellido_artesano, 'documento', OLD.documento, 'id_municipio_origen', OLD.id_municipio_origen, 'id_taller', OLD.id_taller), NULL);
END //

-- Tecnica
CREATE TRIGGER trg_bit_tecnica_ai
AFTER INSERT ON Tecnica
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Tecnica', 'INSERT', NEW.id_tecnica, NULL,
            JSON_OBJECT('id_tecnica', NEW.id_tecnica, 'nombre_tecnica', NEW.nombre_tecnica, 'descripcion', NEW.descripcion));
END //

CREATE TRIGGER trg_bit_tecnica_au
AFTER UPDATE ON Tecnica
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_tecnica <=> NEW.id_tecnica, NULL, 'id_tecnica'),
        IF(OLD.nombre_tecnica <=> NEW.nombre_tecnica, NULL, 'nombre_tecnica'),
        IF(OLD.descripcion <=> NEW.descripcion, NULL, 'descripcion'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Tecnica', 'UPDATE', NEW.id_tecnica,
                JSON_OBJECT('id_tecnica', OLD.id_tecnica, 'nombre_tecnica', OLD.nombre_tecnica, 'descripcion', OLD.descripcion),
                JSON_OBJECT('id_tecnica', NEW.id_tecnica, 'nombre_tecnica', NEW.nombre_tecnica, 'descripcion', NEW.descripcion),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_tecnica_ad
AFTER DELETE ON Tecnica
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Tecnica', 'DELETE', OLD.id_tecnica,
            JSON_OBJECT('id_tecnica', OLD.id_tecnica, 'nombre_tecnica', OLD.nombre_tecnica, 'descripcion', OLD.descripcion), NULL);
END //

-- Artesano_Tecnica
CREATE TRIGGER trg_bit_artesano_tecnica_ai
AFTER INSERT ON Artesano_Tecnica
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Artesano_Tecnica', 'INSERT', CONCAT_WS('-', NEW.id_artesano, NEW.id_tecnica), NULL,
            JSON_OBJECT('id_artesano', NEW.id_artesano, 'id_tecnica', NEW.id_tecnica));
END //

CREATE TRIGGER trg_bit_artesano_tecnica_au
AFTER UPDATE ON Artesano_Tecnica
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_artesano <=> NEW.id_artesano, NULL, 'id_artesano'),
        IF(OLD.id_tecnica <=> NEW.id_tecnica, NULL, 'id_tecnica'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Artesano_Tecnica', 'UPDATE', CONCAT_WS('-', NEW.id_artesano, NEW.id_tecnica),
                JSON_OBJECT('id_artesano', OLD.id_artesano, 'id_tecnica', OLD.id_tecnica),
                JSON_OBJECT('id_artesano', NEW.id_artesano, 'id_tecnica', NEW.id_tecnica),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_artesano_tecnica_ad
AFTER DELETE ON Artesano_Tecnica
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Artesano_Tecnica', 'DELETE', CONCAT_WS('-', OLD.id_artesano, OLD.id_tecnica),
            JSON_OBJECT('id_artesano', OLD.id_artesano, 'id_tecnica', OLD.id_tecnica), NULL);
END //

-- Feria
CREATE TRIGGER trg_bit_feria_ai
AFTER INSERT ON Feria
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Feria', 'INSERT', NEW.id_feria, NULL,
            JSON_OBJECT('id_feria', NEW.id_feria, 'nombre_feria', NEW.nombre_feria, 'fecha_inicio', NEW.fecha_inicio, 'fecha_fin', NEW.fecha_fin));
END //

CREATE TRIGGER trg_bit_feria_au
AFTER UPDATE ON Feria
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_feria <=> NEW.id_feria, NULL, 'id_feria'),
        IF(OLD.nombre_feria <=> NEW.nombre_feria, NULL, 'nombre_feria'),
        IF(OLD.fecha_inicio <=> NEW.fecha_inicio, NULL, 'fecha_inicio'),
        IF(OLD.fecha_fin <=> NEW.fecha_fin, NULL, 'fecha_fin'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Feria', 'UPDATE', NEW.id_feria,
                JSON_OBJECT('id_feria', OLD.id_feria, 'nombre_feria', OLD.nombre_feria, 'fecha_inicio', OLD.fecha_inicio, 'fecha_fin', OLD.fecha_fin),
                JSON_OBJECT('id_feria', NEW.id_feria, 'nombre_feria', NEW.nombre_feria, 'fecha_inicio', NEW.fecha_inicio, 'fecha_fin', NEW.fecha_fin),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_feria_ad
AFTER DELETE ON Feria
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Feria', 'DELETE', OLD.id_feria,
            JSON_OBJECT('id_feria', OLD.id_feria, 'nombre_feria', OLD.nombre_feria, 'fecha_inicio', OLD.fecha_inicio, 'fecha_fin', OLD.fecha_fin), NULL);
END //

-- Participacion_Feria
CREATE TRIGGER trg_bit_participacion_feria_ai
AFTER INSERT ON Participacion_Feria
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Participacion_Feria', 'INSERT', CONCAT_WS('-', NEW.id_feria, NEW.id_artesano), NULL,
            JSON_OBJECT('id_feria', NEW.id_feria, 'id_artesano', NEW.id_artesano));
END //

CREATE TRIGGER trg_bit_participacion_feria_au
AFTER UPDATE ON Participacion_Feria
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_feria <=> NEW.id_feria, NULL, 'id_feria'),
        IF(OLD.id_artesano <=> NEW.id_artesano, NULL, 'id_artesano'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Participacion_Feria', 'UPDATE', CONCAT_WS('-', NEW.id_feria, NEW.id_artesano),
                JSON_OBJECT('id_feria', OLD.id_feria, 'id_artesano', OLD.id_artesano),
                JSON_OBJECT('id_feria', NEW.id_feria, 'id_artesano', NEW.id_artesano),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_participacion_feria_ad
AFTER DELETE ON Participacion_Feria
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Participacion_Feria', 'DELETE', CONCAT_WS('-', OLD.id_feria, OLD.id_artesano),
            JSON_OBJECT('id_feria', OLD.id_feria, 'id_artesano', OLD.id_artesano), NULL);
END //

-- Categoria_Producto
CREATE TRIGGER trg_bit_categoria_producto_ai
AFTER INSERT ON Categoria_Producto
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Categoria_Producto', 'INSERT', NEW.id_categoria, NULL,
            JSON_OBJECT('id_categoria', NEW.id_categoria, 'nombre_categoria', NEW.nombre_categoria, 'descripcion_categoria', NEW.descripcion_categoria));
END //

CREATE TRIGGER trg_bit_categoria_producto_au
AFTER UPDATE ON Categoria_Producto
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_categoria <=> NEW.id_categoria, NULL, 'id_categoria'),
        IF(OLD.nombre_categoria <=> NEW.nombre_categoria, NULL, 'nombre_categoria'),
        IF(OLD.descripcion_categoria <=> NEW.descripcion_categoria, NULL, 'descripcion_categoria'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Categoria_Producto', 'UPDATE', NEW.id_categoria,
                JSON_OBJECT('id_categoria', OLD.id_categoria, 'nombre_categoria', OLD.nombre_categoria, 'descripcion_categoria', OLD.descripcion_categoria),
                JSON_OBJECT('id_categoria', NEW.id_categoria, 'nombre_categoria', NEW.nombre_categoria, 'descripcion_categoria', NEW.descripcion_categoria),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_categoria_producto_ad
AFTER DELETE ON Categoria_Producto
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Categoria_Producto', 'DELETE', OLD.id_categoria,
            JSON_OBJECT('id_categoria', OLD.id_categoria, 'nombre_categoria', OLD.nombre_categoria, 'descripcion_categoria', OLD.descripcion_categoria), NULL);
END //

-- Producto
CREATE TRIGGER trg_bit_producto_ai
AFTER INSERT ON Producto
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Producto', 'INSERT', NEW.id_producto, NULL,
            JSON_OBJECT('id_producto', NEW.id_producto, 'nombre_producto', NEW.nombre_producto, 'precio_cop', NEW.precio_cop, 'stock_actual', NEW.stock_actual, 'stock_minimo', NEW.stock_minimo, 'estado_producto', NEW.estado_producto, 'id_categoria', NEW.id_categoria, 'id_artesano', NEW.id_artesano, 'id_tecnica', NEW.id_tecnica));
END //

CREATE TRIGGER trg_bit_producto_au
AFTER UPDATE ON Producto
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_producto <=> NEW.id_producto, NULL, 'id_producto'),
        IF(OLD.nombre_producto <=> NEW.nombre_producto, NULL, 'nombre_producto'),
        IF(OLD.precio_cop <=> NEW.precio_cop, NULL, 'precio_cop'),
        IF(OLD.stock_actual <=> NEW.stock_actual, NULL, 'stock_actual'),
        IF(OLD.stock_minimo <=> NEW.stock_minimo, NULL, 'stock_minimo'),
        IF(OLD.estado_producto <=> NEW.estado_producto, NULL, 'estado_producto'),
        IF(OLD.id_categoria <=> NEW.id_categoria, NULL, 'id_categoria'),
        IF(OLD.id_artesano <=> NEW.id_artesano, NULL, 'id_artesano'),
        IF(OLD.id_tecnica <=> NEW.id_tecnica, NULL, 'id_tecnica'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Producto', 'UPDATE', NEW.id_producto,
                JSON_OBJECT('id_producto', OLD.id_producto, 'nombre_producto', OLD.nombre_producto, 'precio_cop', OLD.precio_cop, 'stock_actual', OLD.stock_actual, 'stock_minimo', OLD.stock_minimo, 'estado_producto', OLD.estado_producto, 'id_categoria', OLD.id_categoria, 'id_artesano', OLD.id_artesano, 'id_tecnica', OLD.id_tecnica),
                JSON_OBJECT('id_producto', NEW.id_producto, 'nombre_producto', NEW.nombre_producto, 'precio_cop', NEW.precio_cop, 'stock_actual', NEW.stock_actual, 'stock_minimo', NEW.stock_minimo, 'estado_producto', NEW.estado_producto, 'id_categoria', NEW.id_categoria, 'id_artesano', NEW.id_artesano, 'id_tecnica', NEW.id_tecnica),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_producto_ad
AFTER DELETE ON Producto
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Producto', 'DELETE', OLD.id_producto,
            JSON_OBJECT('id_producto', OLD.id_producto, 'nombre_producto', OLD.nombre_producto, 'precio_cop', OLD.precio_cop, 'stock_actual', OLD.stock_actual, 'stock_minimo', OLD.stock_minimo, 'estado_producto', OLD.estado_producto, 'id_categoria', OLD.id_categoria, 'id_artesano', OLD.id_artesano, 'id_tecnica', OLD.id_tecnica), NULL);
END //

-- Materia_Prima
CREATE TRIGGER trg_bit_materia_prima_ai
AFTER INSERT ON Materia_Prima
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Materia_Prima', 'INSERT', NEW.id_materia, NULL,
            JSON_OBJECT('id_materia', NEW.id_materia, 'nombre_material', NEW.nombre_material, 'tipo_fibra', NEW.tipo_fibra, 'descripcion', NEW.descripcion));
END //

CREATE TRIGGER trg_bit_materia_prima_au
AFTER UPDATE ON Materia_Prima
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_materia <=> NEW.id_materia, NULL, 'id_materia'),
        IF(OLD.nombre_material <=> NEW.nombre_material, NULL, 'nombre_material'),
        IF(OLD.tipo_fibra <=> NEW.tipo_fibra, NULL, 'tipo_fibra'),
        IF(OLD.descripcion <=> NEW.descripcion, NULL, 'descripcion'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Materia_Prima', 'UPDATE', NEW.id_materia,
                JSON_OBJECT('id_materia', OLD.id_materia, 'nombre_material', OLD.nombre_material, 'tipo_fibra', OLD.tipo_fibra, 'descripcion', OLD.descripcion),
                JSON_OBJECT('id_materia', NEW.id_materia, 'nombre_material', NEW.nombre_material, 'tipo_fibra', NEW.tipo_fibra, 'descripcion', NEW.descripcion),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_materia_prima_ad
AFTER DELETE ON Materia_Prima
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Materia_Prima', 'DELETE', OLD.id_materia,
            JSON_OBJECT('id_materia', OLD.id_materia, 'nombre_material', OLD.nombre_material, 'tipo_fibra', OLD.tipo_fibra, 'descripcion', OLD.descripcion), NULL);
END //

-- Producto_Materia_Prima
CREATE TRIGGER trg_bit_producto_materia_prima_ai
AFTER INSERT ON Producto_Materia_Prima
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Producto_Materia_Prima', 'INSERT', CONCAT_WS('-', NEW.id_producto, NEW.id_materia), NULL,
            JSON_OBJECT('id_producto', NEW.id_producto, 'id_materia', NEW.id_materia, 'proporcion_uso', NEW.proporcion_uso));
END //

CREATE TRIGGER trg_bit_producto_materia_prima_au
AFTER UPDATE ON Producto_Materia_Prima
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_producto <=> NEW.id_producto, NULL, 'id_producto'),
        IF(OLD.id_materia <=> NEW.id_materia, NULL, 'id_materia'),
        IF(OLD.proporcion_uso <=> NEW.proporcion_uso, NULL, 'proporcion_uso'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Producto_Materia_Prima', 'UPDATE', CONCAT_WS('-', NEW.id_producto, NEW.id_materia),
                JSON_OBJECT('id_producto', OLD.id_producto, 'id_materia', OLD.id_materia, 'proporcion_uso', OLD.proporcion_uso),
                JSON_OBJECT('id_producto', NEW.id_producto, 'id_materia', NEW.id_materia, 'proporcion_uso', NEW.proporcion_uso),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_producto_materia_prima_ad
AFTER DELETE ON Producto_Materia_Prima
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Producto_Materia_Prima', 'DELETE', CONCAT_WS('-', OLD.id_producto, OLD.id_materia),
            JSON_OBJECT('id_producto', OLD.id_producto, 'id_materia', OLD.id_materia, 'proporcion_uso', OLD.proporcion_uso), NULL);
END //

-- Atributo_Dinamico
CREATE TRIGGER trg_bit_atributo_dinamico_ai
AFTER INSERT ON Atributo_Dinamico
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Atributo_Dinamico', 'INSERT', NEW.id_atributo, NULL,
            JSON_OBJECT('id_atributo', NEW.id_atributo, 'id_producto', NEW.id_producto, 'nombre_atributo', NEW.nombre_atributo, 'valor_atributo', NEW.valor_atributo));
END //

CREATE TRIGGER trg_bit_atributo_dinamico_au
AFTER UPDATE ON Atributo_Dinamico
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_atributo <=> NEW.id_atributo, NULL, 'id_atributo'),
        IF(OLD.id_producto <=> NEW.id_producto, NULL, 'id_producto'),
        IF(OLD.nombre_atributo <=> NEW.nombre_atributo, NULL, 'nombre_atributo'),
        IF(OLD.valor_atributo <=> NEW.valor_atributo, NULL, 'valor_atributo'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Atributo_Dinamico', 'UPDATE', NEW.id_atributo,
                JSON_OBJECT('id_atributo', OLD.id_atributo, 'id_producto', OLD.id_producto, 'nombre_atributo', OLD.nombre_atributo, 'valor_atributo', OLD.valor_atributo),
                JSON_OBJECT('id_atributo', NEW.id_atributo, 'id_producto', NEW.id_producto, 'nombre_atributo', NEW.nombre_atributo, 'valor_atributo', NEW.valor_atributo),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_atributo_dinamico_ad
AFTER DELETE ON Atributo_Dinamico
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Atributo_Dinamico', 'DELETE', OLD.id_atributo,
            JSON_OBJECT('id_atributo', OLD.id_atributo, 'id_producto', OLD.id_producto, 'nombre_atributo', OLD.nombre_atributo, 'valor_atributo', OLD.valor_atributo), NULL);
END //

-- Inventario_Bodega
CREATE TRIGGER trg_bit_inventario_bodega_ai
AFTER INSERT ON Inventario_Bodega
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Inventario_Bodega', 'INSERT', NEW.id_inventario, NULL,
            JSON_OBJECT('id_inventario', NEW.id_inventario, 'id_producto', NEW.id_producto, 'ubicacion_bodega', NEW.ubicacion_bodega, 'ultima_actualizacion', NEW.ultima_actualizacion));
END //

CREATE TRIGGER trg_bit_inventario_bodega_au
AFTER UPDATE ON Inventario_Bodega
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_inventario <=> NEW.id_inventario, NULL, 'id_inventario'),
        IF(OLD.id_producto <=> NEW.id_producto, NULL, 'id_producto'),
        IF(OLD.ubicacion_bodega <=> NEW.ubicacion_bodega, NULL, 'ubicacion_bodega'),
        IF(OLD.ultima_actualizacion <=> NEW.ultima_actualizacion, NULL, 'ultima_actualizacion'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Inventario_Bodega', 'UPDATE', NEW.id_inventario,
                JSON_OBJECT('id_inventario', OLD.id_inventario, 'id_producto', OLD.id_producto, 'ubicacion_bodega', OLD.ubicacion_bodega, 'ultima_actualizacion', OLD.ultima_actualizacion),
                JSON_OBJECT('id_inventario', NEW.id_inventario, 'id_producto', NEW.id_producto, 'ubicacion_bodega', NEW.ubicacion_bodega, 'ultima_actualizacion', NEW.ultima_actualizacion),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_inventario_bodega_ad
AFTER DELETE ON Inventario_Bodega
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Inventario_Bodega', 'DELETE', OLD.id_inventario,
            JSON_OBJECT('id_inventario', OLD.id_inventario, 'id_producto', OLD.id_producto, 'ubicacion_bodega', OLD.ubicacion_bodega, 'ultima_actualizacion', OLD.ultima_actualizacion), NULL);
END //

-- Movimiento_Inventario
CREATE TRIGGER trg_bit_movimiento_inventario_ai
AFTER INSERT ON Movimiento_Inventario
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Movimiento_Inventario', 'INSERT', NEW.id_movimiento, NULL,
            JSON_OBJECT('id_movimiento', NEW.id_movimiento, 'id_producto', NEW.id_producto, 'tipo_movimiento', NEW.tipo_movimiento, 'cantidad', NEW.cantidad, 'fecha_movimiento', NEW.fecha_movimiento, 'observacion', NEW.observacion));
END //

CREATE TRIGGER trg_bit_movimiento_inventario_au
AFTER UPDATE ON Movimiento_Inventario
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_movimiento <=> NEW.id_movimiento, NULL, 'id_movimiento'),
        IF(OLD.id_producto <=> NEW.id_producto, NULL, 'id_producto'),
        IF(OLD.tipo_movimiento <=> NEW.tipo_movimiento, NULL, 'tipo_movimiento'),
        IF(OLD.cantidad <=> NEW.cantidad, NULL, 'cantidad'),
        IF(OLD.fecha_movimiento <=> NEW.fecha_movimiento, NULL, 'fecha_movimiento'),
        IF(OLD.observacion <=> NEW.observacion, NULL, 'observacion'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Movimiento_Inventario', 'UPDATE', NEW.id_movimiento,
                JSON_OBJECT('id_movimiento', OLD.id_movimiento, 'id_producto', OLD.id_producto, 'tipo_movimiento', OLD.tipo_movimiento, 'cantidad', OLD.cantidad, 'fecha_movimiento', OLD.fecha_movimiento, 'observacion', OLD.observacion),
                JSON_OBJECT('id_movimiento', NEW.id_movimiento, 'id_producto', NEW.id_producto, 'tipo_movimiento', NEW.tipo_movimiento, 'cantidad', NEW.cantidad, 'fecha_movimiento', NEW.fecha_movimiento, 'observacion', NEW.observacion),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_movimiento_inventario_ad
AFTER DELETE ON Movimiento_Inventario
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Movimiento_Inventario', 'DELETE', OLD.id_movimiento,
            JSON_OBJECT('id_movimiento', OLD.id_movimiento, 'id_producto', OLD.id_producto, 'tipo_movimiento', OLD.tipo_movimiento, 'cantidad', OLD.cantidad, 'fecha_movimiento', OLD.fecha_movimiento, 'observacion', OLD.observacion), NULL);
END //

-- Cliente
CREATE TRIGGER trg_bit_cliente_ai
AFTER INSERT ON Cliente
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Cliente', 'INSERT', NEW.id_cliente, NULL,
            JSON_OBJECT('id_cliente', NEW.id_cliente, 'nombre_cliente', NEW.nombre_cliente, 'correo', NEW.correo, 'telefono', NEW.telefono));
END //

CREATE TRIGGER trg_bit_cliente_au
AFTER UPDATE ON Cliente
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_cliente <=> NEW.id_cliente, NULL, 'id_cliente'),
        IF(OLD.nombre_cliente <=> NEW.nombre_cliente, NULL, 'nombre_cliente'),
        IF(OLD.correo <=> NEW.correo, NULL, 'correo'),
        IF(OLD.telefono <=> NEW.telefono, NULL, 'telefono'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Cliente', 'UPDATE', NEW.id_cliente,
                JSON_OBJECT('id_cliente', OLD.id_cliente, 'nombre_cliente', OLD.nombre_cliente, 'correo', OLD.correo, 'telefono', OLD.telefono),
                JSON_OBJECT('id_cliente', NEW.id_cliente, 'nombre_cliente', NEW.nombre_cliente, 'correo', NEW.correo, 'telefono', NEW.telefono),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_cliente_ad
AFTER DELETE ON Cliente
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Cliente', 'DELETE', OLD.id_cliente,
            JSON_OBJECT('id_cliente', OLD.id_cliente, 'nombre_cliente', OLD.nombre_cliente, 'correo', OLD.correo, 'telefono', OLD.telefono), NULL);
END //

-- Direccion_Envio
CREATE TRIGGER trg_bit_direccion_envio_ai
AFTER INSERT ON Direccion_Envio
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Direccion_Envio', 'INSERT', NEW.id_direccion, NULL,
            JSON_OBJECT('id_direccion', NEW.id_direccion, 'id_cliente', NEW.id_cliente, 'direccion_exacta', NEW.direccion_exacta, 'id_municipio', NEW.id_municipio));
END //

CREATE TRIGGER trg_bit_direccion_envio_au
AFTER UPDATE ON Direccion_Envio
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_direccion <=> NEW.id_direccion, NULL, 'id_direccion'),
        IF(OLD.id_cliente <=> NEW.id_cliente, NULL, 'id_cliente'),
        IF(OLD.direccion_exacta <=> NEW.direccion_exacta, NULL, 'direccion_exacta'),
        IF(OLD.id_municipio <=> NEW.id_municipio, NULL, 'id_municipio'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Direccion_Envio', 'UPDATE', NEW.id_direccion,
                JSON_OBJECT('id_direccion', OLD.id_direccion, 'id_cliente', OLD.id_cliente, 'direccion_exacta', OLD.direccion_exacta, 'id_municipio', OLD.id_municipio),
                JSON_OBJECT('id_direccion', NEW.id_direccion, 'id_cliente', NEW.id_cliente, 'direccion_exacta', NEW.direccion_exacta, 'id_municipio', NEW.id_municipio),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_direccion_envio_ad
AFTER DELETE ON Direccion_Envio
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Direccion_Envio', 'DELETE', OLD.id_direccion,
            JSON_OBJECT('id_direccion', OLD.id_direccion, 'id_cliente', OLD.id_cliente, 'direccion_exacta', OLD.direccion_exacta, 'id_municipio', OLD.id_municipio), NULL);
END //

-- Carrito_Compras
CREATE TRIGGER trg_bit_carrito_compras_ai
AFTER INSERT ON Carrito_Compras
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Carrito_Compras', 'INSERT', NEW.id_carrito, NULL,
            JSON_OBJECT('id_carrito', NEW.id_carrito, 'id_cliente', NEW.id_cliente, 'fecha_creacion', NEW.fecha_creacion));
END //

CREATE TRIGGER trg_bit_carrito_compras_au
AFTER UPDATE ON Carrito_Compras
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_carrito <=> NEW.id_carrito, NULL, 'id_carrito'),
        IF(OLD.id_cliente <=> NEW.id_cliente, NULL, 'id_cliente'),
        IF(OLD.fecha_creacion <=> NEW.fecha_creacion, NULL, 'fecha_creacion'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Carrito_Compras', 'UPDATE', NEW.id_carrito,
                JSON_OBJECT('id_carrito', OLD.id_carrito, 'id_cliente', OLD.id_cliente, 'fecha_creacion', OLD.fecha_creacion),
                JSON_OBJECT('id_carrito', NEW.id_carrito, 'id_cliente', NEW.id_cliente, 'fecha_creacion', NEW.fecha_creacion),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_carrito_compras_ad
AFTER DELETE ON Carrito_Compras
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Carrito_Compras', 'DELETE', OLD.id_carrito,
            JSON_OBJECT('id_carrito', OLD.id_carrito, 'id_cliente', OLD.id_cliente, 'fecha_creacion', OLD.fecha_creacion), NULL);
END //

-- Item_Carrito
CREATE TRIGGER trg_bit_item_carrito_ai
AFTER INSERT ON Item_Carrito
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Item_Carrito', 'INSERT', NEW.id_item, NULL,
            JSON_OBJECT('id_item', NEW.id_item, 'id_carrito', NEW.id_carrito, 'id_producto', NEW.id_producto, 'cantidad_solicitada', NEW.cantidad_solicitada));
END //

CREATE TRIGGER trg_bit_item_carrito_au
AFTER UPDATE ON Item_Carrito
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_item <=> NEW.id_item, NULL, 'id_item'),
        IF(OLD.id_carrito <=> NEW.id_carrito, NULL, 'id_carrito'),
        IF(OLD.id_producto <=> NEW.id_producto, NULL, 'id_producto'),
        IF(OLD.cantidad_solicitada <=> NEW.cantidad_solicitada, NULL, 'cantidad_solicitada'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Item_Carrito', 'UPDATE', NEW.id_item,
                JSON_OBJECT('id_item', OLD.id_item, 'id_carrito', OLD.id_carrito, 'id_producto', OLD.id_producto, 'cantidad_solicitada', OLD.cantidad_solicitada),
                JSON_OBJECT('id_item', NEW.id_item, 'id_carrito', NEW.id_carrito, 'id_producto', NEW.id_producto, 'cantidad_solicitada', NEW.cantidad_solicitada),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_item_carrito_ad
AFTER DELETE ON Item_Carrito
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Item_Carrito', 'DELETE', OLD.id_item,
            JSON_OBJECT('id_item', OLD.id_item, 'id_carrito', OLD.id_carrito, 'id_producto', OLD.id_producto, 'cantidad_solicitada', OLD.cantidad_solicitada), NULL);
END //

-- Estado_Pedido
CREATE TRIGGER trg_bit_estado_pedido_ai
AFTER INSERT ON Estado_Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Estado_Pedido', 'INSERT', NEW.id_estado, NULL,
            JSON_OBJECT('id_estado', NEW.id_estado, 'nombre_estado', NEW.nombre_estado));
END //

CREATE TRIGGER trg_bit_estado_pedido_au
AFTER UPDATE ON Estado_Pedido
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_estado <=> NEW.id_estado, NULL, 'id_estado'),
        IF(OLD.nombre_estado <=> NEW.nombre_estado, NULL, 'nombre_estado'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Estado_Pedido', 'UPDATE', NEW.id_estado,
                JSON_OBJECT('id_estado', OLD.id_estado, 'nombre_estado', OLD.nombre_estado),
                JSON_OBJECT('id_estado', NEW.id_estado, 'nombre_estado', NEW.nombre_estado),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_estado_pedido_ad
AFTER DELETE ON Estado_Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Estado_Pedido', 'DELETE', OLD.id_estado,
            JSON_OBJECT('id_estado', OLD.id_estado, 'nombre_estado', OLD.nombre_estado), NULL);
END //

-- Pedido
CREATE TRIGGER trg_bit_pedido_ai
AFTER INSERT ON Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Pedido', 'INSERT', NEW.id_pedido, NULL,
            JSON_OBJECT('id_pedido', NEW.id_pedido, 'id_direccion', NEW.id_direccion, 'id_estado', NEW.id_estado, 'fecha_pedido', NEW.fecha_pedido));
END //

CREATE TRIGGER trg_bit_pedido_au
AFTER UPDATE ON Pedido
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_pedido <=> NEW.id_pedido, NULL, 'id_pedido'),
        IF(OLD.id_direccion <=> NEW.id_direccion, NULL, 'id_direccion'),
        IF(OLD.id_estado <=> NEW.id_estado, NULL, 'id_estado'),
        IF(OLD.fecha_pedido <=> NEW.fecha_pedido, NULL, 'fecha_pedido'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Pedido', 'UPDATE', NEW.id_pedido,
                JSON_OBJECT('id_pedido', OLD.id_pedido, 'id_direccion', OLD.id_direccion, 'id_estado', OLD.id_estado, 'fecha_pedido', OLD.fecha_pedido),
                JSON_OBJECT('id_pedido', NEW.id_pedido, 'id_direccion', NEW.id_direccion, 'id_estado', NEW.id_estado, 'fecha_pedido', NEW.fecha_pedido),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_pedido_ad
AFTER DELETE ON Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Pedido', 'DELETE', OLD.id_pedido,
            JSON_OBJECT('id_pedido', OLD.id_pedido, 'id_direccion', OLD.id_direccion, 'id_estado', OLD.id_estado, 'fecha_pedido', OLD.fecha_pedido), NULL);
END //

-- Metodo_Pago
CREATE TRIGGER trg_bit_metodo_pago_ai
AFTER INSERT ON Metodo_Pago
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Metodo_Pago', 'INSERT', NEW.id_metodo, NULL,
            JSON_OBJECT('id_metodo', NEW.id_metodo, 'tipo_pago', NEW.tipo_pago, 'pasarela', NEW.pasarela));
END //

CREATE TRIGGER trg_bit_metodo_pago_au
AFTER UPDATE ON Metodo_Pago
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_metodo <=> NEW.id_metodo, NULL, 'id_metodo'),
        IF(OLD.tipo_pago <=> NEW.tipo_pago, NULL, 'tipo_pago'),
        IF(OLD.pasarela <=> NEW.pasarela, NULL, 'pasarela'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Metodo_Pago', 'UPDATE', NEW.id_metodo,
                JSON_OBJECT('id_metodo', OLD.id_metodo, 'tipo_pago', OLD.tipo_pago, 'pasarela', OLD.pasarela),
                JSON_OBJECT('id_metodo', NEW.id_metodo, 'tipo_pago', NEW.tipo_pago, 'pasarela', NEW.pasarela),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_metodo_pago_ad
AFTER DELETE ON Metodo_Pago
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Metodo_Pago', 'DELETE', OLD.id_metodo,
            JSON_OBJECT('id_metodo', OLD.id_metodo, 'tipo_pago', OLD.tipo_pago, 'pasarela', OLD.pasarela), NULL);
END //

-- Detalle_Pedido
CREATE TRIGGER trg_bit_detalle_pedido_ai
AFTER INSERT ON Detalle_Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Detalle_Pedido', 'INSERT', NEW.id_detalle, NULL,
            JSON_OBJECT('id_detalle', NEW.id_detalle, 'id_pedido', NEW.id_pedido, 'id_producto', NEW.id_producto, 'cantidad', NEW.cantidad, 'precio_unitario_cop', NEW.precio_unitario_cop));
END //

CREATE TRIGGER trg_bit_detalle_pedido_au
AFTER UPDATE ON Detalle_Pedido
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_detalle <=> NEW.id_detalle, NULL, 'id_detalle'),
        IF(OLD.id_pedido <=> NEW.id_pedido, NULL, 'id_pedido'),
        IF(OLD.id_producto <=> NEW.id_producto, NULL, 'id_producto'),
        IF(OLD.cantidad <=> NEW.cantidad, NULL, 'cantidad'),
        IF(OLD.precio_unitario_cop <=> NEW.precio_unitario_cop, NULL, 'precio_unitario_cop'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Detalle_Pedido', 'UPDATE', NEW.id_detalle,
                JSON_OBJECT('id_detalle', OLD.id_detalle, 'id_pedido', OLD.id_pedido, 'id_producto', OLD.id_producto, 'cantidad', OLD.cantidad, 'precio_unitario_cop', OLD.precio_unitario_cop),
                JSON_OBJECT('id_detalle', NEW.id_detalle, 'id_pedido', NEW.id_pedido, 'id_producto', NEW.id_producto, 'cantidad', NEW.cantidad, 'precio_unitario_cop', NEW.precio_unitario_cop),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_detalle_pedido_ad
AFTER DELETE ON Detalle_Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Detalle_Pedido', 'DELETE', OLD.id_detalle,
            JSON_OBJECT('id_detalle', OLD.id_detalle, 'id_pedido', OLD.id_pedido, 'id_producto', OLD.id_producto, 'cantidad', OLD.cantidad, 'precio_unitario_cop', OLD.precio_unitario_cop), NULL);
END //

-- Transaccion_Pago
CREATE TRIGGER trg_bit_transaccion_pago_ai
AFTER INSERT ON Transaccion_Pago
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Transaccion_Pago', 'INSERT', NEW.id_transaccion, NULL,
            JSON_OBJECT('id_transaccion', NEW.id_transaccion, 'id_pedido', NEW.id_pedido, 'id_metodo', NEW.id_metodo, 'fecha_pago', NEW.fecha_pago, 'estado_transaccion', NEW.estado_transaccion, 'valor_pagado', NEW.valor_pagado));
END //

CREATE TRIGGER trg_bit_transaccion_pago_au
AFTER UPDATE ON Transaccion_Pago
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_transaccion <=> NEW.id_transaccion, NULL, 'id_transaccion'),
        IF(OLD.id_pedido <=> NEW.id_pedido, NULL, 'id_pedido'),
        IF(OLD.id_metodo <=> NEW.id_metodo, NULL, 'id_metodo'),
        IF(OLD.fecha_pago <=> NEW.fecha_pago, NULL, 'fecha_pago'),
        IF(OLD.estado_transaccion <=> NEW.estado_transaccion, NULL, 'estado_transaccion'),
        IF(OLD.valor_pagado <=> NEW.valor_pagado, NULL, 'valor_pagado'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Transaccion_Pago', 'UPDATE', NEW.id_transaccion,
                JSON_OBJECT('id_transaccion', OLD.id_transaccion, 'id_pedido', OLD.id_pedido, 'id_metodo', OLD.id_metodo, 'fecha_pago', OLD.fecha_pago, 'estado_transaccion', OLD.estado_transaccion, 'valor_pagado', OLD.valor_pagado),
                JSON_OBJECT('id_transaccion', NEW.id_transaccion, 'id_pedido', NEW.id_pedido, 'id_metodo', NEW.id_metodo, 'fecha_pago', NEW.fecha_pago, 'estado_transaccion', NEW.estado_transaccion, 'valor_pagado', NEW.valor_pagado),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_transaccion_pago_ad
AFTER DELETE ON Transaccion_Pago
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Transaccion_Pago', 'DELETE', OLD.id_transaccion,
            JSON_OBJECT('id_transaccion', OLD.id_transaccion, 'id_pedido', OLD.id_pedido, 'id_metodo', OLD.id_metodo, 'fecha_pago', OLD.fecha_pago, 'estado_transaccion', OLD.estado_transaccion, 'valor_pagado', OLD.valor_pagado), NULL);
END //

-- Resena_Producto
CREATE TRIGGER trg_bit_resena_producto_ai
AFTER INSERT ON Resena_Producto
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Resena_Producto', 'INSERT', NEW.id_resena, NULL,
            JSON_OBJECT('id_resena', NEW.id_resena, 'id_producto', NEW.id_producto, 'id_cliente', NEW.id_cliente, 'calificacion_estrellas', NEW.calificacion_estrellas, 'comentarios', NEW.comentarios, 'fecha_resena', NEW.fecha_resena));
END //

CREATE TRIGGER trg_bit_resena_producto_au
AFTER UPDATE ON Resena_Producto
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_resena <=> NEW.id_resena, NULL, 'id_resena'),
        IF(OLD.id_producto <=> NEW.id_producto, NULL, 'id_producto'),
        IF(OLD.id_cliente <=> NEW.id_cliente, NULL, 'id_cliente'),
        IF(OLD.calificacion_estrellas <=> NEW.calificacion_estrellas, NULL, 'calificacion_estrellas'),
        IF(OLD.comentarios <=> NEW.comentarios, NULL, 'comentarios'),
        IF(OLD.fecha_resena <=> NEW.fecha_resena, NULL, 'fecha_resena'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Resena_Producto', 'UPDATE', NEW.id_resena,
                JSON_OBJECT('id_resena', OLD.id_resena, 'id_producto', OLD.id_producto, 'id_cliente', OLD.id_cliente, 'calificacion_estrellas', OLD.calificacion_estrellas, 'comentarios', OLD.comentarios, 'fecha_resena', OLD.fecha_resena),
                JSON_OBJECT('id_resena', NEW.id_resena, 'id_producto', NEW.id_producto, 'id_cliente', NEW.id_cliente, 'calificacion_estrellas', NEW.calificacion_estrellas, 'comentarios', NEW.comentarios, 'fecha_resena', NEW.fecha_resena),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_resena_producto_ad
AFTER DELETE ON Resena_Producto
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Resena_Producto', 'DELETE', OLD.id_resena,
            JSON_OBJECT('id_resena', OLD.id_resena, 'id_producto', OLD.id_producto, 'id_cliente', OLD.id_cliente, 'calificacion_estrellas', OLD.calificacion_estrellas, 'comentarios', OLD.comentarios, 'fecha_resena', OLD.fecha_resena), NULL);
END //

-- Busqueda_Semantica
CREATE TRIGGER trg_bit_busqueda_semantica_ai
AFTER INSERT ON Busqueda_Semantica
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Busqueda_Semantica', 'INSERT', NEW.id_busqueda, NULL,
            JSON_OBJECT('id_busqueda', NEW.id_busqueda, 'id_cliente', NEW.id_cliente, 'texto_consulta', NEW.texto_consulta, 'embedding', NEW.embedding, 'fecha_busqueda', NEW.fecha_busqueda));
END //

CREATE TRIGGER trg_bit_busqueda_semantica_au
AFTER UPDATE ON Busqueda_Semantica
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_busqueda <=> NEW.id_busqueda, NULL, 'id_busqueda'),
        IF(OLD.id_cliente <=> NEW.id_cliente, NULL, 'id_cliente'),
        IF(OLD.texto_consulta <=> NEW.texto_consulta, NULL, 'texto_consulta'),
        IF(OLD.embedding <=> NEW.embedding, NULL, 'embedding'),
        IF(OLD.fecha_busqueda <=> NEW.fecha_busqueda, NULL, 'fecha_busqueda'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Busqueda_Semantica', 'UPDATE', NEW.id_busqueda,
                JSON_OBJECT('id_busqueda', OLD.id_busqueda, 'id_cliente', OLD.id_cliente, 'texto_consulta', OLD.texto_consulta, 'embedding', OLD.embedding, 'fecha_busqueda', OLD.fecha_busqueda),
                JSON_OBJECT('id_busqueda', NEW.id_busqueda, 'id_cliente', NEW.id_cliente, 'texto_consulta', NEW.texto_consulta, 'embedding', NEW.embedding, 'fecha_busqueda', NEW.fecha_busqueda),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_busqueda_semantica_ad
AFTER DELETE ON Busqueda_Semantica
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Busqueda_Semantica', 'DELETE', OLD.id_busqueda,
            JSON_OBJECT('id_busqueda', OLD.id_busqueda, 'id_cliente', OLD.id_cliente, 'texto_consulta', OLD.texto_consulta, 'embedding', OLD.embedding, 'fecha_busqueda', OLD.fecha_busqueda), NULL);
END //

-- Alerta_Stock
CREATE TRIGGER trg_bit_alerta_stock_ai
AFTER INSERT ON Alerta_Stock
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Alerta_Stock', 'INSERT', NEW.id_alerta, NULL,
            JSON_OBJECT('id_alerta', NEW.id_alerta, 'id_producto', NEW.id_producto, 'stock_actual', NEW.stock_actual, 'stock_minimo', NEW.stock_minimo, 'tipo_alerta', NEW.tipo_alerta, 'fecha_alerta', NEW.fecha_alerta, 'atendida', NEW.atendida));
END //

CREATE TRIGGER trg_bit_alerta_stock_au
AFTER UPDATE ON Alerta_Stock
FOR EACH ROW
BEGIN
    DECLARE v_cambios VARCHAR(1000);
    SET v_cambios = CONCAT_WS(',',
        IF(OLD.id_alerta <=> NEW.id_alerta, NULL, 'id_alerta'),
        IF(OLD.id_producto <=> NEW.id_producto, NULL, 'id_producto'),
        IF(OLD.stock_actual <=> NEW.stock_actual, NULL, 'stock_actual'),
        IF(OLD.stock_minimo <=> NEW.stock_minimo, NULL, 'stock_minimo'),
        IF(OLD.tipo_alerta <=> NEW.tipo_alerta, NULL, 'tipo_alerta'),
        IF(OLD.fecha_alerta <=> NEW.fecha_alerta, NULL, 'fecha_alerta'),
        IF(OLD.atendida <=> NEW.atendida, NULL, 'atendida'));
    IF v_cambios <> '' THEN
        INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos, columnas_modificadas)
        VALUES ('Alerta_Stock', 'UPDATE', NEW.id_alerta,
                JSON_OBJECT('id_alerta', OLD.id_alerta, 'id_producto', OLD.id_producto, 'stock_actual', OLD.stock_actual, 'stock_minimo', OLD.stock_minimo, 'tipo_alerta', OLD.tipo_alerta, 'fecha_alerta', OLD.fecha_alerta, 'atendida', OLD.atendida),
                JSON_OBJECT('id_alerta', NEW.id_alerta, 'id_producto', NEW.id_producto, 'stock_actual', NEW.stock_actual, 'stock_minimo', NEW.stock_minimo, 'tipo_alerta', NEW.tipo_alerta, 'fecha_alerta', NEW.fecha_alerta, 'atendida', NEW.atendida),
                v_cambios);
    END IF;
END //

CREATE TRIGGER trg_bit_alerta_stock_ad
AFTER DELETE ON Alerta_Stock
FOR EACH ROW
BEGIN
    INSERT INTO Bitacora_BD (tabla_afectada, operacion, id_registro, datos_anteriores, datos_nuevos)
    VALUES ('Alerta_Stock', 'DELETE', OLD.id_alerta,
            JSON_OBJECT('id_alerta', OLD.id_alerta, 'id_producto', OLD.id_producto, 'stock_actual', OLD.stock_actual, 'stock_minimo', OLD.stock_minimo, 'tipo_alerta', OLD.tipo_alerta, 'fecha_alerta', OLD.fecha_alerta, 'atendida', OLD.atendida), NULL);
END //


CREATE PROCEDURE sp_consultar_bitacora(
    IN p_tabla VARCHAR(64),
    IN p_operacion VARCHAR(10),
    IN p_desde DATETIME,
    IN p_hasta DATETIME
)
BEGIN
    SELECT id_bitacora, fecha_operacion, tabla_afectada, operacion, id_registro,
           columnas_modificadas, datos_anteriores, datos_nuevos,
           usuario_conexion, usuario_efectivo, id_conexion
    FROM Bitacora_BD
    WHERE (p_tabla IS NULL OR tabla_afectada = p_tabla)
      AND (p_operacion IS NULL OR operacion = p_operacion)
      AND (p_desde IS NULL OR fecha_operacion >= p_desde)
      AND (p_hasta IS NULL OR fecha_operacion <= p_hasta)
    ORDER BY id_bitacora DESC;
END //

CREATE PROCEDURE sp_historial_registro_bitacora(
    IN p_tabla VARCHAR(64),
    IN p_id_registro VARCHAR(100)
)
BEGIN
    IF IFNULL(TRIM(p_tabla), '') = '' OR IFNULL(TRIM(p_id_registro), '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Debe indicar la tabla y el identificador del registro';
    END IF;
    SELECT id_bitacora, fecha_operacion, operacion, columnas_modificadas,
           datos_anteriores, datos_nuevos, usuario_conexion
    FROM Bitacora_BD
    WHERE tabla_afectada = p_tabla AND id_registro = p_id_registro
    ORDER BY id_bitacora;
END //

DELIMITER ;

CREATE VIEW vw_resumen_bitacora AS
SELECT tabla_afectada,
       SUM(operacion = 'INSERT') AS total_insert,
       SUM(operacion = 'UPDATE') AS total_update,
       SUM(operacion = 'DELETE') AS total_delete,
       COUNT(*) AS total_operaciones,
       MAX(fecha_operacion) AS ultima_operacion
FROM Bitacora_BD
GROUP BY tabla_afectada;

-- =====================================================================
-- ORIGEN ARTESANAL DEL PRODUCTO
-- Asigna a cada producto el artesano que lo elabora y la técnica usada
-- (reglas de negocio 1 y 4). El artesano debe dominar la técnica.
-- =====================================================================

DELIMITER //

CREATE PROCEDURE sp_asignar_origen_producto(
    IN p_id_producto INT,
    IN p_id_artesano INT,
    IN p_id_tecnica INT
)
SQL SECURITY DEFINER
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Producto WHERE id_producto = p_id_producto) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no existe';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Artesano WHERE id_artesano = p_id_artesano) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El artesano no existe';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Tecnica WHERE id_tecnica = p_id_tecnica) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La técnica no existe';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Artesano_Tecnica
                   WHERE id_artesano = p_id_artesano AND id_tecnica = p_id_tecnica) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El artesano no domina la técnica indicada';
    END IF;

    UPDATE Producto
    SET id_artesano = p_id_artesano,
        id_tecnica  = p_id_tecnica
    WHERE id_producto = p_id_producto;
END //

DELIMITER ;

-- =====================================================================
-- VISTAS QUE PIDE EL CASO
-- =====================================================================

-- Catálogo público: productos activos con stock, con su artesano, taller,
-- origen, técnica, materias primas, atributos y calificación promedio.
CREATE VIEW v_catalogo_artesanal_disponible AS
SELECT p.id_producto,
       p.nombre_producto,
       cp.nombre_categoria,
       p.precio_cop,
       p.stock_actual,
       CONCAT(a.nombre_artesano, ' ', a.apellido_artesano) AS artesano,
       t.nombre_tecnica AS tecnica,
       ta.ubicacion AS taller,
       mo.nombre_municipio AS municipio_origen,
       dpo.nombre_departamento AS departamento_origen,
       (SELECT GROUP_CONCAT(CONCAT(mp.nombre_material,
                                   IFNULL(CONCAT(' (', pmp.proporcion_uso, ')'), ''))
                            ORDER BY mp.nombre_material SEPARATOR ', ')
        FROM Producto_Materia_Prima pmp
        JOIN Materia_Prima mp ON mp.id_materia = pmp.id_materia
        WHERE pmp.id_producto = p.id_producto) AS materias_primas,
       (SELECT GROUP_CONCAT(CONCAT(ad.nombre_atributo, ': ', ad.valor_atributo)
                            ORDER BY ad.nombre_atributo SEPARATOR ' | ')
        FROM Atributo_Dinamico ad
        WHERE ad.id_producto = p.id_producto) AS atributos,
       (SELECT ROUND(AVG(r.calificacion_estrellas), 1)
        FROM Resena_Producto r
        WHERE r.id_producto = p.id_producto) AS calificacion_promedio,
       (SELECT COUNT(*)
        FROM Resena_Producto r
        WHERE r.id_producto = p.id_producto) AS total_resenas
FROM Producto p
LEFT JOIN Categoria_Producto cp ON cp.id_categoria = p.id_categoria
LEFT JOIN Artesano a            ON a.id_artesano = p.id_artesano
LEFT JOIN Tecnica t             ON t.id_tecnica = p.id_tecnica
LEFT JOIN Taller_Artesanal ta   ON ta.id_taller = a.id_taller
LEFT JOIN Municipio mo          ON mo.id_municipio = a.id_municipio_origen
LEFT JOIN Departamento dpo      ON dpo.id_departamento = mo.id_departamento
WHERE p.estado_producto = 'Activo'
  AND p.stock_actual > 0;

-- Ventas por artesano (sin pedidos cancelados). Incluye artesanos sin
-- ventas, con valores en 0.
CREATE VIEW v_resumen_ventas_artesanos AS
SELECT a.id_artesano,
       CONCAT(a.nombre_artesano, ' ', a.apellido_artesano) AS artesano,
       mo.nombre_municipio AS municipio_origen,
       ta.ubicacion AS taller,
       (SELECT COUNT(*) FROM Producto pr WHERE pr.id_artesano = a.id_artesano) AS productos_catalogo,
       COUNT(DISTINCT v.id_pedido) AS pedidos,
       COALESCE(SUM(v.cantidad), 0) AS unidades_vendidas,
       COALESCE(SUM(v.cantidad * v.precio_unitario_cop), 0) AS total_ventas_cop,
       COALESCE(ROUND(SUM(v.cantidad * v.precio_unitario_cop) / NULLIF(COUNT(DISTINCT v.id_pedido), 0), 2), 0)
           AS ticket_promedio_cop,
       MAX(v.fecha_pedido) AS ultima_venta
FROM Artesano a
LEFT JOIN Municipio mo        ON mo.id_municipio = a.id_municipio_origen
LEFT JOIN Taller_Artesanal ta ON ta.id_taller = a.id_taller
LEFT JOIN (
    SELECT pr.id_artesano, dp.id_pedido, dp.cantidad, dp.precio_unitario_cop, pe.fecha_pedido
    FROM Detalle_Pedido dp
    JOIN Producto pr      ON pr.id_producto = dp.id_producto
    JOIN Pedido pe        ON pe.id_pedido = dp.id_pedido
    JOIN Estado_Pedido ep ON ep.id_estado = pe.id_estado
    WHERE ep.nombre_estado <> 'Cancelado'
) v ON v.id_artesano = a.id_artesano
GROUP BY a.id_artesano, a.nombre_artesano, a.apellido_artesano, mo.nombre_municipio, ta.ubicacion;

-- KPI de rotación de inventario por producto.
--   entradas_taller     = unidades recibidas del taller (Entrada sin devoluciones)
--   unidades_vendidas   = unidades en pedidos no cancelados
--   tasa_venta_pct      = unidades_vendidas / entradas_taller * 100
--   indice_rotacion     = unidades_vendidas / inventario promedio,
--                         con inventario promedio = (entradas_taller + stock_actual) / 2
--   dias_cobertura      = días que dura el stock actual al ritmo de venta
--                         observado desde el primer movimiento del producto
CREATE VIEW v_kpi_rotacion_inventario AS
SELECT k.id_producto,
       k.nombre_producto,
       k.nombre_categoria,
       k.stock_actual,
       k.stock_minimo,
       k.entradas_taller,
       k.unidades_vendidas,
       ROUND(k.unidades_vendidas * 100 / NULLIF(k.entradas_taller, 0), 2) AS tasa_venta_pct,
       ROUND(k.unidades_vendidas / NULLIF((k.entradas_taller + k.stock_actual) / 2, 0), 2) AS indice_rotacion,
       CASE WHEN k.unidades_vendidas = 0 THEN NULL
            ELSE ROUND(k.stock_actual / (k.unidades_vendidas / k.dias_activo), 1)
       END AS dias_cobertura,
       k.valor_inventario_cop,
       CASE
           WHEN k.unidades_vendidas = 0 THEN 'Sin ventas'
           WHEN k.unidades_vendidas / NULLIF((k.entradas_taller + k.stock_actual) / 2, 0) >= 1   THEN 'Alta'
           WHEN k.unidades_vendidas / NULLIF((k.entradas_taller + k.stock_actual) / 2, 0) >= 0.3 THEN 'Media'
           ELSE 'Baja'
       END AS clasificacion_rotacion
FROM (
    SELECT p.id_producto,
           p.nombre_producto,
           cp.nombre_categoria,
           p.stock_actual,
           p.stock_minimo,
           p.precio_cop * p.stock_actual AS valor_inventario_cop,
           COALESCE((SELECT SUM(mi.cantidad)
                     FROM Movimiento_Inventario mi
                     WHERE mi.id_producto = p.id_producto
                       AND mi.tipo_movimiento = 'Entrada'
                       AND IFNULL(mi.observacion, '') NOT LIKE 'Devolución%'), 0) AS entradas_taller,
           COALESCE((SELECT SUM(dp.cantidad)
                     FROM Detalle_Pedido dp
                     JOIN Pedido pe        ON pe.id_pedido = dp.id_pedido
                     JOIN Estado_Pedido ep ON ep.id_estado = pe.id_estado
                     WHERE dp.id_producto = p.id_producto
                       AND ep.nombre_estado <> 'Cancelado'), 0) AS unidades_vendidas,
           GREATEST(DATEDIFF(NOW(), (SELECT MIN(mi.fecha_movimiento)
                                     FROM Movimiento_Inventario mi
                                     WHERE mi.id_producto = p.id_producto)), 1) AS dias_activo
    FROM Producto p
    LEFT JOIN Categoria_Producto cp ON cp.id_categoria = p.id_categoria
) k;

-- =====================================================================
-- VISTAS DE APOYO: VENTAS, CLIENTES, PAGOS, INVENTARIO, ARTESANOS
-- (requieren MySQL 8 por el uso de funciones de ventana)
-- =====================================================================

-- ---------------------------------------------------------------------
-- VENTAS
-- ---------------------------------------------------------------------

-- Línea a línea de cada pedido con cliente, destino, producto, artesano
-- y técnica. Es la base de las demás vistas de ventas.
CREATE VIEW v_detalle_pedidos AS
SELECT pe.id_pedido,
       pe.fecha_pedido,
       ep.nombre_estado AS estado_pedido,
       c.id_cliente,
       c.nombre_cliente,
       de.direccion_exacta,
       m.nombre_municipio AS municipio_destino,
       d.nombre_departamento AS departamento_destino,
       dp.id_detalle,
       pr.id_producto,
       pr.nombre_producto,
       pr.id_categoria,
       cp.nombre_categoria,
       pr.id_artesano,
       CONCAT(a.nombre_artesano, ' ', a.apellido_artesano) AS artesano,
       pr.id_tecnica,
       t.nombre_tecnica AS tecnica,
       dp.cantidad,
       dp.precio_unitario_cop,
       dp.cantidad * dp.precio_unitario_cop AS subtotal_cop
FROM Detalle_Pedido dp
JOIN Pedido pe                  ON pe.id_pedido = dp.id_pedido
JOIN Estado_Pedido ep           ON ep.id_estado = pe.id_estado
JOIN Direccion_Envio de         ON de.id_direccion = pe.id_direccion
JOIN Cliente c                  ON c.id_cliente = de.id_cliente
JOIN Municipio m                ON m.id_municipio = de.id_municipio
JOIN Departamento d             ON d.id_departamento = m.id_departamento
JOIN Producto pr                ON pr.id_producto = dp.id_producto
LEFT JOIN Categoria_Producto cp ON cp.id_categoria = pr.id_categoria
LEFT JOIN Artesano a            ON a.id_artesano = pr.id_artesano
LEFT JOIN Tecnica t             ON t.id_tecnica = pr.id_tecnica;

-- Ventas por mes (sin pedidos cancelados).
CREATE VIEW v_ventas_mensuales AS
SELECT DATE_FORMAT(fecha_pedido, '%Y-%m') AS periodo,
       COUNT(DISTINCT id_pedido) AS pedidos,
       COUNT(DISTINCT id_cliente) AS clientes,
       SUM(cantidad) AS unidades_vendidas,
       SUM(subtotal_cop) AS total_ventas_cop,
       ROUND(SUM(subtotal_cop) / COUNT(DISTINCT id_pedido), 2) AS ticket_promedio_cop
FROM v_detalle_pedidos
WHERE estado_pedido <> 'Cancelado'
GROUP BY DATE_FORMAT(fecha_pedido, '%Y-%m');

-- Ventas por categoría con su participación en el total.
CREATE VIEW v_ventas_por_categoria AS
SELECT cp.id_categoria,
       cp.nombre_categoria,
       (SELECT COUNT(*) FROM Producto pr WHERE pr.id_categoria = cp.id_categoria) AS productos,
       COUNT(DISTINCT v.id_pedido) AS pedidos,
       COALESCE(SUM(v.cantidad), 0) AS unidades_vendidas,
       COALESCE(SUM(v.subtotal_cop), 0) AS total_ventas_cop,
       ROUND(100 * COALESCE(SUM(v.subtotal_cop), 0)
             / NULLIF(SUM(SUM(v.subtotal_cop)) OVER (), 0), 2) AS participacion_pct
FROM Categoria_Producto cp
LEFT JOIN v_detalle_pedidos v
       ON v.id_categoria = cp.id_categoria AND v.estado_pedido <> 'Cancelado'
GROUP BY cp.id_categoria, cp.nombre_categoria;

-- Ventas por departamento y municipio de destino.
CREATE VIEW v_ventas_por_destino AS
SELECT departamento_destino,
       municipio_destino,
       COUNT(DISTINCT id_pedido) AS pedidos,
       COUNT(DISTINCT id_cliente) AS clientes,
       SUM(cantidad) AS unidades_vendidas,
       SUM(subtotal_cop) AS total_ventas_cop
FROM v_detalle_pedidos
WHERE estado_pedido <> 'Cancelado'
GROUP BY departamento_destino, municipio_destino;

-- Ranking de productos más vendidos por valor.
CREATE VIEW v_top_productos_vendidos AS
SELECT RANK() OVER (ORDER BY SUM(subtotal_cop) DESC) AS puesto,
       id_producto,
       nombre_producto,
       nombre_categoria,
       artesano,
       COUNT(DISTINCT id_pedido) AS pedidos,
       SUM(cantidad) AS unidades_vendidas,
       SUM(subtotal_cop) AS total_ventas_cop
FROM v_detalle_pedidos
WHERE estado_pedido <> 'Cancelado'
GROUP BY id_producto, nombre_producto, nombre_categoria, artesano;

-- Productos que nunca se han vendido (o solo en pedidos cancelados).
CREATE VIEW v_productos_sin_ventas AS
SELECT p.id_producto,
       p.nombre_producto,
       cp.nombre_categoria,
       CONCAT(a.nombre_artesano, ' ', a.apellido_artesano) AS artesano,
       p.estado_producto,
       p.stock_actual,
       p.precio_cop,
       p.precio_cop * p.stock_actual AS valor_inmovilizado_cop,
       (SELECT MIN(mi.fecha_movimiento) FROM Movimiento_Inventario mi
        WHERE mi.id_producto = p.id_producto) AS en_inventario_desde
FROM Producto p
LEFT JOIN Categoria_Producto cp ON cp.id_categoria = p.id_categoria
LEFT JOIN Artesano a            ON a.id_artesano = p.id_artesano
WHERE NOT EXISTS (
    SELECT 1
    FROM Detalle_Pedido dp
    JOIN Pedido pe        ON pe.id_pedido = dp.id_pedido
    JOIN Estado_Pedido ep ON ep.id_estado = pe.id_estado
    WHERE dp.id_producto = p.id_producto
      AND ep.nombre_estado <> 'Cancelado'
);

-- Ventas por técnica artesanal.
CREATE VIEW v_ventas_por_tecnica AS
SELECT t.id_tecnica,
       t.nombre_tecnica,
       (SELECT COUNT(*) FROM Artesano_Tecnica atc WHERE atc.id_tecnica = t.id_tecnica) AS artesanos_que_la_dominan,
       (SELECT COUNT(*) FROM Producto p WHERE p.id_tecnica = t.id_tecnica) AS productos,
       COUNT(DISTINCT v.id_pedido) AS pedidos,
       COALESCE(SUM(v.cantidad), 0) AS unidades_vendidas,
       COALESCE(SUM(v.subtotal_cop), 0) AS total_ventas_cop
FROM Tecnica t
LEFT JOIN v_detalle_pedidos v
       ON v.id_tecnica = t.id_tecnica AND v.estado_pedido <> 'Cancelado'
GROUP BY t.id_tecnica, t.nombre_tecnica;

-- ---------------------------------------------------------------------
-- PAGOS Y CLIENTES
-- ---------------------------------------------------------------------

-- Estado de pago de cada pedido: total, pagado (aprobado) y saldo.
CREATE VIEW v_estado_pagos_pedido AS
SELECT pe.id_pedido,
       pe.fecha_pedido,
       c.nombre_cliente,
       ep.nombre_estado AS estado_pedido,
       COALESCE(tot.total_pedido, 0) AS total_pedido_cop,
       COALESCE(pag.total_aprobado, 0) AS total_pagado_cop,
       COALESCE(tot.total_pedido, 0) - COALESCE(pag.total_aprobado, 0) AS saldo_pendiente_cop,
       pag.metodos_pago,
       pag.ultimo_pago,
       CASE
           WHEN COALESCE(pag.reembolsos_pendientes, 0) > 0 THEN 'Reembolso pendiente'
           WHEN ep.nombre_estado = 'Cancelado' THEN 'Cancelado sin pago'
           WHEN COALESCE(tot.total_pedido, 0) > 0
                AND COALESCE(pag.total_aprobado, 0) >= tot.total_pedido THEN 'Pagado'
           WHEN COALESCE(pag.total_aprobado, 0) > 0 THEN 'Pago parcial'
           ELSE 'Sin pago'
       END AS estado_pago
FROM Pedido pe
JOIN Estado_Pedido ep   ON ep.id_estado = pe.id_estado
JOIN Direccion_Envio de ON de.id_direccion = pe.id_direccion
JOIN Cliente c          ON c.id_cliente = de.id_cliente
LEFT JOIN (
    SELECT id_pedido, SUM(cantidad * precio_unitario_cop) AS total_pedido
    FROM Detalle_Pedido
    GROUP BY id_pedido
) tot ON tot.id_pedido = pe.id_pedido
LEFT JOIN (
    SELECT tp.id_pedido,
           SUM(CASE WHEN tp.estado_transaccion = 'Aprobado' THEN tp.valor_pagado ELSE 0 END) AS total_aprobado,
           SUM(tp.estado_transaccion = 'Reembolso pendiente') AS reembolsos_pendientes,
           GROUP_CONCAT(DISTINCT CONCAT(mp.tipo_pago, ' - ', mp.pasarela) SEPARATOR ', ') AS metodos_pago,
           MAX(tp.fecha_pago) AS ultimo_pago
    FROM Transaccion_Pago tp
    JOIN Metodo_Pago mp ON mp.id_metodo = tp.id_metodo
    GROUP BY tp.id_pedido
) pag ON pag.id_pedido = pe.id_pedido;

-- Recaudo por método de pago.
CREATE VIEW v_recaudo_por_metodo_pago AS
SELECT mp.id_metodo,
       mp.tipo_pago,
       mp.pasarela,
       COUNT(tp.id_transaccion) AS transacciones,
       SUM(tp.estado_transaccion = 'Aprobado') AS aprobadas,
       SUM(tp.estado_transaccion = 'Rechazado') AS rechazadas,
       SUM(tp.estado_transaccion = 'Reembolso pendiente') AS reembolsos_pendientes,
       COALESCE(SUM(CASE WHEN tp.estado_transaccion = 'Aprobado' THEN tp.valor_pagado END), 0) AS total_recaudado_cop
FROM Metodo_Pago mp
LEFT JOIN Transaccion_Pago tp ON tp.id_metodo = mp.id_metodo
GROUP BY mp.id_metodo, mp.tipo_pago, mp.pasarela;

-- Resumen de cada cliente: compras, gasto, recencia y segmento.
CREATE VIEW v_resumen_clientes AS
SELECT c.id_cliente,
       c.nombre_cliente,
       c.correo,
       c.telefono,
       (SELECT COUNT(*) FROM Direccion_Envio de WHERE de.id_cliente = c.id_cliente) AS direcciones,
       COALESCE(v.pedidos, 0) AS pedidos,
       COALESCE(v.unidades, 0) AS unidades_compradas,
       COALESCE(v.total, 0) AS total_comprado_cop,
       v.ticket_promedio AS ticket_promedio_cop,
       v.primera_compra,
       v.ultima_compra,
       DATEDIFF(NOW(), v.ultima_compra) AS dias_desde_ultima_compra,
       (SELECT COUNT(*) FROM Resena_Producto r WHERE r.id_cliente = c.id_cliente) AS resenas_escritas,
       CASE
           WHEN v.pedidos IS NULL THEN 'Sin compras'
           WHEN v.total >= 500000 THEN 'Premium'
           WHEN v.pedidos >= 2    THEN 'Recurrente'
           ELSE 'Ocasional'
       END AS segmento
FROM Cliente c
LEFT JOIN (
    SELECT id_cliente,
           COUNT(DISTINCT id_pedido) AS pedidos,
           SUM(cantidad) AS unidades,
           SUM(subtotal_cop) AS total,
           ROUND(SUM(subtotal_cop) / COUNT(DISTINCT id_pedido), 2) AS ticket_promedio,
           MIN(fecha_pedido) AS primera_compra,
           MAX(fecha_pedido) AS ultima_compra
    FROM v_detalle_pedidos
    WHERE estado_pedido <> 'Cancelado'
    GROUP BY id_cliente
) v ON v.id_cliente = c.id_cliente;

-- Carritos con productos: valor estimado y artículos que no se pueden
-- comprar (producto inactivo o sin stock suficiente).
CREATE VIEW v_carritos_activos AS
SELECT cc.id_carrito,
       c.id_cliente,
       c.nombre_cliente,
       cc.fecha_creacion,
       DATEDIFF(NOW(), cc.fecha_creacion) AS dias_abierto,
       COUNT(ic.id_item) AS items,
       SUM(ic.cantidad_solicitada) AS unidades,
       SUM(ic.cantidad_solicitada * p.precio_cop) AS valor_estimado_cop,
       SUM(p.estado_producto <> 'Activo' OR ic.cantidad_solicitada > p.stock_actual) AS items_no_disponibles
FROM Carrito_Compras cc
JOIN Cliente c       ON c.id_cliente = cc.id_cliente
JOIN Item_Carrito ic ON ic.id_carrito = cc.id_carrito
JOIN Producto p      ON p.id_producto = ic.id_producto
GROUP BY cc.id_carrito, c.id_cliente, c.nombre_cliente, cc.fecha_creacion;

-- ---------------------------------------------------------------------
-- RESEÑAS Y BÚSQUEDAS
-- ---------------------------------------------------------------------

-- Calificaciones por producto con la distribución de estrellas.
CREATE VIEW v_calificacion_productos AS
SELECT p.id_producto,
       p.nombre_producto,
       CONCAT(a.nombre_artesano, ' ', a.apellido_artesano) AS artesano,
       COUNT(r.id_resena) AS total_resenas,
       ROUND(AVG(r.calificacion_estrellas), 2) AS calificacion_promedio,
       SUM(r.calificacion_estrellas = 5) AS cinco_estrellas,
       SUM(r.calificacion_estrellas = 4) AS cuatro_estrellas,
       SUM(r.calificacion_estrellas = 3) AS tres_estrellas,
       SUM(r.calificacion_estrellas = 2) AS dos_estrellas,
       SUM(r.calificacion_estrellas = 1) AS una_estrella,
       MAX(r.fecha_resena) AS ultima_resena
FROM Producto p
LEFT JOIN Artesano a         ON a.id_artesano = p.id_artesano
LEFT JOIN Resena_Producto r  ON r.id_producto = p.id_producto
GROUP BY p.id_producto, p.nombre_producto, a.nombre_artesano, a.apellido_artesano;

-- Cada reseña con su cliente y producto.
CREATE VIEW v_resenas_detalle AS
SELECT r.id_resena,
       r.fecha_resena,
       p.id_producto,
       p.nombre_producto,
       c.nombre_cliente,
       r.calificacion_estrellas,
       r.comentarios
FROM Resena_Producto r
JOIN Producto p ON p.id_producto = r.id_producto
JOIN Cliente c  ON c.id_cliente = r.id_cliente;

-- Búsquedas semánticas registradas.
CREATE VIEW v_busquedas_clientes AS
SELECT bs.id_busqueda,
       bs.fecha_busqueda,
       IFNULL(c.nombre_cliente, 'Anónimo') AS cliente,
       bs.texto_consulta,
       bs.embedding IS NOT NULL AS tiene_embedding,
       JSON_LENGTH(bs.embedding) AS dimensiones_embedding
FROM Busqueda_Semantica bs
LEFT JOIN Cliente c ON c.id_cliente = bs.id_cliente;

-- ---------------------------------------------------------------------
-- INVENTARIO
-- ---------------------------------------------------------------------

-- Kardex de todos los productos con saldo acumulado.
CREATE VIEW v_kardex_inventario AS
SELECT mi.id_movimiento,
       mi.id_producto,
       p.nombre_producto,
       mi.fecha_movimiento,
       mi.tipo_movimiento,
       mi.cantidad,
       CASE WHEN mi.tipo_movimiento = 'Salida' THEN -mi.cantidad ELSE mi.cantidad END AS efecto_stock,
       SUM(CASE WHEN mi.tipo_movimiento = 'Salida' THEN -mi.cantidad ELSE mi.cantidad END)
           OVER (PARTITION BY mi.id_producto ORDER BY mi.fecha_movimiento, mi.id_movimiento) AS saldo_acumulado,
       mi.observacion
FROM Movimiento_Inventario mi
JOIN Producto p ON p.id_producto = mi.id_producto;

-- Alertas de stock que todavía no se han atendido.
CREATE VIEW v_alertas_stock_pendientes AS
SELECT al.id_alerta,
       al.fecha_alerta,
       DATEDIFF(NOW(), al.fecha_alerta) AS dias_abierta,
       al.tipo_alerta,
       p.id_producto,
       p.nombre_producto,
       al.stock_actual AS stock_al_alertar,
       p.stock_actual AS stock_hoy,
       p.stock_minimo,
       GREATEST(p.stock_minimo - p.stock_actual, 0) AS unidades_para_minimo,
       ib.ubicacion_bodega,
       CONCAT(a.nombre_artesano, ' ', a.apellido_artesano) AS artesano_a_contactar,
       ta.ubicacion AS taller
FROM Alerta_Stock al
JOIN Producto p               ON p.id_producto = al.id_producto
LEFT JOIN Inventario_Bodega ib ON ib.id_producto = p.id_producto
LEFT JOIN Artesano a          ON a.id_artesano = p.id_artesano
LEFT JOIN Taller_Artesanal ta ON ta.id_taller = a.id_taller
WHERE al.atendida = FALSE;

-- Valor del inventario por ubicación de bodega.
CREATE VIEW v_inventario_por_bodega AS
SELECT ib.ubicacion_bodega,
       COUNT(*) AS productos,
       SUM(p.stock_actual) AS unidades,
       SUM(p.precio_cop * p.stock_actual) AS valor_inventario_cop,
       SUM(p.stock_actual <= p.stock_minimo) AS productos_en_alerta,
       MAX(ib.ultima_actualizacion) AS ultima_actualizacion
FROM Inventario_Bodega ib
JOIN Producto p ON p.id_producto = ib.id_producto
GROUP BY ib.ubicacion_bodega;

-- Historial de cambios de precio con su variación.
CREATE VIEW v_historial_precios AS
SELECT ap.id_auditoria,
       ap.id_producto,
       p.nombre_producto,
       ap.precio_anterior_cop,
       ap.precio_nuevo_cop,
       ap.precio_nuevo_cop - ap.precio_anterior_cop AS diferencia_cop,
       ROUND(100 * (ap.precio_nuevo_cop - ap.precio_anterior_cop) / NULLIF(ap.precio_anterior_cop, 0), 2) AS variacion_pct,
       ap.fecha_cambio,
       ap.usuario_db
FROM Auditoria_Precios ap
LEFT JOIN Producto p ON p.id_producto = ap.id_producto;

-- Uso de cada materia prima en los productos.
CREATE VIEW v_materias_primas_uso AS
SELECT mp.id_materia,
       mp.nombre_material,
       mp.tipo_fibra,
       COUNT(pmp.id_producto) AS productos,
       GROUP_CONCAT(CONCAT(p.nombre_producto, IFNULL(CONCAT(' (', pmp.proporcion_uso, ')'), ''))
                    ORDER BY p.nombre_producto SEPARATOR ', ') AS productos_que_la_usan,
       COALESCE(SUM(p.stock_actual), 0) AS unidades_en_stock
FROM Materia_Prima mp
LEFT JOIN Producto_Materia_Prima pmp ON pmp.id_materia = mp.id_materia
LEFT JOIN Producto p                 ON p.id_producto = pmp.id_producto
GROUP BY mp.id_materia, mp.nombre_material, mp.tipo_fibra;

-- ---------------------------------------------------------------------
-- ARTESANOS, TALLERES Y FERIAS
-- ---------------------------------------------------------------------

-- Ficha de cada artesano: origen, taller, técnicas, productos y ferias.
CREATE VIEW v_perfil_artesanos AS
SELECT a.id_artesano,
       CONCAT(a.nombre_artesano, ' ', a.apellido_artesano) AS artesano,
       a.documento,
       mo.nombre_municipio AS municipio_origen,
       d.nombre_departamento AS departamento_origen,
       ta.ubicacion AS taller,
       mt.nombre_municipio AS municipio_taller,
       (SELECT GROUP_CONCAT(t.nombre_tecnica ORDER BY t.nombre_tecnica SEPARATOR ', ')
        FROM Artesano_Tecnica atc
        JOIN Tecnica t ON t.id_tecnica = atc.id_tecnica
        WHERE atc.id_artesano = a.id_artesano) AS tecnicas,
       (SELECT COUNT(*) FROM Producto p WHERE p.id_artesano = a.id_artesano) AS productos,
       (SELECT COUNT(*) FROM Producto p
        WHERE p.id_artesano = a.id_artesano
          AND p.estado_producto = 'Activo' AND p.stock_actual > 0) AS productos_disponibles,
       (SELECT COUNT(*) FROM Participacion_Feria pf WHERE pf.id_artesano = a.id_artesano) AS ferias
FROM Artesano a
JOIN Municipio mo             ON mo.id_municipio = a.id_municipio_origen
JOIN Departamento d           ON d.id_departamento = mo.id_departamento
LEFT JOIN Taller_Artesanal ta ON ta.id_taller = a.id_taller
LEFT JOIN Municipio mt        ON mt.id_municipio = ta.id_municipio;

-- Talleres con sus artesanos, productos y stock frente a su capacidad.
CREATE VIEW v_talleres_resumen AS
SELECT x.*,
       ROUND(100 * x.stock_en_bodega / NULLIF(x.capacidad_productiva, 0), 2) AS stock_vs_capacidad_pct
FROM (
    SELECT ta.id_taller,
           ta.ubicacion,
           m.nombre_municipio,
           d.nombre_departamento,
           ta.capacidad_productiva,
           (SELECT COUNT(*) FROM Artesano a WHERE a.id_taller = ta.id_taller) AS artesanos,
           (SELECT COUNT(*) FROM Producto p
            JOIN Artesano a ON a.id_artesano = p.id_artesano
            WHERE a.id_taller = ta.id_taller) AS productos,
           (SELECT COALESCE(SUM(p.stock_actual), 0) FROM Producto p
            JOIN Artesano a ON a.id_artesano = p.id_artesano
            WHERE a.id_taller = ta.id_taller) AS stock_en_bodega
    FROM Taller_Artesanal ta
    JOIN Municipio m    ON m.id_municipio = ta.id_municipio
    JOIN Departamento d ON d.id_departamento = m.id_departamento
) x;

-- Artesanos por municipio y departamento de origen.
CREATE VIEW v_artesanos_por_region AS
SELECT d.nombre_departamento,
       m.nombre_municipio,
       COUNT(a.id_artesano) AS artesanos,
       (SELECT COUNT(*) FROM Taller_Artesanal ta WHERE ta.id_municipio = m.id_municipio) AS talleres
FROM Municipio m
JOIN Departamento d  ON d.id_departamento = m.id_departamento
LEFT JOIN Artesano a ON a.id_municipio_origen = m.id_municipio
GROUP BY d.nombre_departamento, m.id_municipio, m.nombre_municipio;

-- Ferias con su estado, duración, inscritos y técnicas representadas.
CREATE VIEW v_ferias_participacion AS
SELECT f.id_feria,
       f.nombre_feria,
       f.fecha_inicio,
       f.fecha_fin,
       DATEDIFF(f.fecha_fin, f.fecha_inicio) + 1 AS dias_duracion,
       CASE
           WHEN CURDATE() < f.fecha_inicio THEN 'Próxima'
           WHEN CURDATE() > f.fecha_fin    THEN 'Finalizada'
           ELSE 'En curso'
       END AS estado_feria,
       COUNT(pf.id_artesano) AS artesanos_inscritos,
       GROUP_CONCAT(CONCAT(a.nombre_artesano, ' ', a.apellido_artesano)
                    ORDER BY a.apellido_artesano SEPARATOR ', ') AS artesanos,
       (SELECT GROUP_CONCAT(DISTINCT t.nombre_tecnica ORDER BY t.nombre_tecnica SEPARATOR ', ')
        FROM Participacion_Feria pf2
        JOIN Artesano_Tecnica atc ON atc.id_artesano = pf2.id_artesano
        JOIN Tecnica t            ON t.id_tecnica = atc.id_tecnica
        WHERE pf2.id_feria = f.id_feria) AS tecnicas_representadas
FROM Feria f
LEFT JOIN Participacion_Feria pf ON pf.id_feria = f.id_feria
LEFT JOIN Artesano a             ON a.id_artesano = pf.id_artesano
GROUP BY f.id_feria, f.nombre_feria, f.fecha_inicio, f.fecha_fin;

-- ---------------------------------------------------------------------
-- ADMINISTRACIÓN
-- ---------------------------------------------------------------------

-- Uso de los procedimientos de consulta.
CREATE VIEW v_uso_procedimientos AS
SELECT nombre_procedimiento,
       total_consultas,
       ultima_consulta,
       ultimo_usuario
FROM Estadistica_Consulta;

CALL sp_registrar_departamento('Sucre', @dep_sucre);
CALL sp_registrar_departamento('Antioquia', @dep_antioquia);

CALL sp_registrar_municipio('Sincé', @dep_sucre, @mun_since);
CALL sp_registrar_municipio('Morroa', @dep_sucre, @mun_morroa);
CALL sp_registrar_municipio('San Marcos', @dep_sucre, @mun_san_marcos);
CALL sp_registrar_municipio('Sincelejo', @dep_sucre, @mun_sincelejo);
CALL sp_registrar_municipio('Medellín', @dep_antioquia, @mun_medellin);

CALL sp_registrar_taller('Km 2 Vía Principal Sincé', 150, @mun_since, @taller_since);
CALL sp_registrar_taller('Calle del Artesano #12-45 Morroa', 200, @mun_morroa, @taller_morroa);

CALL sp_registrar_artesano('María', 'Pérez', '1065123456', @mun_morroa, @taller_morroa, @art_maria);
CALL sp_registrar_artesano('Carlos', 'Gómez', '1065654321', @mun_since, @taller_since, @art_carlos);

CALL sp_registrar_tecnica('Tejido en telar', 'Tejido de hamacas en telar vertical tradicional', @tec_telar);
CALL sp_registrar_tecnica('Trenzado de caña flecha', 'Trenzado de fibra de caña flecha para sombreros', @tec_trenzado);
CALL sp_registrar_tecnica('Modelado en barro', 'Modelado a mano y cocción de piezas de barro', @tec_barro);

CALL sp_asignar_tecnica_artesano(@art_maria, @tec_telar);
CALL sp_asignar_tecnica_artesano(@art_carlos, @tec_trenzado);
CALL sp_asignar_tecnica_artesano(@art_carlos, @tec_barro);

CALL sp_registrar_feria('Feria Artesanal de Sucre', '2026-12-10', '2026-12-14', @feria_sucre);
CALL sp_inscribir_artesano_feria(@feria_sucre, @art_maria);
CALL sp_inscribir_artesano_feria(@feria_sucre, @art_carlos);

CALL sp_registrar_categoria('Tejidos', 'Productos elaborados a mano con fibras naturales', @cat_tejidos);
CALL sp_registrar_categoria('Cerámica', 'Piezas de barro modelado y horneado', @cat_ceramica);

CALL sp_registrar_materia_prima('Caña flecha', 'Fibra vegetal', 'Fibra extraída de la hoja de la caña flecha', @mp_cana);
CALL sp_registrar_materia_prima('Algodón', 'Fibra natural', 'Hilo de algodón para telar', @mp_algodon);
CALL sp_registrar_materia_prima('Barro', NULL, 'Arcilla local de Morroa', @mp_barro);

CALL sp_registrar_producto_completo('Hamaca de Cañaflecha Tradicional', 250000.00, 25, 5, @cat_tejidos, 'Bodega A - Estante 1', @prod_hamaca);
CALL sp_registrar_producto_completo('Sombrero Vueltiao 21 Vueltas', 180000.00, 40, 10, @cat_tejidos, 'Bodega A - Estante 2', @prod_sombrero);
CALL sp_registrar_producto_completo('Jarrón de Barro Decorativo', 75000.00, 12, 3, @cat_ceramica, 'Bodega B - Estante 1', @prod_jarron);

CALL sp_asignar_materia_prima_producto(@prod_hamaca, @mp_algodon, '70%');
CALL sp_asignar_materia_prima_producto(@prod_hamaca, @mp_cana, '30%');
CALL sp_asignar_materia_prima_producto(@prod_sombrero, @mp_cana, '100%');
CALL sp_asignar_materia_prima_producto(@prod_jarron, @mp_barro, '100%');

CALL sp_definir_atributo_producto(@prod_hamaca, 'color', 'Natural con franjas negras');
CALL sp_definir_atributo_producto(@prod_hamaca, 'largo_cm', '280');
CALL sp_definir_atributo_producto(@prod_sombrero, 'vueltas', '21');
CALL sp_definir_atributo_producto(@prod_jarron, 'alto_cm', '40');

CALL sp_asignar_origen_producto(@prod_hamaca, @art_maria, @tec_telar);
CALL sp_asignar_origen_producto(@prod_sombrero, @art_carlos, @tec_trenzado);
CALL sp_asignar_origen_producto(@prod_jarron, @art_carlos, @tec_barro);

CALL sp_registrar_entrada_inventario(@prod_jarron, 8, 'Lote de diciembre - taller Morroa');
CALL sp_registrar_ajuste_inventario(@prod_jarron, -1, 'Pieza rota en transporte');

CALL sp_registrar_cliente('Laura Restrepo', 'laura.restrepo@email.com', '3001234567', @cli_laura);
CALL sp_registrar_cliente('Juan Galíndez', 'juan.galindez@email.com', '3109876543', @cli_juan);

CALL sp_registrar_direccion_envio(@cli_laura, 'Cra 45 #23-10', @mun_medellin, @dir_laura);
CALL sp_registrar_direccion_envio(@cli_juan, 'Calle 15 #8-30', @mun_sincelejo, @dir_juan);

CALL sp_registrar_estado_pedido('Pendiente', @est_pendiente);
CALL sp_registrar_estado_pedido('Enviado', @est_enviado);
CALL sp_registrar_estado_pedido('Entregado', @est_entregado);
CALL sp_registrar_estado_pedido('Cancelado', @est_cancelado);

CALL sp_registrar_metodo_pago('Tarjeta de crédito', 'Wompi', @mp_tarjeta);
CALL sp_registrar_metodo_pago('PSE', 'Wompi', @mp_pse);
CALL sp_registrar_metodo_pago('Efectivo', 'Contraentrega', @mp_efectivo);

CALL sp_crear_cabecera_pedido(@dir_laura, @ped_asistido);
CALL sp_agregar_item_artesanal(@ped_asistido, @prod_hamaca, 1);
CALL sp_registrar_pago(@ped_asistido, @mp_efectivo, 'Aprobado', 250000.00, @pago_asistido);

CALL sp_agregar_item_carrito(@cli_juan, @prod_sombrero, 2);
CALL sp_agregar_item_carrito(@cli_juan, @prod_jarron, 1);
CALL sp_procesar_compra_artesanal_integral(@cli_juan, @dir_juan, @mp_pse, @ped_juan, @cod, @msg);
SELECT 'Compra Juan' AS escenario, @ped_juan AS id_pedido, @cod AS codigo, @msg AS mensaje;

CALL sp_cambiar_estado_pedido(@ped_juan, 'Enviado');
CALL sp_cambiar_estado_pedido(@ped_juan, 'Entregado');
CALL sp_registrar_resena(@prod_sombrero, @cli_juan, 5, 'Excelente acabado, auténtico vueltiao.', @res_juan);

CALL sp_agregar_item_carrito(@cli_laura, @prod_jarron, 18);
CALL sp_registrar_ajuste_inventario(@prod_jarron, -5, 'Conteo físico: faltante');
CALL sp_procesar_compra_artesanal_integral(@cli_laura, @dir_laura, @mp_tarjeta, @ped_fallido, @cod, @msg);
SELECT 'Compra Laura sin stock' AS escenario, @ped_fallido AS id_pedido, @cod AS codigo, @msg AS mensaje;
CALL sp_vaciar_carrito(@cli_laura);

CALL sp_agregar_item_carrito(@cli_laura, @prod_sombrero, 3);
CALL sp_procesar_compra_artesanal_integral(@cli_laura, @dir_laura, @mp_tarjeta, @ped_cancelado, @cod, @msg);
CALL sp_cambiar_estado_pedido(@ped_cancelado, 'Cancelado');

CALL sp_cambiar_precio_producto(@prod_sombrero, 195000.00);

CALL sp_registrar_busqueda_semantica(@cli_laura, 'hamaca tejida para regalo', '[0.12, -0.08, 0.33]', @busq_1);

CALL sp_consultar_catalogo(NULL);
CALL sp_consultar_kardex_producto(@prod_jarron);
CALL sp_historial_pedidos_cliente(@cli_laura);

SELECT p.id_producto, p.nombre_producto, c.nombre_categoria, p.precio_cop
FROM Producto p
JOIN Categoria_Producto c ON p.id_categoria = c.id_categoria;

SELECT a.nombre_artesano, a.apellido_artesano, t.ubicacion AS taller_ubicacion, m.nombre_municipio, d.nombre_departamento
FROM Artesano a
JOIN Taller_Artesanal t ON a.id_taller = t.id_taller
JOIN Municipio m ON t.id_municipio = m.id_municipio
JOIN Departamento d ON m.id_departamento = d.id_departamento;

SELECT p.nombre_producto, SUM(dp.cantidad) AS total_unidades_vendidas, SUM(dp.cantidad * dp.precio_unitario_cop) AS total_recaudado
FROM Detalle_Pedido dp
JOIN Producto p ON dp.id_producto = p.id_producto
JOIN Pedido ped ON dp.id_pedido = ped.id_pedido
JOIN Estado_Pedido ep ON ped.id_estado = ep.id_estado
WHERE ep.nombre_estado <> 'Cancelado'
GROUP BY p.id_producto, p.nombre_producto
ORDER BY total_recaudado DESC;

SELECT nombre_producto, precio_cop
FROM Producto
WHERE precio_cop > (SELECT AVG(precio_cop) FROM Producto);

SELECT c.nombre_cliente, c.correo
FROM Cliente c
WHERE c.id_cliente IN (
    SELECT de.id_cliente
    FROM Pedido p
    JOIN Direccion_Envio de ON p.id_direccion = de.id_direccion
    JOIN Detalle_Pedido dp ON dp.id_pedido = p.id_pedido
    GROUP BY p.id_pedido, de.id_cliente
    HAVING SUM(dp.cantidad * dp.precio_unitario_cop) > 200000
);

SELECT nombre_artesano, apellido_artesano
FROM Artesano
WHERE id_taller = (
    SELECT id_taller
    FROM Taller_Artesanal
    ORDER BY capacidad_productiva DESC
    LIMIT 1
);

-- Consultas de las vistas del caso
SELECT * FROM v_catalogo_artesanal_disponible ORDER BY nombre_producto;
SELECT * FROM v_resumen_ventas_artesanos ORDER BY total_ventas_cop DESC;
SELECT * FROM v_kpi_rotacion_inventario ORDER BY indice_rotacion DESC;

-- Consultas de las vistas de apoyo
SELECT * FROM v_detalle_pedidos ORDER BY id_pedido, id_detalle;
SELECT * FROM v_ventas_mensuales ORDER BY periodo;
SELECT * FROM v_ventas_por_categoria ORDER BY total_ventas_cop DESC;
SELECT * FROM v_ventas_por_destino ORDER BY total_ventas_cop DESC;
SELECT * FROM v_top_productos_vendidos ORDER BY puesto;
SELECT * FROM v_productos_sin_ventas;
SELECT * FROM v_ventas_por_tecnica ORDER BY total_ventas_cop DESC;
SELECT * FROM v_estado_pagos_pedido ORDER BY id_pedido;
SELECT * FROM v_recaudo_por_metodo_pago ORDER BY total_recaudado_cop DESC;
SELECT * FROM v_resumen_clientes ORDER BY total_comprado_cop DESC;
SELECT * FROM v_carritos_activos;
SELECT * FROM v_calificacion_productos ORDER BY calificacion_promedio DESC;
SELECT * FROM v_resenas_detalle ORDER BY fecha_resena DESC;
SELECT * FROM v_busquedas_clientes ORDER BY fecha_busqueda DESC;
SELECT * FROM v_kardex_inventario ORDER BY id_producto, fecha_movimiento, id_movimiento;
SELECT * FROM v_alertas_stock_pendientes ORDER BY fecha_alerta;
SELECT * FROM v_inventario_por_bodega;
SELECT * FROM v_historial_precios ORDER BY fecha_cambio DESC;
SELECT * FROM v_materias_primas_uso;
SELECT * FROM v_perfil_artesanos;
SELECT * FROM v_talleres_resumen;
SELECT * FROM v_artesanos_por_region;
SELECT * FROM v_ferias_participacion;
SELECT * FROM v_uso_procedimientos ORDER BY total_consultas DESC;

-- Consultas de la bitácora general
SELECT * FROM vw_resumen_bitacora ORDER BY total_operaciones DESC;
CALL sp_consultar_bitacora('Producto', 'UPDATE', NULL, NULL);
CALL sp_historial_registro_bitacora('Pedido', @ped_juan);

DROP ROLE IF EXISTS rol_catalogo_publico, rol_gestor_ventas, rol_bodega_artesanal, rol_admin_artesanias;
CREATE ROLE rol_catalogo_publico, rol_gestor_ventas, rol_bodega_artesanal, rol_admin_artesanias;

GRANT SELECT ON artesanias_db.vw_catalogo_activo TO rol_catalogo_publico;
GRANT SELECT ON artesanias_db.v_catalogo_artesanal_disponible TO rol_catalogo_publico;
GRANT SELECT ON artesanias_db.v_calificacion_productos       TO rol_catalogo_publico;
GRANT SELECT ON artesanias_db.v_resenas_detalle              TO rol_catalogo_publico;
GRANT SELECT ON artesanias_db.v_ferias_participacion         TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_consultar_catalogo                  TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_consultar_ficha_producto            TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_registrar_cliente                   TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_actualizar_cliente                  TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_registrar_direccion_envio           TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_agregar_item_carrito                TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_actualizar_item_carrito             TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_quitar_item_carrito                 TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_vaciar_carrito                      TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_consultar_carrito                   TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_procesar_compra_artesanal_integral  TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_historial_pedidos_cliente           TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_registrar_resena                    TO rol_catalogo_publico;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_registrar_busqueda_semantica        TO rol_catalogo_publico;

GRANT SELECT ON artesanias_db.vw_catalogo_activo         TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.vw_reporte_pedidos_cliente TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_catalogo_artesanal_disponible TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_resumen_ventas_artesanos     TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_detalle_pedidos              TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_ventas_mensuales             TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_ventas_por_categoria         TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_ventas_por_destino           TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_top_productos_vendidos       TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_ventas_por_tecnica           TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_estado_pagos_pedido          TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_recaudo_por_metodo_pago      TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_resumen_clientes             TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_carritos_activos             TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_calificacion_productos       TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_resenas_detalle              TO rol_gestor_ventas;
GRANT SELECT ON artesanias_db.v_busquedas_clientes           TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_consultar_catalogo                  TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_consultar_ficha_producto            TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_registrar_cliente                   TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_actualizar_cliente                  TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_registrar_direccion_envio           TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_crear_cabecera_pedido               TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_agregar_item_artesanal              TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_procesar_compra_artesanal_integral  TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_registrar_pago                      TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_cambiar_estado_pedido               TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_consultar_pedido                    TO rol_gestor_ventas;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_historial_pedidos_cliente           TO rol_gestor_ventas;

GRANT SELECT ON artesanias_db.vw_alerta_inventario_critico TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.Alerta_Stock TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.v_kpi_rotacion_inventario TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.v_kardex_inventario            TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.v_alertas_stock_pendientes     TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.v_inventario_por_bodega        TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.v_productos_sin_ventas         TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.v_historial_precios            TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.v_materias_primas_uso          TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.v_perfil_artesanos             TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.v_talleres_resumen             TO rol_bodega_artesanal;
GRANT SELECT ON artesanias_db.v_artesanos_por_region         TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_asignar_origen_producto             TO rol_bodega_artesanal;
GRANT EXECUTE ON FUNCTION  artesanias_db.fn_valor_inventario_producto           TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_registrar_producto_completo         TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_actualizar_producto                 TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_cambiar_estado_producto             TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_asignar_materia_prima_producto      TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_quitar_materia_prima_producto       TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_definir_atributo_producto           TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_eliminar_atributo_producto          TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_actualizar_ubicacion_bodega         TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_registrar_entrada_inventario        TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_registrar_ajuste_inventario         TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_consultar_kardex_producto           TO rol_bodega_artesanal;
GRANT EXECUTE ON PROCEDURE artesanias_db.sp_consultar_ficha_producto            TO rol_bodega_artesanal;

GRANT EXECUTE ON artesanias_db.* TO rol_admin_artesanias;
GRANT SELECT  ON artesanias_db.* TO rol_admin_artesanias;

CREATE USER IF NOT EXISTS 'admin_artesanias'@'localhost'    IDENTIFIED BY 'AdminPass123!';
CREATE USER IF NOT EXISTS 'vendedor_artesanias'@'localhost' IDENTIFIED BY 'VendedorPass123!';
CREATE USER IF NOT EXISTS 'bodega_artesanias'@'localhost'   IDENTIFIED BY 'BodegaPass123!';

REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'admin_artesanias'@'localhost';
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'vendedor_artesanias'@'localhost';
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'bodega_artesanias'@'localhost';

GRANT rol_admin_artesanias TO 'admin_artesanias'@'localhost';
GRANT rol_gestor_ventas    TO 'vendedor_artesanias'@'localhost';
GRANT rol_bodega_artesanal TO 'bodega_artesanias'@'localhost';

SET DEFAULT ROLE rol_admin_artesanias TO 'admin_artesanias'@'localhost';
SET DEFAULT ROLE rol_gestor_ventas    TO 'vendedor_artesanias'@'localhost';
SET DEFAULT ROLE rol_bodega_artesanal TO 'bodega_artesanias'@'localhost';

FLUSH PRIVILEGES;

SELECT ROUTINE_TYPE, ROUTINE_NAME, SECURITY_TYPE
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'artesanias_db'
ORDER BY ROUTINE_TYPE, ROUTINE_NAME;

SHOW GRANTS FOR 'vendedor_artesanias'@'localhost' USING rol_gestor_ventas;

SELECT EVENT_OBJECT_TABLE AS tabla, TRIGGER_NAME, ACTION_TIMING, EVENT_MANIPULATION
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'artesanias_db'
ORDER BY EVENT_OBJECT_TABLE, ACTION_TIMING, EVENT_MANIPULATION;
