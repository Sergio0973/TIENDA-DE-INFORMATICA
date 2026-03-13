# Mini ERP Tecnología
## Sistema de Gestión Comercial e Inventario

**Autor:** Sergio Andrés Serrano Rivero, Samuel Felipe Calderon, Brayan Snehyder Castro, Samuel Jose Mantilla

**Tecnología:** MySQL  
**Tipo de proyecto:** Sistema de gestión empresarial (Mini ERP)

---

# 1. Descripción del Proyecto

Este proyecto consiste en el diseño e implementación de un **Mini ERP para una empresa de tecnología** especializada en la comercialización de:

- Hardware
- Software
- Servidores
- Equipos tecnológicos

El sistema permite administrar de forma integrada:

- clientes
- proveedores
- productos
- inventario
- ventas
- compras
- devoluciones
- seguridad de usuarios
- reportes automáticos
- control de errores

La empresa cuenta con aproximadamente **200 empleados** y maneja un volumen alto de información, por lo que el sistema fue diseñado siguiendo **buenas prácticas de bases de datos profesionales**.

---

# 2. Ciudades donde opera la empresa

La empresa tiene operaciones en las siguientes ciudades:

- Medellín
- Bogotá
- Bucaramanga
- Barranquilla

---

# 3. Funcionalidades del Sistema

El sistema permite gestionar:

### Gestión de clientes
- registro de clientes
- actualización de datos
- historial de compras

### Gestión de proveedores
- registro de proveedores
- control de compras

### Gestión de productos
- registro de productos
- categorización
- control de IVA y utilidad

### Gestión de inventario
- control por bodegas
- control mediante **Kardex**
- movimientos por:
  - compras
  - ventas
  - devoluciones

### Gestión de ventas
- facturación
- devoluciones
- cálculo de comisión de vendedores

### Gestión de compras
- registro de compras
- devoluciones de compra

### Seguridad del sistema
- roles
- permisos
- control de acceso

---

# 4. Seguridad del Sistema

El sistema maneja control de acceso mediante **roles y permisos**.

Roles implementados:

- Administrador
- Asesor Comercial
- Coordinador de Inventario
- Auxiliar de Inventario
- Coordinador de Compras
- Auxiliar de Compras

Cada rol posee permisos específicos sobre las tablas del sistema.

---

# 5. Manejo de Errores

El sistema implementa una tabla de auditoría llamada:

```
error_logs
```

Esta tabla permite registrar errores generados por:

- procedimientos almacenados
- eventos
- transacciones

Campos principales:

- procedure_name
- error_code
- error_message
- fecha_error

Los procedimientos almacenados utilizan:

```
DECLARE EXIT HANDLER FOR SQLEXCEPTION
GET DIAGNOSTICS
ROLLBACK
```

para registrar errores automáticamente.

---

# 6. Transacciones

Las operaciones críticas utilizan **transacciones** para garantizar la integridad de los datos.

Ejemplo de operaciones que usan transacciones:

- registro de ventas
- control de inventario
- facturación
- registro de compras

Si ocurre un error se ejecuta:

```
ROLLBACK
```

para revertir los cambios.

---

# 7. Automatización mediante Eventos

Se implementaron eventos automáticos para generación de reportes.

### Evento de reporte mensual de ventas

Genera un reporte mensual de ventas agrupadas por vendedor.

### Evento de rotación de productos

Calcula la rotación de productos en inventario para identificar productos de alta o baja demanda.

---

# 8. Control de Inventario

El inventario se controla mediante la tabla:

```
kardex_movimientos
```

Cada movimiento registra:

- producto
- bodega
- tipo de movimiento
- cantidad
- fecha

Los movimientos se generan a partir de:

- compras
- ventas
- devoluciones

---

# 9. Validación de Stock

El sistema implementa validaciones que impiden generar facturas si no existe inventario disponible.

Antes de registrar una venta el sistema:

1. consulta el stock actual
2. compara la cantidad solicitada
3. si no hay stock suficiente se lanza un error

```
SIGNAL SQLSTATE '45000'
```

---

# 10. Procedimientos Almacenados

El sistema implementa **CRUD completo mediante procedimientos almacenados**.

Cada tabla posee operaciones:

- CREATE
- READ
- UPDATE
- DELETE

Estos procedimientos incluyen:

- transacciones
- control de errores
- SQL dinámico

---

# 11. Modelo Físico de la Base de Datos

La base de datos está compuesta por las siguientes tablas.

---

## Tablas de estado

- roles_status
- permisos_status
- person_status
- tipo_document_status

---

## Seguridad

- roles
- permisos
- rol_permisos
- usuario_rol
- usuario_permisos_extra
- usuarios_internos

---

## Gestión de personas

- tipos_documento
- personas
- clientes
- proveedores

---

## Gestión de productos

- categorias
- productos

---

## Gestión de inventario

- bodegas
- kardex_movimientos

---

## Gestión de ventas

- ventas_cabecera
- devoluciones_ventas

---

## Gestión de compras

- compras_cabecera
- devoluciones_compra

---

# 12. Relaciones Principales

Principales relaciones del modelo:

```
personas
 ├── clientes
 ├── proveedores
 └── usuarios_internos

productos
 └── categorias

ventas_cabecera
 └── clientes

compras_cabecera
 └── proveedores

kardex_movimientos
 ├── productos
 └── bodegas
```

---

# 13. Estructura General del Sistema

El sistema sigue una arquitectura modular compuesta por:

```
Seguridad
Personas
Productos
Inventario
Ventas
Compras
Reportes
Auditoría
```

---

# 14. Características Técnicas

El sistema incluye:

- normalización hasta **3FN**
- procedimientos almacenados
- manejo de errores
- control de transacciones
- eventos automáticos
- control de inventario
- roles y permisos
- auditoría de errores

---

# 15. Conclusión

El sistema Mini ERP desarrollado permite administrar de forma eficiente las operaciones comerciales de una empresa de tecnología, garantizando:

- integridad de los datos
- control de inventario
- seguridad del sistema
- automatización de reportes
- escalabilidad para futuras mejoras

Este proyecto implementa prácticas profesionales de desarrollo de bases de datos utilizando **MySQL**.