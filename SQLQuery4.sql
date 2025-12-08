/* ============================================================
   PROYECTO FINAL – BASE DE DATOS RESTAURANTE
   BASE + PROCEDIMIENTOS + FUNCIONES + TRIGGERS
   ============================================================ */

---------------------------------------------------------------
-- 0. BASE (TABLAS, DATOS, VISTAS) - ESQUELETO PRINCIPAL
---------------------------------------------------------------
CREATE DATABASE Restaurante;
GO
USE Restaurante;
GO

---------------------------
-- TABLAS
---------------------------

-- 1) Cliente
CREATE TABLE dbo.Cliente (
  id_cliente       INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
  nombre_cliente   NVARCHAR(15) NOT NULL,
  apellido_cliente NVARCHAR(15) NOT NULL,
  telefono         NVARCHAR(10) UNIQUE,
  correo           NVARCHAR(100) UNIQUE,
  CONSTRAINT CK_Cliente_TelefonoFormato
    CHECK (telefono IS NULL OR telefono LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]'),
  CONSTRAINT CK_Cliente_CorreoFormato
    CHECK (correo IS NULL OR correo LIKE '%@%.%')
);
GO

-- 2) Empleado
CREATE TABLE dbo.Empleado (
  id_empleado       INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
  nombre_empleado   NVARCHAR(15) NOT NULL,
  apellido_empleado NVARCHAR(15) NOT NULL,
  puesto            NVARCHAR(15) NOT NULL,
  salario           MONEY NOT NULL DEFAULT (367000),
  CONSTRAINT CK_Empleado_SalarioMin CHECK (salario >= 200000),
  CONSTRAINT CK_Empleado_Puesto CHECK (puesto IN (N'Cocinera',N'Mesero',N'Cajera',N'Gerente'))
);
GO

-- 3) Mesa
CREATE TABLE dbo.Mesa (
  id_mesa     INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
  numero_mesa INT UNIQUE NOT NULL,
  capacidad   INT NOT NULL,
  estado      BIT NOT NULL DEFAULT(0),  -- 0 disponible / 1 ocupada
  CONSTRAINT CK_Mesa_CapacidadPositiva CHECK (capacidad > 0)
);
GO

-- 4) Reserva
CREATE TABLE dbo.Reserva (
  id_reserva     INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
  fecha_reserva  DATE NOT NULL,
  hora_reserva   TIME NOT NULL,
  id_cliente     INT NOT NULL,
  id_mesa        INT NOT NULL,
  CONSTRAINT FK_Reserva_Cliente FOREIGN KEY (id_cliente) REFERENCES dbo.Cliente (id_cliente),
  CONSTRAINT FK_Reserva_Mesa    FOREIGN KEY (id_mesa)    REFERENCES dbo.Mesa (id_mesa),
  CONSTRAINT CK_Reserva_FechaFutura CHECK (fecha_reserva >= CAST(GETDATE() AS date))
);
GO

-- Índice único por mesa+fecha+hora
CREATE UNIQUE INDEX UX_Reserva_MesaFechaHora
  ON dbo.Reserva(id_mesa, fecha_reserva, hora_reserva);
GO

-- 5) Metodo_Pago
CREATE TABLE dbo.Metodo_Pago (
  id_metodoP        INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
  tipo_pago         NVARCHAR(10) UNIQUE NOT NULL,
  descripcion_pago  NVARCHAR(200) DEFAULT ('Sin descripcion'),
  CONSTRAINT CK_MetodoPago_Tipos CHECK (tipo_pago IN (N'Efectivo',N'Tarjeta',N'Sinpe',N'Cupon'))
);
GO

-- 6) Pedido
CREATE TABLE dbo.Pedido (
  id_pedido   INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
  fecha       DATE NULL DEFAULT (CAST(GETDATE() AS date)),
  hora        TIME NULL DEFAULT (CONVERT(time, GETDATE())),
  total       MONEY NOT NULL CHECK (total > 0),
  id_cliente  INT NOT NULL,
  id_empleado INT NOT NULL,
  id_metodoP  INT NOT NULL,
  CONSTRAINT FK_Pedido_Cliente       FOREIGN KEY (id_cliente)  REFERENCES dbo.Cliente (id_cliente),
  CONSTRAINT FK_Pedido_Empleado      FOREIGN KEY (id_empleado) REFERENCES dbo.Empleado (id_empleado),
  CONSTRAINT FK_Pedido_Metodo_Pago   FOREIGN KEY (id_metodoP)  REFERENCES dbo.Metodo_Pago (id_metodoP)
);
GO

-- 7) Categoria
CREATE TABLE dbo.Categoria (
  id_categoria      INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
  nombre_categoria  NVARCHAR(50) NOT NULL,
  descripcion       NVARCHAR(200) DEFAULT ('Sin descripcion')
);
GO

CREATE UNIQUE INDEX UQ_Categoria_Nombre ON dbo.Categoria(nombre_categoria);
GO

