CREATE DATABASE mini_erp;
USE mini_erp;

/* TABLAS DE ESTADOS */

CREATE TABLE permisos_status (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    description TEXT
);

CREATE TABLE roles_status (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    description TEXT
);


CREATE TABLE person_status (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    description TEXT
);

CREATE TABLE tipo_document_status (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    description TEXT
);


/* TABLAS DE SEGGURIDAD */

CREATE TABLE permisos (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    modulo TEXT,
    tipo TEXT,
    permisos_status_id INT,
    FOREIGN KEY (permisos_status_id) REFERENCES permisos_status(id)
);

CREATE TABLE roles (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    description TEXT,
    role_status_id INT,
    FOREIGN KEY (role_status_id) REFERENCES roles_status(id)
);

/* ROLES Y PERMISOS */

CREATE TABLE rol_permisos (
    id INT PRIMARY KEY,
    permisos_id INT,
    roles_id INT,
    FOREIGN KEY (permisos_id) REFERENCES permisos(id),
    FOREIGN KEY (roles_id) REFERENCES roles(id)
);

/* USUARIOS INTERNOS */

CREATE TABLE usuarios_internos (
    id INT PRIMARY KEY,
    persona_id INT,
    email_corporativo VARCHAR(100),
    password_hash TEXT,
    foto_url TEXT
);

/* USUARIOS ROL */

CREATE TABLE usuario_rol (
    id INT PRIMARY KEY,
    rol_id INT,
    usuario_interno_id INT,
    FOREIGN KEY (rol_id) REFERENCES roles(id),
    FOREIGN KEY (usuario_interno_id) REFERENCES usuarios_internos(id)
);

/* PERMISOS EXTRA */

CREATE TABLE usuario_permisos_extra (
    id INT PRIMARY KEY,
    permiso_id INT,
    usuario_interno_id INT,
    FOREIGN KEY (permiso_id) REFERENCES permisos(id),
    FOREIGN KEY (usuario_interno_id) REFERENCES usuarios_internos(id)
);

/* TIPOS DE DOCUMENTO */

CREATE TABLE tipos_documento (
    id INT PRIMARY KEY,
    tipo_document_status_id INT,
    name VARCHAR(50),
    FOREIGN KEY (tipo_document_status_id) REFERENCES tipo_document_status(id)
);

/* PERSONAS */

CREATE TABLE personas (
    id INT PRIMARY KEY,
    tipo_documento_id INT,
    numero_documento VARCHAR(10),
    nombre VARCHAR(50),
    apellido VARCHAR(50),
    razon_social TEXT,
    direccion TEXT,
    ciudad_id INT,
    telefono VARCHAR(20),
    email VARCHAR(100),
    estado BOOLEAN,
    FOREIGN KEY (tipo_documento_id) REFERENCES tipos_documento(id)
);

/* CLIENTES */

CREATE TABLE clientes (
    id INT PRIMARY KEY,
    persona_id INT,
    genero VARCHAR(50),
    FOREIGN KEY (persona_id) REFERENCES personas(id)
);


/* PROVEEDORES */

CREATE TABLE proveedores (
    id INT PRIMARY KEY,
    persona_id INT,
    cuenta_bancaria INT,
    FOREIGN KEY (persona_id) REFERENCES personas(id)
);


/* CATEGORÍAS */

CREATE TABLE categorias (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    description VARCHAR(255)
);

/* PRODUCTOS */

CREATE TABLE productos (
    id INT PRIMARY KEY,
    codigo INT,
    nombre VARCHAR(50),
    description TEXT,
    categoria_id INT,
    imagen_url TEXT,
    estado BOOLEAN,
    iva_porcentaje SMALLINT,
    utilidad_porcentaje SMALLINT,
    FOREIGN KEY (categoria_id) REFERENCES categorias(id)
);


/* BODEGAS */

CREATE TABLE bodegas (
    id INT PRIMARY KEY,
    codigo INT,
    nombre VARCHAR(50),
    descripcion TEXT,
    estado BOOLEAN
);


/* COMPRAS */

CREATE TABLE compras_cabecera (
    id INT PRIMARY KEY,
    numero_factura INT,
    proveedor_id INT,
    usuario_id INT,
    fecha DATE,
    tipo_pago VARCHAR(50),
    total_bruto FLOAT,
    total_iva FLOAT,
    total_neto FLOAT,
    observaciones TEXT,
    FOREIGN KEY (proveedor_id) REFERENCES proveedores(id),
    FOREIGN KEY (usuario_id) REFERENCES usuarios_internos(id)
);


/* VENTAS */

CREATE TABLE ventas_cabecera (
    id INT PRIMARY KEY,
    numero_factura INT,
    cliente_id INT,
    asesor_id INT,
    usuario_creador_id INT,
    fecha DATE,
    tipo_pago VARCHAR(50),
    total_bruto FLOAT,
    total_iva FLOAT,
    total_descuento FLOAT,
    total_neto FLOAT,
    observaciones TEXT,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id),
    FOREIGN KEY (asesor_id) REFERENCES usuarios_internos(id),
    FOREIGN KEY (usuario_creador_id) REFERENCES usuarios_internos(id)
);


/* DEVOLUCIONES COMPRA */

CREATE TABLE devoluciones_compra (
    id INT PRIMARY KEY,
    compra_id INT,
    numero_devolucion INT,
    total_bruto FLOAT,
    total_iva FLOAT,
    total_neto FLOAT,
    observaciones TEXT,
    fecha DATE,
    FOREIGN KEY (compra_id) REFERENCES compras_cabecera(id)
);


