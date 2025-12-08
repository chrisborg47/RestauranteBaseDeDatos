Proyecto Base de Datos – Restaurante

Repositorio del proyecto de Bases de Datos I – Universidad Latina de Costa Rica.
Desarrollado por el equipo:

Val

Tomás

Tai

Chris

Descripción general

Este proyecto implementa un sistema de gestión para un restaurante o negocio de comida rápida, modelando sus entidades principales: clientes, empleados, mesas, reservas, pedidos, productos, ingredientes, categorías y métodos de pago.

Incluye:

Modelo E–R

Restricciones de integridad (PK, FK, CHECK, UNIQUE, DEFAULT)

Inserción de datos de prueba

Creación de vistas con INNER JOIN, LEFT JOIN y exclusiones

Procedimientos almacenados para inserción/actualización (upserts)

Procedimientos con operadores (LIKE, BETWEEN, EXISTS, NOT EXISTS)

Funciones de agregación, funciones de fila y funciones propias

Triggers de auditoría con bitácora

Ejemplos de ejecución (smoke tests)

restaurante-db/
├─ sql/
│  ├─ 00_bootstrap_restaurante.sql     ← creación completa de BD, datos y vistas
│  ├─ 01_procedimientos_upsert.sql     ← guardar/actualizar cada tabla
│  ├─ 02_procedimientos_consulta.sql   ← operadores, cálculos e informes
│  ├─ 03_funciones.sql                 ← funciones de agregación, fila y propias
│  ├─ 04_bitacora_triggers.sql         ← tabla de auditoría + triggers
│  └─ 05_demo_exposicion.sql           ← scripts de presentación
├─ docs/
│  └─ venn/                            ← diagramas explicativos de la exposición
└─ README.md

Requisitos técnicos

Microsoft SQL Server 2019 o superior

SQL Server Management Studio (SSMS) 21

Permisos suficientes para crear bases de datos

Ejecución paso a paso
1. Abrir SSMS 21

Y conectarse a la instancia local.

2. Abrir el archivo:

sql/00_bootstrap_restaurante.sql

Este script realiza:

Creación de la base de datos Restaurante

Creación de las tablas con todas las restricciones

Inserción de datos de prueba

Creación de 11 vistas

Smoke tests iniciales

3. Ejecutar todo el script (F5)

Verificar:

SELECT DB_NAME() AS Contexto, COUNT(*) AS Tablas FROM sys.tables;
SELECT name FROM sys.views;

| Tabla          | Descripción                         |
| -------------- | ----------------------------------- |
| Cliente        | Datos del cliente                   |
| Empleado       | Personal del restaurante            |
| Mesa           | Número, capacidad y estado          |
| Reserva        | Reservas por cliente y mesa         |
| Metodo_Pago    | Formas de pago                      |
| Pedido         | Encabezado de los pedidos           |
| Categoria      | Clasificación de productos          |
| Ingredientes   | Inventario de insumos               |
| Producto       | Menú del restaurante                |
| Detalle_Pedido | Detalle de productos en cada pedido |
| Bitacora       | Tabla de auditoría                  |

| #  | Nombre                       | Descripción                              |
| -- | ---------------------------- | ---------------------------------------- |
| 1  | ReservasEnMesa               | INNER JOIN entre Reserva, Cliente y Mesa |
| 2  | Pedidos_Por_Cliente          | INNER JOIN entre Pedido y Cliente        |
| 3  | ProductoCategoria            | INNER JOIN entre Producto y Categoria    |
| 4  | DetalleClientes              | Detalles del pedido por cliente          |
| 5  | MetodoPagoCliente            | Pedido con su método de pago             |
| 6  | MesasNoReserva               | Mesas sin reservas (LEFT excluido)       |
| 7  | ClientesQueNoHanPedido       | Clientes sin pedidos                     |
| 8  | EmpleadosPedidos             | Empleados con pedidos (LEFT JOIN)        |
| 9  | ingredientes                 | Productos con ingredientes               |
| 10 | Todos                        | Todos los clientes y sus reservas        |
| 11 | ClientesConPedidosSinReserva | Clientes con pedidos pero sin reservas   |

Procedimientos almacenados

El proyecto incluye:

1. Guardar o actualizar cada tabla (upsert)

sp_guardarCliente

sp_guardarEmpleado

sp_guardarMesa

sp_guardar_pedido

sp_guardar_categoria

sp_guardar_ingrediente

sp_guardarReserva

sp_guardarMetodoPago

sp_guardarProducto

sp_guardarDetallePedido

Cumple el requisito de la parte 1.1.1.

| SP                            | Operador         |
| ----------------------------- | ---------------- |
| `sp_buscarClienteNombre`      | LIKE             |
| `sp_buscarPedidosPrecio`      | BETWEEN          |
| `sp_empleados_con_pedidos`    | EXISTS           |
| `sp_empleados_sin_pedidos`    | NOT EXISTS       |
| `sp_productos_por_categorias` | Simulación de IN |

Además:

sp_clasificar_cliente contiene cálculo matemático + estructura IF.

Cumple la parte 1.1.2 y 1.1.3.

Funciones implementadas
Funciones de agregación (COUNT, SUM, AVG, MIN, MAX)

fn_totalClientes

fn_stock_maximo

fn_totalPedidos

fn_promedioPrecioProductos

fn_minimoTotalPedido

Funciones de fila (UPPER, LOWER, LEFT, RIGHT, LEN)

fn_nombreCompletoMayus

fn_ultimos4_telefono

fn_correoMinuscula

fn_inicialesCliente

fn_longitudNombreProducto

Funciones propias

fn_totalGastadoCliente

fn_nivelCliente

Procedimientos que usan funciones propias

sp_resumenCliente

sp_listarClientesConNivel

Cumple completamente la parte 1.2.

Bitácora y triggers
Tabla creada:

Bitacora (
  entidad,
  fecha_hora,
  actividad,
  dato_manipulado
)

Triggers implementados:

trg_Detalle_Pedido_Insert

trg_Detalle_Pedido_Update

trg_Detalle_Pedido_Delete

Cada trigger registra automáticamente la operación en la bitácora.
Con esto se cumple el apartado 1.3.

Smoke Tests sugeridos

SELECT DB_NAME() AS Contexto, COUNT(*) AS Tablas FROM sys.tables;
SELECT TOP 3 * FROM Cliente;
SELECT TOP 3 * FROM ReservasEnMesa;
SELECT TOP 3 * FROM ClientesConPedidosSinReserva;

EXEC sp_buscarClienteNombre 'a';
EXEC sp_resumenCliente 1;
EXEC sp_listarClientesConNivel;

SELECT * FROM Bitacora;

Créditos del equipo
| Integrante | Responsabilidades                                                                                                      |
| ---------- | ---------------------------------------------------------------------------------------------------------------------- |
| **Val**    | Diagramas E–R, apoyo en funciones y presentación final                                                                 |
| **Tomás**  | Creación de tablas, datos iniciales y varios procedimientos de upsert                                                  |
| **Tai**    | Vistas principales, procedimientos con operadores y primeras funciones                                                 |
| **Chris**  | Integración final del proyecto completo, GitHub, triggers, funciones propias, procedimientos restantes y documentación |

Licencia

Uso académico exclusivo – Proyecto Bases de Datos I
Universidad Latina de Costa Rica