-- 8) Ingredientes
CREATE TABLE dbo.Ingredientes (
  id_ingrediente     INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
  nombre_ingrediente NVARCHAR(25) UNIQUE NOT NULL,
  cantidad_stock     INT NULL DEFAULT(0),
  CONSTRAINT CK_Ingredientes_Cantidad CHECK (cantidad_stock >= 0)
);
GO

-- 9) Producto
CREATE TABLE dbo.Producto (
  id_producto     INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
  nombre_producto NVARCHAR(75) UNIQUE NOT NULL,
  precio          MONEY NOT NULL,
  id_categoria    INT NOT NULL,
  CONSTRAINT CK_Producto_Precio CHECK (precio > 0),
  CONSTRAINT FK_Producto_Categoria FOREIGN KEY (id_categoria) REFERENCES dbo.Categoria (id_categoria)
);
GO

-- 10) Detalle_Pedido
CREATE TABLE dbo.Detalle_Pedido (
  id_detalleP    INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
  cantidad       INT   NOT NULL CHECK (cantidad > 0),
  subtotal       MONEY NOT NULL CHECK (subtotal > 0),
  id_pedido      INT NOT NULL,
  id_producto    INT NOT NULL,
  id_ingrediente INT NOT NULL,
  CONSTRAINT FK_Detalle_Pedido_Pedido      FOREIGN KEY (id_pedido)     REFERENCES dbo.Pedido (id_pedido),
  CONSTRAINT FK_Detalle_Pedido_Producto    FOREIGN KEY (id_producto)   REFERENCES dbo.Producto (id_producto),
  CONSTRAINT FK_Detalle_Pedido_Ingrediente FOREIGN KEY (id_ingrediente)REFERENCES dbo.Ingredientes (id_ingrediente)
);
GO

---------------------------
-- DATOS
---------------------------
INSERT INTO dbo.Cliente (nombre_cliente, apellido_cliente, telefono, correo) VALUES
 ('Juan',  'Perez',      '7988-1234', 'juan.perez@gmail.com'),
 ('Maria', 'Rodriguez',  '8747-5678', 'maria.rodriguez@gmail.com'),
 ('Carlos','Gomez',      '8912-4321', 'carlos.gomez@gmail.com'),
 ('Laura', 'Fernandez',  '8346-8765', 'laura.fernandez@gmail.com');
SELECT * FROM dbo.Cliente;

INSERT INTO dbo.Empleado (nombre_empleado, apellido_empleado, puesto, salario) VALUES
 ('Ana',  'Lopez',   'Cocinera', 410000),
 ('Mario','Sanchez', 'Mesero',   367000),
 ('Paula','Herrera', 'Cajera',   367000),
 ('Jose', 'Vargas',  'Gerente',  500000);
SELECT * FROM dbo.Empleado;

INSERT INTO dbo.Mesa (numero_mesa, capacidad, estado) VALUES
 (1, 4, 0),
 (2, 2, 1),
 (3, 6, 0),
 (4, 8, 1);
SELECT * FROM dbo.Mesa;

INSERT INTO dbo.Reserva (fecha_reserva, hora_reserva, id_cliente, id_mesa) VALUES
 ('2025-10-20', '18:00:00', 1, 1),
 ('2025-10-21', '12:30:00', 2, 2),
 ('2025-10-22', '19:00:00', 3, 3),
 ('2025-10-23', '20:15:00', 4, 4);
SELECT * FROM dbo.Reserva;

INSERT INTO dbo.Metodo_Pago (tipo_pago, descripcion_pago) VALUES
 ('Efectivo', 'Pago en efectivo'),
 ('Tarjeta',  'Pago con tarjeta credito/debito'),
 ('Sinpe',    'Pago con sinpe movil'),
 ('Cupon',    'Pago con cupon');
SELECT * FROM dbo.Metodo_Pago;

INSERT INTO dbo.Pedido (fecha, hora, total, id_cliente, id_empleado, id_metodoP) VALUES
 ('2025-10-20', '18:30:00', 6500, 1, 2, 1),
 ('2025-10-21', '13:00:00', 5000, 2, 1, 2),
 ('2025-10-22', '19:15:00', 4500, 3, 2, 3),
 ('2025-10-23', '20:45:00', 4200, 4, 1, 1);
SELECT * FROM dbo.Pedido;

INSERT INTO dbo.Categoria (nombre_categoria, descripcion) VALUES
 ('Bebidas', 'Bebidas frias y calientes'),
 ('Comida',  'Platos principales'),
 ('Postres', 'Dulces y postres');
SELECT * FROM dbo.Categoria;

INSERT INTO dbo.Ingredientes (nombre_ingrediente, cantidad_stock) VALUES
 ('Leche', 50),
 ('Harina',100),
 ('Queso', 30),
 ('Tomate',40);
SELECT * FROM dbo.Ingredientes;