/* DEVOLUCIONES VENTA */

CREATE TABLE devoluciones_ventas (
    id INT PRIMARY KEY,
    numero_devolucion INT,
    venta_id INT,
    total_bruto FLOAT,
    total_iva FLOAT,
    total_neto FLOAT,
    observaciones TEXT,
    fecha DATE,
    FOREIGN KEY (venta_id) REFERENCES ventas_cabecera(id)
);

/* KARDEX (MOVIMIENTOS DE INVENTARIO) */

CREATE TABLE kardex_movimientos (
    id INT PRIMARY KEY,
    producto_id INT,
    bodega_id INT,
    tipo_movimiento_id BOOLEAN,
    referencia_id INT,
    cantidad INT,
    fecha DATE,
    FOREIGN KEY (producto_id) REFERENCES productos(id),
    FOREIGN KEY (bodega_id) REFERENCES bodegas(id)
);

/* =====================================================
CREACIÓN DE ROLES Y PERMISOS - MINI ERP TECNOLOGÍA
===================================================== */


/* =====================================================
1. Crear roles del sistema
===================================================== */

CREATE ROLE rol_administrador;
CREATE ROLE rol_asesor_comercial;
CREATE ROLE rol_coord_inventario;
CREATE ROLE rol_aux_inventario;
CREATE ROLE rol_coord_compras;
CREATE ROLE rol_aux_compras;



/* =====================================================
2. Asignar privilegios a los roles
===================================================== */


/* -----------------------------------------------------
Rol Administrador
Acceso total a toda la base de datos
----------------------------------------------------- */

GRANT ALL PRIVILEGES
ON mini_erp.*
TO rol_administrador;



/* -----------------------------------------------------
Rol Asesor Comercial
Gestiona clientes, ventas y devoluciones de venta
----------------------------------------------------- */

GRANT SELECT, INSERT, UPDATE
ON mini_erp.clientes
TO rol_asesor_comercial;

GRANT SELECT, INSERT, UPDATE
ON mini_erp.ventas_cabecera
TO rol_asesor_comercial;

GRANT SELECT, INSERT, UPDATE
ON mini_erp.devoluciones_ventas
TO rol_asesor_comercial;

GRANT SELECT
ON mini_erp.productos
TO rol_asesor_comercial;

GRANT SELECT
ON mini_erp.bodegas
TO rol_asesor_comercial;



/* -----------------------------------------------------
Rol Coordinador de Inventario
Control total del inventario
----------------------------------------------------- */

GRANT SELECT, INSERT, UPDATE, DELETE
ON mini_erp.productos
TO rol_coord_inventario;

GRANT SELECT, INSERT, UPDATE, DELETE
ON mini_erp.categorias
TO rol_coord_inventario;

GRANT SELECT, INSERT, UPDATE, DELETE
ON mini_erp.bodegas
TO rol_coord_inventario;

GRANT SELECT, INSERT, UPDATE
ON mini_erp.kardex_movimientos
TO rol_coord_inventario;


/* -----------------------------------------------------
Rol Auxiliar de Inventario
Solo gestiona productos y categorías
----------------------------------------------------- */

GRANT SELECT, INSERT, UPDATE
ON mini_erp.productos
TO rol_aux_inventario;

GRANT SELECT, INSERT, UPDATE
ON mini_erp.categorias
TO rol_aux_inventario;

GRANT SELECT
ON mini_erp.bodegas
TO rol_aux_inventario;

/* -----------------------------------------------------
Rol Coordinador de Compras
Control total de compras y proveedores
----------------------------------------------------- */

GRANT SELECT, INSERT, UPDATE, DELETE
ON mini_erp.proveedores
TO rol_coord_compras;

GRANT SELECT, INSERT, UPDATE, DELETE
ON mini_erp.compras_cabecera
TO rol_coord_compras;

GRANT SELECT, INSERT, UPDATE, DELETE
ON mini_erp.devoluciones_compra
TO rol_coord_compras;



/* -----------------------------------------------------
Rol Auxiliar de Compras
Puede registrar compras y devoluciones
pero NO modificar proveedores
----------------------------------------------------- */

GRANT SELECT
ON mini_erp.proveedores
TO rol_aux_compras;

GRANT SELECT, INSERT
ON mini_erp.compras_cabecera
TO rol_aux_compras;

GRANT SELECT, INSERT
ON mini_erp.devoluciones_compra
TO rol_aux_compras;



/* =====================================================
3. Crear usuarios del sistema
===================================================== */

CREATE USER 'admin_user'@'localhost' IDENTIFIED BY 'Admin123!';
CREATE USER 'asesor_user'@'localhost' IDENTIFIED BY 'Asesor123!';
CREATE USER 'coord_inv_user'@'localhost' IDENTIFIED BY 'Inventario123!';
CREATE USER 'aux_inv_user'@'localhost' IDENTIFIED BY 'AuxInv123!';
CREATE USER 'coord_comp_user'@'localhost' IDENTIFIED BY 'Compras123!';
CREATE USER 'aux_comp_user'@'localhost' IDENTIFIED BY 'AuxCompras123!';



/* =====================================================
4. Asignar roles a los usuarios
===================================================== */

GRANT rol_administrador TO 'admin_user'@'localhost';
GRANT rol_asesor_comercial TO 'asesor_user'@'localhost';
GRANT rol_coord_inventario TO 'coord_inv_user'@'localhost';
GRANT rol_aux_inventario TO 'aux_inv_user'@'localhost';
GRANT rol_coord_compras TO 'coord_comp_user'@'localhost';
GRANT rol_aux_compras TO 'aux_comp_user'@'localhost';

/* =====================================================
5. Activar roles por defecto
===================================================== */

SET DEFAULT ROLE ALL TO
'admin_user'@'localhost',
'asesor_user'@'localhost',
'coord_inv_user'@'localhost',
'aux_inv_user'@'localhost',
'coord_comp_user'@'localhost',
'aux_comp_user'@'localhost';

/* =====================================================
6. Aplicar cambios
===================================================== */

FLUSH PRIVILEGES;

/* =====================================================
7. Verificar permisos
===================================================== */

SHOW GRANTS FOR 'admin_user'@'localhost';
SHOW GRANTS FOR 'asesor_user'@'localhost';
SHOW GRANTS FOR 'coord_inv_user'@'localhost';
SHOW GRANTS FOR 'aux_inv_user'@'localhost';
SHOW GRANTS FOR 'coord_comp_user'@'localhost';
SHOW GRANTS FOR 'aux_comp_user'@'localhost';

/* =====================================================
 GESTOR DE ERRORES
===================================================== */

CREATE TABLE error_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    error_code INT,
    error_message TEXT,
    procedure_name VARCHAR(100),
    table_name VARCHAR(100),
    user_name VARCHAR(100),
    error_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


/* =====================================================
procedimientos almacenados que permitan hacer CRUD
===================================================== */

### 1. roles_status

/* -----------------
CREATE 
-------------------*/
DELIMITER $$

CREATE PROCEDURE sp_create_roles_status(
    IN p_name VARCHAR(50),
    IN p_description TEXT
)
BEGIN
INSERT INTO roles_status(name, description)
VALUES(p_name, p_description);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_roles_status()
BEGIN
SELECT * FROM roles_status;
END $$

DELIMITER ;


/* -----------------
UPDATE
-------------------*/

DELIMITER $$
CREATE PROCEDURE sp_update_roles_status(
    IN p_id INT,
    IN p_name VARCHAR(50),
    IN p_description TEXT
)
BEGIN
UPDATE roles_status
SET name = p_name,
    description = p_description
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_roles_status(
    IN p_id INT
)
BEGIN
DELETE FROM roles_status
WHERE id = p_id;
END $$

DELIMITER ;


### 2. permisos_status

/* -----------------
CREATE
-------------------*/
DELIMITER $$

CREATE PROCEDURE sp_create_permisos_status(
    IN p_name VARCHAR(50),
    IN p_description TEXT
)
BEGIN
INSERT INTO permisos_status(name, description)
VALUES(p_name, p_description);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_permisos_status()
BEGIN
SELECT * FROM permisos_status;
END $$
DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_permisos_status(
    IN p_id INT,
    IN p_name VARCHAR(50),
    IN p_description TEXT
)
BEGIN
UPDATE permisos_status
SET name = p_name,
    description = p_description
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_permisos_status(
    IN p_id INT
)
BEGIN
DELETE FROM permisos_status
WHERE id = p_id;
END $$

DELIMITER ;


### 3. person_status

/* -----------------
CREATE
-------------------*/
DELIMITER $$

CREATE PROCEDURE sp_create_person_status(
    IN p_name VARCHAR(50),
    IN p_description TEXT
)
BEGIN
INSERT INTO person_status(name, description)
VALUES(p_name, p_description);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_person_status()
BEGIN
SELECT * FROM person_status;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_person_status(
    IN p_id INT,
    IN p_name VARCHAR(50),
    IN p_description TEXT
)
BEGIN
UPDATE person_status
SET name = p_name,
    description = p_description
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_person_status(
    IN p_id INT
)
BEGIN
DELETE FROM person_status
WHERE id = p_id;
END $$

DELIMITER ;


### 4. tipo_document_status

/* -----------------
CREATE
-------------------*/
DELIMITER $$

CREATE PROCEDURE sp_create_tipo_document_status(
    IN p_name VARCHAR(50),
    IN p_description TEXT
)
BEGIN
INSERT INTO tipo_document_status(name, description)
VALUES(p_name, p_description);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_tipo_document_status()
BEGIN
SELECT * FROM tipo_document_status;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_tipo_document_status(
    IN p_id INT,
    IN p_name VARCHAR(50),
    IN p_description TEXT
)
BEGIN
UPDATE tipo_document_status
SET name = p_name,
    description = p_description
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_tipo_document_status(
    IN p_id INT
)
BEGIN
DELETE FROM tipo_document_status
WHERE id = p_id;
END $$

DELIMITER ;


### 5. roles

/* -----------------
CREATE
-------------------*/
DELIMITER $$

CREATE PROCEDURE sp_create_roles(
IN p_name VARCHAR(50),
IN p_description TEXT,
IN p_role_status_id INT
)
BEGIN
INSERT INTO roles(name, description, role_status_id)
VALUES(p_name, p_description, p_role_status_id);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_roles()
BEGIN
SELECT * FROM roles;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_roles(
IN p_id INT,
IN p_name VARCHAR(50),
IN p_description TEXT,
IN p_role_status_id INT
)
BEGIN
UPDATE roles
SET name = p_name,
description = p_description,
role_status_id = p_role_status_id
WHERE id = p_id;
END $$

DELIMITER ;