INSERT INTO dbo.Producto (nombre_producto, precio, id_categoria) VALUES
 ('Jugo de naranja',    1500, 1),
 ('Pizza Margarita',    5000, 2),
 ('Pastel de chocolate',3000, 3),
 ('Cafe',               1200, 1);
SELECT * FROM dbo.Producto;

INSERT INTO dbo.Detalle_Pedido (id_pedido, id_producto, id_ingrediente, cantidad, subtotal) VALUES
 (1, 1, 1, 1, 1500),
 (1, 2, 3, 1, 5000),
 (2, 2, 4, 1, 5000),
 (3, 3, 1, 1, 3000),
 (3, 4, 1, 1, 1200),
 (4, 4, 1, 1, 1200);
SELECT * FROM dbo.Detalle_Pedido;
GO

---------------------------
-- VISTAS
---------------------------

-- 1
CREATE VIEW dbo.ReservasEnMesa AS
SELECT 
  r.id_reserva      AS ID_Reserva,
  c.nombre_cliente  AS Cliente,
  m.numero_mesa     AS Numero_Mesa,
  m.capacidad       AS Capacidad,
  r.fecha_reserva   AS Fecha,
  r.hora_reserva    AS Hora
FROM dbo.Reserva  r
INNER JOIN dbo.Cliente c ON r.id_cliente = c.id_cliente
INNER JOIN dbo.Mesa    m ON r.id_mesa    = m.id_mesa;
GO

-- 2
CREATE VIEW dbo.Pedidos_Por_Cliente AS
SELECT 
  c.nombre_cliente   AS NombreCliente,
  c.apellido_cliente AS ApellidoCliente,
  p.id_pedido        AS ID_Pedido,
  p.fecha            AS Fecha,
  p.hora             AS Hora,
  p.total            AS Total
FROM dbo.Pedido  p
INNER JOIN dbo.Cliente c ON p.id_cliente = c.id_cliente;
GO

-- 3
CREATE VIEW dbo.ProductoCategoria AS
SELECT  
  p.nombre_producto  AS Producto,
  p.precio           AS Precio,
  c.nombre_categoria AS Categoria,
  c.descripcion      AS Descripcion
FROM dbo.Producto p
INNER JOIN dbo.Categoria c ON p.id_categoria = c.id_categoria;
GO

-- 4
CREATE VIEW dbo.DetalleClientes AS
SELECT  
  dp.id_detalleP     AS ID_Detalle,
  cl.nombre_cliente  AS Cliente,
  pr.nombre_producto AS Producto,
  dp.cantidad        AS Cantidad,
  dp.subtotal        AS Subtotal
FROM dbo.Detalle_Pedido dp
INNER JOIN dbo.Pedido    p  ON dp.id_pedido   = p.id_pedido
INNER JOIN dbo.Cliente   cl ON p.id_cliente   = cl.id_cliente
INNER JOIN dbo.Producto  pr ON dp.id_producto = pr.id_producto;
GO

-- 5
CREATE VIEW dbo.MetodoPagoCliente AS
SELECT  
  p.id_pedido      AS ID_Pedido,
  c.nombre_cliente AS Cliente,
  mp.tipo_pago     AS MetodoPago,
  p.total          AS Total
FROM dbo.Pedido p
INNER JOIN dbo.Cliente     c  ON p.id_cliente  = c.id_cliente
INNER JOIN dbo.Metodo_Pago mp ON p.id_metodoP  = mp.id_metodoP;
GO

-- 6
CREATE VIEW dbo.MesasNoReserva AS
SELECT m.numero_mesa AS NumeroMesa,
       m.capacidad   AS Capacidad,
       m.estado      AS Estado
FROM dbo.Mesa m
LEFT JOIN dbo.Reserva r ON m.id_mesa = r.id_mesa
WHERE r.id_reserva IS NULL;
GO

-- 7
CREATE VIEW dbo.ClientesQueNoHanPedido AS
SELECT  
  c.id_cliente       AS ID_Cliente,
  c.nombre_cliente   AS Nombre,
  c.apellido_cliente AS Apellido,
  c.telefono         AS Telefono,
  c.correo           AS Correo
FROM dbo.Cliente c
LEFT JOIN dbo.Pedido p ON c.id_cliente = p.id_cliente
WHERE p.id_pedido IS NULL;
GO

INSERT INTO dbo.Cliente (nombre_cliente, apellido_cliente, telefono, correo)
VALUES ('LuisPa', 'Chuzo', '9991-9999', 'JuegoGenshin@gmail.com');
GO

-- 8
CREATE VIEW dbo.EmpleadosPedidos AS
SELECT 
  e.id_empleado     AS ID_Empleado,
  e.nombre_empleado AS Empleado,
  e.puesto          AS Puesto,
  p.id_pedido       AS ID_Pedido,
  p.total           AS Total
FROM dbo.Empleado e
LEFT JOIN dbo.Pedido p ON e.id_empleado = p.id_empleado;
GO

-- 9
CREATE VIEW dbo.ingredientes AS
SELECT 
  pr.nombre_producto    AS Producto,
  i.nombre_ingrediente  AS Ingrediente,
  dp.cantidad           AS Cantidad,
  dp.subtotal           AS Subtotal
FROM dbo.Detalle_Pedido dp
INNER JOIN dbo.Producto    pr ON dp.id_producto   = pr.id_producto
INNER JOIN dbo.Ingredientes i ON dp.id_ingrediente = i.id_ingrediente;
GO

-- 10
CREATE VIEW dbo.Todos AS
SELECT 
  c.id_cliente     AS ID_Cliente,
  c.nombre_cliente AS Cliente,
  r.id_reserva     AS ID_Reserva,
  r.fecha_reserva  AS Fecha,
  r.hora_reserva   AS Hora
FROM dbo.Cliente c
LEFT JOIN dbo.Reserva r ON c.id_cliente = r.id_cliente;
GO

-- 11) Clientes con pedidos pero sin reservas
CREATE VIEW dbo.ClientesConPedidosSinReserva AS
SELECT 
  c.id_cliente,
  c.nombre_cliente,
  c.apellido_cliente,
  COUNT(DISTINCT p.id_pedido) AS cantidad_pedidos,
  SUM(p.total)                AS gasto_total
FROM dbo.Cliente  AS c
INNER JOIN dbo.Pedido  AS p ON p.id_cliente = c.id_cliente
LEFT  JOIN dbo.Reserva AS r ON r.id_cliente = c.id_cliente
WHERE r.id_reserva IS NULL
GROUP BY c.id_cliente, c.nombre_cliente, c.apellido_cliente;
GO

---------------------------
-- SMOKE TESTS BASE
---------------------------
SELECT DB_NAME() AS Contexto,
       (SELECT COUNT(*) FROM sys.tables) AS Tablas,
       (SELECT COUNT(*) FROM sys.views)  AS Vistas;
GO

---------------------------------------------------------------
-- 1. PROCEDIMIENTOS ALMACENADOS: GUARDAR / ACTUALIZAR
--    (Tomás + Tai + Val + Chris)
---------------------------------------------------------------
USE Restaurante;
GO

/* Tomás: guardar/actualizar Cliente */
CREATE PROCEDURE dbo.sp_guardarCliente
    @idCliente INT,
    @nombre    VARCHAR(20),
    @apellido  VARCHAR(20),
    @telefono  VARCHAR(20),
    @correo    VARCHAR(75)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Cliente WHERE id_cliente = @idCliente)
    BEGIN
        UPDATE dbo.Cliente
        SET nombre_cliente   = @nombre,
            apellido_cliente = @apellido,
            telefono         = @telefono,
            correo           = @correo
        WHERE id_cliente     = @idCliente;

        PRINT 'Cliente actualizado correctamente.';
        RETURN;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Cliente (nombre_cliente, apellido_cliente, telefono, correo)
        VALUES (@nombre, @apellido, @telefono, @correo);

        PRINT 'Cliente guardado correctamente.';
    END
END;
GO

/* Tomás: guardar/actualizar Empleado */
CREATE PROCEDURE dbo.sp_guardarEmpleado
    @idEmpleado INT,
    @nombre     VARCHAR(20),
    @apellido   VARCHAR(20),
    @puesto     VARCHAR(20),
    @salario    MONEY
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Empleado WHERE id_empleado = @idEmpleado)
    BEGIN
        UPDATE dbo.Empleado
        SET nombre_empleado   = @nombre,
            apellido_empleado = @apellido,
            puesto            = @puesto,
            salario           = @salario
        WHERE id_empleado     = @idEmpleado;

        PRINT 'Empleado actualizado correctamente.';
        RETURN;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Empleado (nombre_empleado, apellido_empleado, puesto, salario)
        VALUES (@nombre, @apellido, @puesto, @salario);

        PRINT 'Empleado guardado correctamente.';
    END
END;
GO

/* Tomás: guardar/actualizar Mesa */
CREATE PROCEDURE dbo.sp_guardarMesa
    @idMesa     INT,
    @numeroMesa INT,
    @capacidad  INT,
    @estado     BIT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Mesa WHERE id_mesa = @idMesa)
    BEGIN
        UPDATE dbo.Mesa
        SET numero_mesa = @numeroMesa,
            capacidad   = @capacidad,
            estado      = @estado
        WHERE id_mesa   = @idMesa;

        PRINT 'Mesa actualizada correctamente.';
        RETURN;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Mesa (numero_mesa, capacidad, estado)
        VALUES (@numeroMesa, @capacidad, @estado);

        PRINT 'Mesa guardada correctamente.';
    END
END;
GO