/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_roles(
IN p_id INT
)
BEGIN
DELETE FROM roles
WHERE id = p_id;
END $$

DELIMITER ;


### 6. permisos

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_permisos(
IN p_name VARCHAR(50),
IN p_modulo TEXT,
IN p_tipo TEXT,
IN p_permisos_status_id INT
)
BEGIN
INSERT INTO permisos(name, modulo, tipo, permisos_status_id)
VALUES(p_name, p_modulo, p_tipo, p_permisos_status_id);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_permisos()
BEGIN
SELECT * FROM permisos;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_permisos(
IN p_id INT,
IN p_name VARCHAR(50),
IN p_modulo TEXT,
IN p_tipo TEXT,
IN p_permisos_status_id INT
)
BEGIN
UPDATE permisos
SET name = p_name,
modulo = p_modulo,
tipo = p_tipo,
permisos_status_id = p_permisos_status_id
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_permisos(
IN p_id INT
)
BEGIN
DELETE FROM permisos
WHERE id = p_id;
END $$

DELIMITER ;

---

### 7. rol_permisos

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_rol_permisos(
IN p_permisos_id INT,
IN p_roles_id INT
)
BEGIN
INSERT INTO rol_permisos(permisos_id, roles_id)
VALUES(p_permisos_id, p_roles_id);
END $$

DELIMITER ;


/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_rol_permisos()
BEGIN
SELECT * FROM rol_permisos;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_rol_permisos(
IN p_id INT,
IN p_permisos_id INT,
IN p_roles_id INT
)
BEGIN
UPDATE rol_permisos
SET permisos_id = p_permisos_id,
roles_id = p_roles_id
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_rol_permisos(
IN p_id INT
)
BEGIN
DELETE FROM rol_permisos
WHERE id = p_id;
END $$

DELIMITER ;

---

### 8. usuario_rol

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_usuario_rol(
IN p_rol_id INT,
IN p_usuario_interno_id INT
)
BEGIN
INSERT INTO usuario_rol(rol_id, usuario_interno_id)
VALUES(p_rol_id, p_usuario_interno_id);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_usuario_rol()
BEGIN
SELECT * FROM usuario_rol;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_usuario_rol(
IN p_id INT,
IN p_rol_id INT,
IN p_usuario_interno_id INT
)
BEGIN
UPDATE usuario_rol
SET rol_id = p_rol_id,
usuario_interno_id = p_usuario_interno_id
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_usuario_rol(
IN p_id INT
)
BEGIN
DELETE FROM usuario_rol
WHERE id = p_id;
END $$

DELIMITER ;

---

### 9. usuario_permisos_extra

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_usuario_permisos_extra(
IN p_permiso_id INT,
IN p_usuario_interno_id INT
)
BEGIN
INSERT INTO usuario_permisos_extra(permiso_id, usuario_interno_id)
VALUES(p_permiso_id, p_usuario_interno_id);
END $$

DELIMITER ;


/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_usuario_permisos_extra()
BEGIN
SELECT * FROM usuario_permisos_extra;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_usuario_permisos_extra(
IN p_id INT,
IN p_permiso_id INT,
IN p_usuario_interno_id INT
)
BEGIN
UPDATE usuario_permisos_extra
SET permiso_id = p_permiso_id,
usuario_interno_id = p_usuario_interno_id
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_usuario_permisos_extra(
IN p_id INT
)
BEGIN
DELETE FROM usuario_permisos_extra
WHERE id = p_id;
END $$

DELIMITER ;

### 10. tipos_documento

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_tipos_documento(
IN p_tipo_document_status_id INT,
IN p_name VARCHAR(50)
)
BEGIN
INSERT INTO tipos_documento(tipo_document_status_id, name)
VALUES(p_tipo_document_status_id, p_name);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_tipos_documento()
BEGIN
SELECT * FROM tipos_documento;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_tipos_documento(
IN p_id INT,
IN p_tipo_document_status_id INT,
IN p_name VARCHAR(50)
)
BEGIN
UPDATE tipos_documento
SET tipo_document_status_id = p_tipo_document_status_id,
name = p_name
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_tipos_documento(
IN p_id INT
)
BEGIN
DELETE FROM tipos_documento
WHERE id = p_id;
END $$

DELIMITER ;


### 11. personas

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_personas(
IN p_tipo_documento_id INT,
IN p_numero_documento VARCHAR(10),
IN p_nombre VARCHAR(50),
IN p_apellido VARCHAR(50),
IN p_razon_social TEXT,
IN p_direccion TEXT,
IN p_ciudad_id INT,
IN p_telefono VARCHAR(20),
IN p_email VARCHAR(100),
IN p_estado BOOLEAN
)
BEGIN
INSERT INTO personas(
tipo_documento_id,
numero_documento,
nombre,
apellido,
razon_social,
direccion,
ciudad_id,
telefono,
email,
estado
)
VALUES(
p_tipo_documento_id,
p_numero_documento,
p_nombre,
p_apellido,
p_razon_social,
p_direccion,
p_ciudad_id,
p_telefono,
p_email,
p_estado
);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_personas()
BEGIN
SELECT * FROM personas;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_personas(
IN p_id INT,
IN p_tipo_documento_id INT,
IN p_numero_documento VARCHAR(10),
IN p_nombre VARCHAR(50),
IN p_apellido VARCHAR(50),
IN p_razon_social TEXT,
IN p_direccion TEXT,
IN p_ciudad_id INT,
IN p_telefono VARCHAR(20),
IN p_email VARCHAR(100),
IN p_estado BOOLEAN
)
BEGIN
UPDATE personas
SET tipo_documento_id = p_tipo_documento_id,
numero_documento = p_numero_documento,
nombre = p_nombre,
apellido = p_apellido,
razon_social = p_razon_social,
direccion = p_direccion,
ciudad_id = p_ciudad_id,
telefono = p_telefono,
email = p_email,
estado = p_estado
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_personas(
IN p_id INT
)
BEGIN
DELETE FROM personas
WHERE id = p_id;
END $$