/* Tai: guardar/actualizar Pedido */
CREATE PROCEDURE dbo.sp_guardar_pedido
    @id_pedido   INT = NULL,
    @fecha       DATE,
    @hora        TIME,
    @total       MONEY,
    @id_cliente  INT,
    @id_empleado INT,
    @id_metodoP  INT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Pedido WHERE id_pedido = @id_pedido)
    BEGIN
        UPDATE dbo.Pedido
        SET fecha       = @fecha,
            hora        = @hora,
            total       = @total,
            id_cliente  = @id_cliente,
            id_empleado = @id_empleado,
            id_metodoP  = @id_metodoP
        WHERE id_pedido = @id_pedido;

        PRINT 'Pedido actualizado';
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Pedido(fecha, hora, total, id_cliente, id_empleado, id_metodoP)
        VALUES(@fecha, @hora, @total, @id_cliente, @id_empleado, @id_metodoP);

        PRINT 'Pedido insertado';
    END
END;
GO

/* Tai: guardar/actualizar Categoria */
CREATE PROCEDURE dbo.sp_guardar_categoria
    @id_categoria     INT = NULL,
    @nombre_categoria NVARCHAR(50),
    @descripcion      NVARCHAR(200)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Categoria WHERE id_categoria = @id_categoria)
    BEGIN
        UPDATE dbo.Categoria
        SET nombre_categoria = @nombre_categoria,
            descripcion      = @descripcion
        WHERE id_categoria   = @id_categoria;

        PRINT 'Categoria actualizada.';
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Categoria (nombre_categoria, descripcion)
        VALUES (@nombre_categoria, @descripcion);

        PRINT 'Categoria insertada.';
    END
END;
GO

/* Tai: guardar/actualizar Ingrediente */
CREATE PROCEDURE dbo.sp_guardar_ingrediente
    @id_ingrediente INT = NULL,
    @nombre         NVARCHAR(25),
    @cantidad_stock INT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Ingredientes WHERE id_ingrediente = @id_ingrediente)
    BEGIN
        UPDATE dbo.Ingredientes
        SET nombre_ingrediente = @nombre,
            cantidad_stock     = @cantidad_stock
        WHERE id_ingrediente   = @id_ingrediente;

        PRINT 'Ingrediente actualizado.';
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Ingredientes (nombre_ingrediente, cantidad_stock)
        VALUES (@nombre, @cantidad_stock);

        PRINT 'Ingrediente insertado.';
    END
END;
GO

/* Val: guardar/actualizar Reserva */
CREATE PROCEDURE dbo.sp_guardarReserva
    @id_reserva    INT  = NULL,
    @fecha_reserva DATE,
    @hora_reserva  TIME,
    @id_cliente    INT,
    @id_mesa       INT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Reserva WHERE id_reserva = @id_reserva)
    BEGIN
        UPDATE dbo.Reserva
        SET fecha_reserva = @fecha_reserva,
            hora_reserva  = @hora_reserva,
            id_cliente    = @id_cliente,
            id_mesa       = @id_mesa
        WHERE id_reserva  = @id_reserva;

        PRINT 'Reserva actualizada correctamente.';
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Reserva (fecha_reserva, hora_reserva, id_cliente, id_mesa)
        VALUES (@fecha_reserva, @hora_reserva, @id_cliente, @id_mesa);

        PRINT 'Reserva insertada correctamente.';
    END
END;
GO

/* Val: guardar/actualizar Metodo_Pago */
CREATE PROCEDURE dbo.sp_guardarMetodoPago
    @id_metodoP       INT          = NULL,
    @tipo_pago        NVARCHAR(10),
    @descripcion_pago NVARCHAR(200) = NULL
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Metodo_Pago WHERE id_metodoP = @id_metodoP)
    BEGIN
        UPDATE dbo.Metodo_Pago
        SET tipo_pago        = @tipo_pago,
            descripcion_pago = ISNULL(@descripcion_pago, descripcion_pago)
        WHERE id_metodoP     = @id_metodoP;

        PRINT 'Metodo de pago actualizado correctamente.';
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Metodo_Pago (tipo_pago, descripcion_pago)
        VALUES (@tipo_pago, ISNULL(@descripcion_pago, 'Sin descripcion'));

        PRINT 'Metodo de pago insertado correctamente.';
    END
END;
GO

/* Chris: guardar/actualizar Producto */
CREATE PROCEDURE dbo.sp_guardarProducto
    @id_producto     INT = NULL,
    @nombre_producto NVARCHAR(75),
    @precio          MONEY,
    @id_categoria    INT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Producto WHERE id_producto = @id_producto)
    BEGIN
        UPDATE dbo.Producto
        SET nombre_producto = @nombre_producto,
            precio          = @precio,
            id_categoria    = @id_categoria
        WHERE id_producto   = @id_producto;

        PRINT 'Producto actualizado correctamente.';
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Producto (nombre_producto, precio, id_categoria)
        VALUES (@nombre_producto, @precio, @id_categoria);

        PRINT 'Producto insertado correctamente.';
    END
END;
GO