DELIMITER ;


### 12. clientes

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_clientes(
IN p_persona_id INT,
IN p_genero VARCHAR(50)
)
BEGIN
INSERT INTO clientes(persona_id, genero)
VALUES(p_persona_id, p_genero);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_clientes()
BEGIN
SELECT * FROM clientes;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_clientes(
IN p_id INT,
IN p_persona_id INT,
IN p_genero VARCHAR(50)
)
BEGIN
UPDATE clientes
SET persona_id = p_persona_id,
genero = p_genero
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_clientes(
IN p_id INT
)
BEGIN
DELETE FROM clientes
WHERE id = p_id;
END $$

DELIMITER ;


### 13. proveedores

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_proveedores(
IN p_persona_id INT,
IN p_cuenta_bancaria INT
)
BEGIN
INSERT INTO proveedores(persona_id, cuenta_bancaria)
VALUES(p_persona_id, p_cuenta_bancaria);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_proveedores()
BEGIN
SELECT * FROM proveedores;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_proveedores(
IN p_id INT,
IN p_persona_id INT,
IN p_cuenta_bancaria INT
)
BEGIN
UPDATE proveedores
SET persona_id = p_persona_id,
cuenta_bancaria = p_cuenta_bancaria
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_proveedores(
IN p_id INT
)
BEGIN
DELETE FROM proveedores
WHERE id = p_id;
END $$

DELIMITER ;

### 14. usuarios_internos

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_usuarios_internos(
IN p_persona_id INT,
IN p_email_corporativo VARCHAR(100),
IN p_password_hash TEXT,
IN p_foto_url TEXT
)
BEGIN
INSERT INTO usuarios_internos(
persona_id,
email_corporativo,
password_hash,
foto_url
)
VALUES(
p_persona_id,
p_email_corporativo,
p_password_hash,
p_foto_url
);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_usuarios_internos()
BEGIN
SELECT * FROM usuarios_internos;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_usuarios_internos(
IN p_id INT,
IN p_persona_id INT,
IN p_email_corporativo VARCHAR(100),
IN p_password_hash TEXT,
IN p_foto_url TEXT
)
BEGIN
UPDATE usuarios_internos
SET persona_id = p_persona_id,
email_corporativo = p_email_corporativo,
password_hash = p_password_hash,
foto_url = p_foto_url
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_usuarios_internos(
IN p_id INT
)
BEGIN
DELETE FROM usuarios_internos
WHERE id = p_id;
END $$

DELIMITER ;


### 15. categorias

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_categorias(
IN p_name VARCHAR(50),
IN p_description VARCHAR(255)
)
BEGIN
INSERT INTO categorias(name, description)
VALUES(p_name, p_description);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_categorias()
BEGIN
SELECT * FROM categorias;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_categorias(
IN p_id INT,
IN p_name VARCHAR(50),
IN p_description VARCHAR(255)
)
BEGIN
UPDATE categorias
SET name = p_name,
description = p_description
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_categorias(
IN p_id INT
)
BEGIN
DELETE FROM categorias
WHERE id = p_id;
END $$

DELIMITER ;


### 16. productos

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_productos(
IN p_codigo INT,
IN p_nombre VARCHAR(50),
IN p_description TEXT,
IN p_categoria_id INT,
IN p_imagen_url TEXT,
IN p_estado BOOLEAN,
IN p_iva_porcentaje SMALLINT,
IN p_utilidad_porcentaje SMALLINT
)
BEGIN
INSERT INTO productos(
codigo,
nombre,
description,
categoria_id,
imagen_url,
estado,
iva_porcentaje,
utilidad_porcentaje
)
VALUES(
p_codigo,
p_nombre,
p_description,
p_categoria_id,
p_imagen_url,
p_estado,
p_iva_porcentaje,
p_utilidad_porcentaje
);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_productos()
BEGIN
SELECT * FROM productos;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_productos(
IN p_id INT,
IN p_codigo INT,
IN p_nombre VARCHAR(50),
IN p_description TEXT,
IN p_categoria_id INT,
IN p_imagen_url TEXT,
IN p_estado BOOLEAN,
IN p_iva_porcentaje SMALLINT,
IN p_utilidad_porcentaje SMALLINT
)
BEGIN
UPDATE productos
SET codigo = p_codigo,
nombre = p_nombre,
description = p_description,
categoria_id = p_categoria_id,
imagen_url = p_imagen_url,
estado = p_estado,
iva_porcentaje = p_iva_porcentaje,
utilidad_porcentaje = p_utilidad_porcentaje
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_productos(
IN p_id INT
)
BEGIN
DELETE FROM productos
WHERE id = p_id;
END $$

DELIMITER ;