/* Chris: guardar/actualizar Detalle_Pedido */
CREATE PROCEDURE dbo.sp_guardarDetallePedido
    @id_detalleP   INT = NULL,
    @id_pedido     INT,
    @id_producto   INT,
    @id_ingrediente INT,
    @cantidad      INT,
    @subtotal      MONEY
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Detalle_Pedido WHERE id_detalleP = @id_detalleP)
    BEGIN
        UPDATE dbo.Detalle_Pedido
        SET id_pedido     = @id_pedido,
            id_producto   = @id_producto,
            id_ingrediente = @id_ingrediente,
            cantidad      = @cantidad,
            subtotal      = @subtotal
        WHERE id_detalleP = @id_detalleP;

        PRINT 'Detalle de pedido actualizado correctamente.';
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Detalle_Pedido (id_pedido, id_producto, id_ingrediente, cantidad, subtotal)
        VALUES (@id_pedido, @id_producto, @id_ingrediente, @cantidad, @subtotal);

        PRINT 'Detalle de pedido insertado correctamente.';
    END
END;
GO

---------------------------------------------------------------
-- 2. PROCEDIMIENTOS ALMACENADOS: CONSULTAS Y OPERADORES
--    (Tai + Tomás + Chris)
---------------------------------------------------------------
USE Restaurante;
GO

/* Tomás: buscar cliente por nombre o apellido (LIKE) */
CREATE PROCEDURE dbo.sp_buscarClienteNombre
    @nombre VARCHAR(50)
AS
BEGIN
    SELECT id_cliente, nombre_cliente, apellido_cliente, telefono, correo
    FROM dbo.Cliente
    WHERE nombre_cliente   LIKE '%' + @nombre + '%'
       OR apellido_cliente LIKE '%' + @nombre + '%';
END;
GO

/* Tomás: buscar pedidos entre min y max (BETWEEN) */
CREATE PROCEDURE dbo.sp_buscarPedidosPrecio
    @min MONEY,
    @max MONEY
AS
BEGIN
    SELECT id_pedido, fecha, hora, total, id_cliente
    FROM dbo.Pedido
    WHERE total BETWEEN @min AND @max;
END;
GO

/* Tai: productos por categorías (simula IN con tabla variable) */
CREATE PROCEDURE dbo.sp_productos_por_categorias
    @cat1 INT = NULL,
    @cat2 INT = NULL,
    @cat3 INT = NULL
AS
BEGIN
    DECLARE @categorias TABLE (id_categoria INT);

    IF @cat1 IS NOT NULL INSERT INTO @categorias SELECT @cat1;
    IF @cat2 IS NOT NULL INSERT INTO @categorias SELECT @cat2;
    IF @cat3 IS NOT NULL INSERT INTO @categorias SELECT @cat3;

    SELECT p.*
    FROM dbo.Producto p
    JOIN @categorias c ON p.id_categoria = c.id_categoria;
END;
GO

/* Tai: empleados con pedidos (EXISTS) */
CREATE PROCEDURE dbo.sp_empleados_con_pedidos
AS
BEGIN
    SELECT E.*
    FROM dbo.Empleado E
    WHERE EXISTS (
        SELECT 1
        FROM dbo.Pedido P
        WHERE P.id_empleado = E.id_empleado
    );
END;
GO

/* Tai: empleados sin pedidos (NOT EXISTS) */
CREATE PROCEDURE dbo.sp_empleados_sin_pedidos
AS
BEGIN
    SELECT E.*
    FROM dbo.Empleado E
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Pedido P
        WHERE P.id_empleado = E.id_empleado
    );
END;
GO

/* Tai: cálculo matemático + IF – clasificar cliente según total */
CREATE PROCEDURE dbo.sp_clasificar_cliente
    @id_cliente INT
AS
BEGIN
    DECLARE @total MONEY;

    SELECT @total = SUM(total)
    FROM dbo.Pedido
    WHERE id_cliente = @id_cliente;

    IF @total IS NULL
    BEGIN
        PRINT 'Cliente no tiene pedidos registrados';
        RETURN;
    END;

    PRINT 'Total consumido:';
    PRINT @total;

    IF @total > 10000
        PRINT 'Cliente frecuente';
    ELSE
        PRINT 'Cliente normal';
END;
GO

-- Chris: SPs que usan funciones propias (se crean al final, pero
-- por seguridad se pueden recrear luego de funciones si hace falta)

---------------------------------------------------------------
-- 3. FUNCIONES
--    (Tai + Tomás + Val + Chris)
---------------------------------------------------------------
USE Restaurante;
GO

/* Tai: función de agrupación – stock máximo de ingredientes */
CREATE FUNCTION dbo.fn_stock_maximo()
RETURNS INT
AS
BEGIN
    DECLARE @maximo INT;
    SELECT @maximo = MAX(cantidad_stock)
    FROM dbo.Ingredientes;
    RETURN @maximo;
END;
GO

/* Tai: función de fila – últimos 4 dígitos del teléfono */
CREATE FUNCTION dbo.fn_ultimos4_telefono (@id_cliente INT)
RETURNS NVARCHAR(4)
AS
BEGIN
    DECLARE @tel NVARCHAR(10);
    SELECT @tel = telefono
    FROM dbo.Cliente
    WHERE id_cliente = @id_cliente;
    RETURN RIGHT(@tel, 4);
END;
GO

/* Tomás: total de clientes (COUNT) */
CREATE FUNCTION dbo.fn_totalClientes()
RETURNS INT
AS
BEGIN
    DECLARE @total INT;
    SELECT @total = COUNT(*) FROM dbo.Cliente;
    RETURN @total;
END;
GO

/* Tomás: nombre completo en mayúsculas (UPPER) */
CREATE FUNCTION dbo.fn_nombreCompletoMayus
(
    @nombre   VARCHAR(20),
    @apellido VARCHAR(20)
)
RETURNS VARCHAR(40)
AS
BEGIN
    RETURN UPPER(@nombre + ' ' + @apellido);
END;
GO

/* Val: Agrupación 1 – cantidad total de pedidos */
CREATE FUNCTION dbo.fn_totalPedidos()
RETURNS INT
AS
BEGIN
    DECLARE @total INT;
    SELECT @total = COUNT(*) FROM dbo.Pedido;
    RETURN @total;
END;
GO

/* Val: Agrupación 2 – promedio de precio de productos */
CREATE FUNCTION dbo.fn_promedioPrecioProductos()
RETURNS MONEY
AS
BEGIN
    DECLARE @promedio MONEY;
    SELECT @promedio = AVG(precio) FROM dbo.Producto;
    RETURN @promedio;
END;
GO

/* Val: Agrupación 3 – mínimo total de un pedido */
CREATE FUNCTION dbo.fn_minimoTotalPedido()
RETURNS MONEY
AS
BEGIN
    DECLARE @minimo MONEY;
    SELECT @minimo = MIN(total) FROM dbo.Pedido;
    RETURN @minimo;
END;
GO

/* Val: Fila 1 – correo del cliente en minúsculas (LOWER) */
CREATE FUNCTION dbo.fn_correoMinuscula (@id_cliente INT)
RETURNS NVARCHAR(100)
AS
BEGIN
    DECLARE @correo NVARCHAR(100);
    SELECT @correo = LOWER(correo)
    FROM dbo.Cliente
    WHERE id_cliente = @id_cliente;
    RETURN @correo;
END;
GO

/* Val: Fila 2 – iniciales del cliente (LEFT) */
CREATE FUNCTION dbo.fn_inicialesCliente (@id_cliente INT)
RETURNS NVARCHAR(4)
AS
BEGIN
    DECLARE @nombre   NVARCHAR(15),
            @apellido NVARCHAR(15);

    SELECT @nombre   = nombre_cliente,
           @apellido = apellido_cliente
    FROM dbo.Cliente
    WHERE id_cliente = @id_cliente;

    RETURN LEFT(@nombre,1) + LEFT(@apellido,1);
END;
GO

/* Val: Fila 3 – longitud del nombre del producto (LEN) */
CREATE FUNCTION dbo.fn_longitudNombreProducto (@id_producto INT)
RETURNS INT
AS
BEGIN
    DECLARE @nombre NVARCHAR(75);
    SELECT @nombre = nombre_producto
    FROM dbo.Producto
    WHERE id_producto = @id_producto;
    RETURN LEN(@nombre);
END;
GO

/* Chris: Función propia 1 – total gastado por cliente */
CREATE FUNCTION dbo.fn_totalGastadoCliente (@id_cliente INT)
RETURNS MONEY
AS
BEGIN
    DECLARE @total MONEY;
    SELECT @total = SUM(total)
    FROM dbo.Pedido
    WHERE id_cliente = @id_cliente;
    RETURN ISNULL(@total, 0);
END;
GO

/* Chris: Función propia 2 – nivel del cliente según gasto */
CREATE FUNCTION dbo.fn_nivelCliente (@id_cliente INT)
RETURNS NVARCHAR(20)
AS
BEGIN
    DECLARE @total MONEY;
    SELECT @total = dbo.fn_totalGastadoCliente(@id_cliente);

    IF @total >= 20000
        RETURN N'VIP';
    IF @total >= 10000
        RETURN N'Frecuente';

    RETURN N'Normal';
END;
GO

---------------------------------------------------------------
-- 2.b (DESPUÉS DE FUNCIONES): SP QUE USAN FUNCIONES PROPIAS
---------------------------------------------------------------
USE Restaurante;
GO

/* Chris: resumen de un cliente usando funciones propias */
CREATE PROCEDURE dbo.sp_resumenCliente
    @id_cliente INT
AS
BEGIN
    SELECT 
        c.id_cliente,
        c.nombre_cliente,
        c.apellido_cliente,
        dbo.fn_totalGastadoCliente(c.id_cliente) AS total_gastado,
        dbo.fn_nivelCliente(c.id_cliente)        AS nivel
    FROM dbo.Cliente c
    WHERE c.id_cliente = @id_cliente;