### 17. bodegas

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_bodegas(
IN p_codigo INT,
IN p_nombre VARCHAR(50),
IN p_descripcion TEXT,
IN p_estado BOOLEAN
)
BEGIN
INSERT INTO bodegas(
codigo,
nombre,
descripcion,
estado
)
VALUES(
p_codigo,
p_nombre,
p_descripcion,
p_estado
);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_bodegas()
BEGIN
SELECT * FROM bodegas;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_bodegas(
IN p_id INT,
IN p_codigo INT,
IN p_nombre VARCHAR(50),
IN p_descripcion TEXT,
IN p_estado BOOLEAN
)
BEGIN
UPDATE bodegas
SET codigo = p_codigo,
nombre = p_nombre,
descripcion = p_descripcion,
estado = p_estado
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_bodegas(
IN p_id INT
)
BEGIN
DELETE FROM bodegas
WHERE id = p_id;
END $$

DELIMITER ;


### 18. compras_cabecera

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_compras_cabecera(
IN p_numero_factura INT,
IN p_proveedor_id INT,
IN p_usuario_id INT,
IN p_fecha DATE,
IN p_tipo_pago VARCHAR(50),
IN p_total_bruto FLOAT,
IN p_total_iva FLOAT,
IN p_total_neto FLOAT,
IN p_observaciones TEXT
)
BEGIN
INSERT INTO compras_cabecera(
numero_factura,
proveedor_id,
usuario_id,
fecha,
tipo_pago,
total_bruto,
total_iva,
total_neto,
observaciones
)
VALUES(
p_numero_factura,
p_proveedor_id,
p_usuario_id,
p_fecha,
p_tipo_pago,
p_total_bruto,
p_total_iva,
p_total_neto,
p_observaciones
);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_compras_cabecera()
BEGIN
SELECT * FROM compras_cabecera;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_compras_cabecera(
IN p_id INT,
IN p_numero_factura INT,
IN p_proveedor_id INT,
IN p_usuario_id INT,
IN p_fecha DATE,
IN p_tipo_pago VARCHAR(50),
IN p_total_bruto FLOAT,
IN p_total_iva FLOAT,
IN p_total_neto FLOAT,
IN p_observaciones TEXT
)
BEGIN
UPDATE compras_cabecera
SET numero_factura = p_numero_factura,
proveedor_id = p_proveedor_id,
usuario_id = p_usuario_id,
fecha = p_fecha,
tipo_pago = p_tipo_pago,
total_bruto = p_total_bruto,
total_iva = p_total_iva,
total_neto = p_total_neto,
observaciones = p_observaciones
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_compras_cabecera(
IN p_id INT
)
BEGIN
DELETE FROM compras_cabecera
WHERE id = p_id;
END $$

DELIMITER ;


### 19. ventas_cabecera

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_ventas_cabecera(
IN p_numero_factura INT,
IN p_cliente_id INT,
IN p_asesor_id INT,
IN p_usuario_creador_id INT,
IN p_fecha DATE,
IN p_tipo_pago VARCHAR(50),
IN p_total_bruto FLOAT,
IN p_total_iva FLOAT,
IN p_total_descuento FLOAT,
IN p_total_neto FLOAT,
IN p_observaciones TEXT
)
BEGIN
INSERT INTO ventas_cabecera(
numero_factura,
cliente_id,
asesor_id,
usuario_creador_id,
fecha,
tipo_pago,
total_bruto,
total_iva,
total_descuento,
total_neto,
observaciones
)
VALUES(
p_numero_factura,
p_cliente_id,
p_asesor_id,
p_usuario_creador_id,
p_fecha,
p_tipo_pago,
p_total_bruto,
p_total_iva,
p_total_descuento,
p_total_neto,
p_observaciones
);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_ventas_cabecera()
BEGIN
SELECT * FROM ventas_cabecera;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_ventas_cabecera(
IN p_id INT,
IN p_numero_factura INT,
IN p_cliente_id INT,
IN p_asesor_id INT,
IN p_usuario_creador_id INT,
IN p_fecha DATE,
IN p_tipo_pago VARCHAR(50),
IN p_total_bruto FLOAT,
IN p_total_iva FLOAT,
IN p_total_descuento FLOAT,
IN p_total_neto FLOAT,
IN p_observaciones TEXT
)
BEGIN
UPDATE ventas_cabecera
SET numero_factura = p_numero_factura,
cliente_id = p_cliente_id,
asesor_id = p_asesor_id,
usuario_creador_id = p_usuario_creador_id,
fecha = p_fecha,
tipo_pago = p_tipo_pago,
total_bruto = p_total_bruto,
total_iva = p_total_iva,
total_descuento = p_total_descuento,
total_neto = p_total_neto,
observaciones = p_observaciones
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_ventas_cabecera(
IN p_id INT
)
BEGIN
DELETE FROM ventas_cabecera
WHERE id = p_id;
END $$

DELIMITER ;


### 20. devoluciones_compra

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_devoluciones_compra(
IN p_compra_id INT,
IN p_numero_devolucion INT,
IN p_total_bruto FLOAT,
IN p_total_iva FLOAT,
IN p_total_neto FLOAT,
IN p_observaciones TEXT,
IN p_fecha DATE
)
BEGIN
INSERT INTO devoluciones_compra(
compra_id,
numero_devolucion,
total_bruto,
total_iva,
total_neto,
observaciones,
fecha
)
VALUES(
p_compra_id,
p_numero_devolucion,
p_total_bruto,
p_total_iva,
p_total_neto,
p_observaciones,
p_fecha
);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_devoluciones_compra()
BEGIN
SELECT * FROM devoluciones_compra;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_devoluciones_compra(
IN p_id INT,
IN p_compra_id INT,
IN p_numero_devolucion INT,
IN p_total_bruto FLOAT,
IN p_total_iva FLOAT,
IN p_total_neto FLOAT,
IN p_observaciones TEXT,
IN p_fecha DATE
)
BEGIN
UPDATE devoluciones_compra
SET compra_id = p_compra_id,
numero_devolucion = p_numero_devolucion,
total_bruto = p_total_bruto,
total_iva = p_total_iva,
total_neto = p_total_neto,
observaciones = p_observaciones,
fecha = p_fecha
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_devoluciones_compra(
IN p_id INT
)
BEGIN
DELETE FROM devoluciones_compra
WHERE id = p_id;
END $$