END;
GO

/* Chris: listar todos los clientes con nivel */
CREATE PROCEDURE dbo.sp_listarClientesConNivel
AS
BEGIN
    SELECT 
        c.id_cliente,
        c.nombre_cliente,
        c.apellido_cliente,
        dbo.fn_totalGastadoCliente(c.id_cliente) AS total_gastado,
        dbo.fn_nivelCliente(c.id_cliente)        AS nivel
    FROM dbo.Cliente c;
END;
GO

---------------------------------------------------------------
-- 4. BITÁCORA Y TRIGGERS
---------------------------------------------------------------
USE Restaurante;
GO

/* Tabla de bitácora sin relaciones */
CREATE TABLE dbo.Bitacora (
    id_bitacora      INT IDENTITY(1,1) PRIMARY KEY,
    entidad          NVARCHAR(50)  NOT NULL,
    fecha_hora       DATETIME      NOT NULL,
    actividad        NVARCHAR(20)  NOT NULL,   -- INSERT / UPDATE / DELETE
    dato_manipulado  NVARCHAR(400) NOT NULL
);
GO

/* Trigger INSERT en Detalle_Pedido */
CREATE TRIGGER dbo.trg_Detalle_Pedido_Insert
ON dbo.Detalle_Pedido
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Bitacora (entidad, fecha_hora, actividad, dato_manipulado)
    SELECT 
        'Detalle_Pedido' AS entidad,
        GETDATE()        AS fecha_hora,
        'INSERT'         AS actividad,
        CONCAT(
            'id_detalleP=', i.id_detalleP,
            ', id_pedido=', i.id_pedido,
            ', id_producto=', i.id_producto,
            ', id_ingrediente=', i.id_ingrediente,
            ', cantidad=', i.cantidad,
            ', subtotal=', i.subtotal
        ) AS dato_manipulado
    FROM inserted i;
END;
GO

/* Trigger UPDATE en Detalle_Pedido */
CREATE TRIGGER dbo.trg_Detalle_Pedido_Update
ON dbo.Detalle_Pedido
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Bitacora (entidad, fecha_hora, actividad, dato_manipulado)
    SELECT 
        'Detalle_Pedido' AS entidad,
        GETDATE()        AS fecha_hora,
        'UPDATE'         AS actividad,
        CONCAT(
            'id_detalleP=', i.id_detalleP,
            ', id_pedido=', i.id_pedido,
            ', id_producto=', i.id_producto,
            ', id_ingrediente=', i.id_ingrediente,
            ', cantidad=', i.cantidad,
            ', subtotal=', i.subtotal
        ) AS dato_manipulado
    FROM inserted i;
END;
GO

/* Trigger DELETE en Detalle_Pedido */
CREATE TRIGGER dbo.trg_Detalle_Pedido_Delete
ON dbo.Detalle_Pedido
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Bitacora (entidad, fecha_hora, actividad, dato_manipulado)
    SELECT 
        'Detalle_Pedido' AS entidad,
        GETDATE()        AS fecha_hora,
        'DELETE'         AS actividad,
        CONCAT(
            'id_detalleP=', d.id_detalleP,
            ', id_pedido=', d.id_pedido,
            ', id_producto=', d.id_producto,
            ', id_ingrediente=', d.id_ingrediente,
            ', cantidad=', d.cantidad,
            ', subtotal=', d.subtotal
        ) AS dato_manipulado
    FROM deleted d;
END;
GO

---------------------------------------------------------------
-- 5. DEMO RÁPIDA (EXPOSICIÓN)
---------------------------------------------------------------
USE Restaurante;
GO

-- Ejemplos de ejecución:

--SELECT de funciones:
SELECT dbo.fn_totalClientes() AS TotalClientes;
SELECT dbo.fn_stock_maximo() AS StockMaximo;
SELECT dbo.fn_promedioPrecioProductos() AS PromedioPrecio;
SELECT dbo.fn_ultimos4_telefono(1) AS Ultimos4Telefono;

-- SP con operadores:
EXEC dbo.sp_buscarClienteNombre @nombre = 'a';
EXEC dbo.sp_buscarPedidosPrecio @min = 4000, @max = 7000;
EXEC dbo.sp_empleados_con_pedidos;
EXEC dbo.sp_empleados_sin_pedidos;

-- SP que usan funciones propias:
EXEC dbo.sp_resumenCliente @id_cliente = 1;
EXEC dbo.sp_listarClientesConNivel;

-- Probar triggers:
INSERT INTO dbo.Detalle_Pedido (id_pedido, id_producto, id_ingrediente, cantidad, subtotal)
VALUES (1, 1, 1, 2, 3000);
UPDATE dbo.Detalle_Pedido SET cantidad = 3 WHERE id_detalleP = 1;
DELETE FROM dbo.Detalle_Pedido WHERE id_detalleP = 1;
SELECT * FROM dbo.Bitacora;