DELIMITER ;


### 21. devoluciones_ventas

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_devoluciones_ventas(
IN p_venta_id INT,
IN p_numero_devolucion INT,
IN p_total_bruto FLOAT,
IN p_total_iva FLOAT,
IN p_total_neto FLOAT,
IN p_observaciones TEXT,
IN p_fecha DATE
)
BEGIN
INSERT INTO devoluciones_ventas(
venta_id,
numero_devolucion,
total_bruto,
total_iva,
total_neto,
observaciones,
fecha
)
VALUES(
p_venta_id,
p_numero_devolucion,
p_total_bruto,
p_total_iva,
p_total_neto,
p_observaciones,
p_fecha
);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_devoluciones_ventas()
BEGIN
SELECT * FROM devoluciones_ventas;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_devoluciones_ventas(
IN p_id INT,
IN p_venta_id INT,
IN p_numero_devolucion INT,
IN p_total_bruto FLOAT,
IN p_total_iva FLOAT,
IN p_total_neto FLOAT,
IN p_observaciones TEXT,
IN p_fecha DATE
)
BEGIN
UPDATE devoluciones_ventas
SET venta_id = p_venta_id,
numero_devolucion = p_numero_devolucion,
total_bruto = p_total_bruto,
total_iva = p_total_iva,
total_neto = p_total_neto,
observaciones = p_observaciones,
fecha = p_fecha
WHERE id = p_id;
END $$

DELIMITER ;


/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_devoluciones_ventas(
IN p_id INT
)
BEGIN
DELETE FROM devoluciones_ventas
WHERE id = p_id;
END $$

DELIMITER ;


### 22. kardex_movimientos

/* -----------------
CREATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_create_kardex_movimientos(
IN p_producto_id INT,
IN p_bodega_id INT,
IN p_tipo_movimiento_id BOOLEAN,
IN p_referencia_id INT,
IN p_cantidad INT,
IN p_fecha DATE
)
BEGIN
INSERT INTO kardex_movimientos(
producto_id,
bodega_id,
tipo_movimiento_id,
referencia_id,
cantidad,
fecha
)
VALUES(
p_producto_id,
p_bodega_id,
p_tipo_movimiento_id,
p_referencia_id,
p_cantidad,
p_fecha
);
END $$

DELIMITER ;

/* -----------------
READ
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_read_kardex_movimientos()
BEGIN
SELECT * FROM kardex_movimientos;
END $$

DELIMITER ;

/* -----------------
UPDATE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_update_kardex_movimientos(
IN p_id INT,
IN p_producto_id INT,
IN p_bodega_id INT,
IN p_tipo_movimiento_id BOOLEAN,
IN p_referencia_id INT,
IN p_cantidad INT,
IN p_fecha DATE
)
BEGIN
UPDATE kardex_movimientos
SET producto_id = p_producto_id,
bodega_id = p_bodega_id,
tipo_movimiento_id = p_tipo_movimiento_id,
referencia_id = p_referencia_id,
cantidad = p_cantidad,
fecha = p_fecha
WHERE id = p_id;
END $$

DELIMITER ;

/* -----------------
DELETE
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_delete_kardex_movimientos(
IN p_id INT
)
BEGIN
DELETE FROM kardex_movimientos
WHERE id = p_id;
END $$

DELIMITER ;


### PROCEDIMIENTO REGISTRAR VENTA CON VALIDACION DE STOCK

/* -----------------
TRANSACCION VENTA
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_registrar_venta(
IN p_producto_id INT,
IN p_bodega_id INT,
IN p_cliente_id INT,
IN p_asesor_id INT,
IN p_usuario_id INT,
IN p_cantidad INT,
IN p_total_neto DECIMAL(12,2)
)

BEGIN

DECLARE v_codigo INT;
DECLARE v_mensaje TEXT;
DECLARE v_stock INT;

DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN

GET DIAGNOSTICS CONDITION 1
v_codigo = MYSQL_ERRNO,
v_mensaje = MESSAGE_TEXT;

ROLLBACK;

INSERT INTO error_logs(procedure_name,error_code,error_message)
VALUES('sp_registrar_venta',v_codigo,v_mensaje);

END;

START TRANSACTION;

SELECT SUM(cantidad)
INTO v_stock
FROM kardex_movimientos
WHERE producto_id = p_producto_id
AND bodega_id = p_bodega_id;

IF v_stock < p_cantidad THEN

SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'NO HAY STOCK DISPONIBLE PARA REALIZAR LA VENTA';

END IF;

INSERT INTO ventas_cabecera(
numero_factura,
cliente_id,
asesor_id,
usuario_creador_id,
fecha,
total_neto
)
VALUES(
UUID(),
p_cliente_id,
p_asesor_id,
p_usuario_id,
NOW(),
p_total_neto
);

INSERT INTO kardex_movimientos(
producto_id,
bodega_id,
tipo_movimiento_id,
referencia_id,
cantidad,
fecha
)
VALUES(
p_producto_id,
p_bodega_id,
0,
LAST_INSERT_ID(),
-p_cantidad,
NOW()
);

COMMIT;

END$$

DELIMITER ;


### EVENTO REPORTE MENSUAL VENTAS

/* -----------------
EVENTO REPORTE MENSUAL
-------------------*/

DELIMITER $$

CREATE EVENT ev_reporte_mensual_vendedores
ON SCHEDULE EVERY 1 MONTH
DO

BEGIN

DECLARE v_codigo INT;
DECLARE v_mensaje TEXT;

DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN

GET DIAGNOSTICS CONDITION 1
v_codigo = MYSQL_ERRNO,
v_mensaje = MESSAGE_TEXT;

INSERT INTO error_logs(procedure_name,error_code,error_message)
VALUES('ev_reporte_mensual_vendedores',v_codigo,v_mensaje);

END;

INSERT INTO reporte_ventas_vendedor(
vendedor_id,
total_ventas,
fecha_reporte
)

SELECT
asesor_id,
SUM(total_neto),
NOW()

FROM ventas_cabecera

GROUP BY asesor_id;

END$$

DELIMITER ;


### EVENTO ROTACION PRODUCTOS

/* -----------------
EVENTO ROTACION INVENTARIO
-------------------*/

DELIMITER $$

CREATE EVENT ev_rotacion_productos
ON SCHEDULE EVERY 1 MONTH
DO

BEGIN

DECLARE v_codigo INT;
DECLARE v_mensaje TEXT;

DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN

GET DIAGNOSTICS CONDITION 1
v_codigo = MYSQL_ERRNO,
v_mensaje = MESSAGE_TEXT;

INSERT INTO error_logs(procedure_name,error_code,error_message)
VALUES('ev_rotacion_productos',v_codigo,v_mensaje);

END;

INSERT INTO reporte_rotacion_productos(
producto_id,
total_movimientos,
fecha_reporte
)

SELECT
producto_id,
SUM(cantidad),
NOW()

FROM kardex_movimientos

GROUP BY producto_id;

END$$

DELIMITER ;


### TRIGGER VALIDAR STOCK ANTES DE FACTURAR

/* -----------------
VALIDAR STOCK ANTES DE CREAR FACTURA
-------------------*/

DELIMITER $$

CREATE TRIGGER trg_validar_stock_factura
BEFORE INSERT ON ventas_cabecera
FOR EACH ROW
BEGIN

DECLARE v_codigo INT;
DECLARE v_mensaje TEXT;
DECLARE v_stock INT;

DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN

GET DIAGNOSTICS CONDITION 1
v_codigo = MYSQL_ERRNO,
v_mensaje = MESSAGE_TEXT;

INSERT INTO error_logs(procedure_name,error_code,error_message)
VALUES('trg_validar_stock_factura',v_codigo,v_mensaje);

END;

SELECT SUM(cantidad)
INTO v_stock
FROM kardex_movimientos
WHERE producto_id = NEW.producto_id
AND bodega_id = NEW.bodega_id;

IF v_stock <= 0 THEN

SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'NO SE PUEDE GENERAR LA FACTURA: NO HAY STOCK DISPONIBLE';

END IF;

END$$

DELIMITER ;

### PROCEDIMIENTO FACTURAR CON VALIDACION DE STOCK

/* -----------------
TRANSACCION FACTURA CON CONTROL DE INVENTARIO
-------------------*/

DELIMITER $$

CREATE PROCEDURE sp_facturar_con_stock(
IN p_producto_id INT,
IN p_bodega_id INT,
IN p_cliente_id INT,
IN p_asesor_id INT,
IN p_usuario_id INT,
IN p_cantidad INT,
IN p_total_neto DECIMAL(12,2)
)

BEGIN

DECLARE v_codigo INT;
DECLARE v_mensaje TEXT;
DECLARE v_stock INT;
DECLARE v_factura_id INT;

DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN

GET DIAGNOSTICS CONDITION 1
v_codigo = MYSQL_ERRNO,
v_mensaje = MESSAGE_TEXT;

ROLLBACK;

INSERT INTO error_logs(procedure_name,error_code,error_message)
VALUES('sp_facturar_con_stock',v_codigo,v_mensaje);

END;

START TRANSACTION;

/* VALIDAR STOCK */

SELECT SUM(cantidad)
INTO v_stock
FROM kardex_movimientos
WHERE producto_id = p_producto_id
AND bodega_id = p_bodega_id;

IF v_stock < p_cantidad THEN

SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'NO SE PUEDE FACTURAR: STOCK INSUFICIENTE';

END IF;

/* CREAR FACTURA */

INSERT INTO ventas_cabecera(
numero_factura,
cliente_id,
asesor_id,
usuario_creador_id,
fecha,
total_neto
)
VALUES(
UUID(),
p_cliente_id,
p_asesor_id,
p_usuario_id,
NOW(),
p_total_neto
);

SET v_factura_id = LAST_INSERT_ID();

/* REGISTRAR MOVIMIENTO DE INVENTARIO */

INSERT INTO kardex_movimientos(
producto_id,
bodega_id,
tipo_movimiento_id,
referencia_id,
cantidad,
fecha
)
VALUES(
p_producto_id,
p_bodega_id,
0,
v_factura_id,
-p_cantidad,
NOW()
);

COMMIT;

END$$

DELIMITER ;
