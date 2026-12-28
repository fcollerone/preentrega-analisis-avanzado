-- CREACION DE LA BASE DE DATOS
-- Ejecutar esta instruccion por separado, conectado a postgres.
-- Luego conectarse a preentrega_modulo4 antes de ejecutar el script.

-- CREATE DATABASE preentrega_modulo4;

-- CREAR TABLAS

BEGIN;

-- TABLA CLIENTES

CREATE TABLE clientes (
    cliente_id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL
);

-- TABLA CATEGORIAS

CREATE TABLE categorias (
    categoria_id SERIAL PRIMARY KEY,
    nombre_categoria VARCHAR(50) NOT NULL
);

-- TABLA PRODUCTOS

CREATE TABLE productos (
    producto_id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio NUMERIC(10,2) NOT NULL CHECK (precio > 0),
    id_categoria INTEGER NOT NULL REFERENCES categorias(categoria_id)
);

-- TABLA VENTAS

CREATE TABLE ventas (
    venta_id SERIAL PRIMARY KEY,
    cliente_id INTEGER NOT NULL REFERENCES clientes(cliente_id),
    producto_id INTEGER NOT NULL REFERENCES productos(producto_id),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    fecha DATE NOT NULL
);

COMMIT;


-- VALIDACIONES

SELECT * FROM clientes;
SELECT * FROM categorias;
SELECT * FROM productos;
SELECT * FROM ventas;



-- INSERCIÓN DE DATOS

BEGIN;

-- CATEGORIAS
INSERT INTO categorias (nombre_categoria)
VALUES
('Tecnologia'),
('Hogar'),
('Deportes');

-- CLIENTES
INSERT INTO clientes (nombre)
VALUES
('Facu'),
('Juan'),
('Lucas'),
('Thomas'),
('Dario');

-- PRODUCTOS
INSERT INTO productos (nombre, precio, id_categoria)
VALUES
('Notebook', 1200.00, 1),
('Mouse', 25.00, 1),
('Monitor', 300.00, 1),
('Licuadora', 80.00, 2),
('Sarten', 40.00, 2),
('Aspiradora', 150.00, 2),
('Pelota', 30.00, 3),
('Bicicleta', 500.00, 3),
('Mancuernas', 60.00, 3),
('Carpa', 200.00, 3);

-- VENTAS
INSERT INTO ventas (cliente_id, producto_id, cantidad, fecha)
VALUES
(1, 2, 2, '2024-03-01'),
(1, 1, 1, '2024-03-05'),
(1, 2, 1, '2024-04-10'),
(2, 4, 1, '2024-03-07'),
(2, 8, 1, '2024-04-02'),
(3, 7, 3, '2024-03-15'),
(3, 7, 2, '2024-04-20'),
(3, 10, 1, '2024-05-01'),
(4, 3, 2, '2024-05-03'),
(4, 5, 1, '2024-05-04');

COMMIT;


-- VALIDACIONES DE DATOS INSERTADOS

SELECT * FROM categorias;
SELECT * FROM clientes;

-- RENTABILIDAD POR CATEGORIA

-- Identificar las categorias con mayores ingresos por ventas.
-- Se calcula el total de unidades vendidas y el importe recaudado.

-- Se utiliza un umbral de $500 para identificar las categorias
-- con mayor relevancia comercial dentro de los datos analizados.

-- Se utiliza HAVING porque el filtro se aplica sobre
-- los ingresos totales calculados mediante SUM.

SELECT
    c.nombre_categoria,
    SUM(v.cantidad) AS unidades_vendidas,
    SUM(v.cantidad * p.precio) AS ingreso_total
FROM ventas v
INNER JOIN productos p
    ON v.producto_id = p.producto_id
INNER JOIN categorias c
    ON p.id_categoria = c.categoria_id
GROUP BY c.nombre_categoria
HAVING SUM(v.cantidad * p.precio) > 500
ORDER BY ingreso_total DESC;

-- CLIENTES SIN COMPRAS

-- Identificar clientes registrados que nunca realizaron compras.
-- Esta informacion permite detectar oportunidades comerciales
-- y desarrollar acciones para incentivar la primera compra.

-- Se utiliza LEFT JOIN para conservar todos los cliente,
-- incluyendo aquellos que no tienen ventas registradas.

-- IS NULL permite identificar clientes sin compras.
-- COALESCE permite reemplazar los valores nulos por cero.

SELECT
    c.cliente_id,
    c.nombre,
    COALESCE(SUM(v.cantidad), 0) AS unidades_compradas,
    COALESCE(SUM(v.cantidad * p.precio), 0) AS importe_total
FROM clientes c
LEFT JOIN ventas v
    ON c.cliente_id = v.cliente_id
LEFT JOIN productos p
    ON v.producto_id = p.producto_id
WHERE v.venta_id IS NULL
GROUP BY c.cliente_id, c.nombre;

-- COMPRAS POR CLIENTE

-- Identificar el producto que cada cliente compro mas veces
-- y conocer la fecha de su ultima compra.

-- Esta informacion permite analizar preferencias de consumo
-- y generar acciones comerciales personalizadas.

-- Se utiliza una subconsulta correlacionada para identificar
-- el producto mas comprado por cada cliente.

-- COUNT permite contar las operaciones de compra.
-- MAX permite identificar la fecha de la ultima compra.

-- Ante un empate en la cantidad de compras,
-- se prioriza el producto comprado mas recientemente.
-- Si persiste el empate, se utiliza el menor ID de producto.

-- LIMIT 1 garantiza un unico producto por cliente.

SELECT
    c.nombre AS cliente,

    (
        SELECT p.nombre
        FROM ventas v2
        INNER JOIN productos p
            ON v2.producto_id = p.producto_id
        WHERE v2.cliente_id = c.cliente_id
        GROUP BY p.producto_id, p.nombre
        ORDER BY COUNT(*) DESC,
                 MAX(v2.fecha) DESC,
                 p.producto_id ASC
        LIMIT 1
    ) AS producto_mas_comprado,

    MAX(v.fecha) AS ultima_compra

FROM clientes c
INNER JOIN ventas v
    ON c.cliente_id = v.cliente_id
GROUP BY c.cliente_id, c.nombre
ORDER BY c.nombre;

-- ============================================================
-- PRE-ENTREGA MODULO 5
-- ANALISIS AVANZADO DE VENTAS CON WINDOW FUNCTIONS
-- ============================================================

-- BASE DE DATOS: preentrega_modulo4
-- MOTOR: PostgreSQL

-- INSTRUCCIONES DE EJECUCION:
-- 1. Abrir pgAdmin 4.
-- 2. Conectarse a la base de datos preentrega_modulo4.
-- 3. Verificar que existan las tablas:
--    ventas, productos y categorias.
-- 4. Ejecutar el script completo.
--
-- Este script utiliza las tablas creadas en el Modulo 4.
-- No modifica ni elimina registros de la base de datos.


-- ============================================================
-- OBJETIVO DE NEGOCIO
-- ============================================================

-- Analizar las ventas mensuales por categoria de producto.
--
-- Se busca:
-- 1. Calcular los ingresos de cada categoria por mes.
-- 2. Identificar las categorias con mayores ingresos mensuales.
-- 3. Calcular los ingresos acumulados de cada categoria.
-- 4. Comparar el ingreso mensual contra el promedio historico.
-- 5. Clasificar el rendimiento mensual de cada categoria.


-- ============================================================
-- VALIDACION INICIAL DE DATOS
-- ============================================================

-- Verificamos que las tablas contengan registros.

SELECT * FROM ventas;
SELECT * FROM productos;
SELECT * FROM categorias;


-- ============================================================
-- CTE 1: VENTAS MENSUALES
-- ============================================================

-- WITH permite definir consultas temporales llamadas CTE.
--
-- La primera CTE se llama ventas_mensuales.
--
-- DATE_TRUNC('month', v.fecha) agrupa las fechas
-- tomando el primer dia de cada mes.
--
-- INNER JOIN relaciona las ventas con sus productos
-- y las categorias correspondientes.
--
-- SUM(v.cantidad * p.precio) calcula los ingresos
-- generados por cada categoria durante cada mes.
--
-- GROUP BY agrupa los registros por mes y categoria.


WITH ventas_mensuales AS (

    SELECT
        DATE_TRUNC('month', v.fecha)::DATE AS mes,

        c.nombre_categoria AS categoria,

        SUM(v.cantidad * p.precio) AS venta_total

    FROM ventas v

    INNER JOIN productos p
        ON v.producto_id = p.producto_id

    INNER JOIN categorias c
        ON p.id_categoria = c.categoria_id

    GROUP BY
        DATE_TRUNC('month', v.fecha),
        c.nombre_categoria

),


-- ============================================================
-- CTE 2: METRICAS DE VENTANA
-- ============================================================

-- La segunda CTE se llama metricas_ventana.
-- Utiliza los resultados de ventas_mensuales.
--
-- Se calculan dos indicadores:
--
-- RANKING MENSUAL:
-- RANK() asigna una posicion a cada categoria
-- segun sus ingresos dentro del mes.
--
-- PARTITION BY mes reinicia el ranking cada mes.
-- ORDER BY venta_total DESC ordena de mayor a menor.
--
-- Si dos categorias tienen el mismo ingreso,
-- RANK() les asigna la misma posicion.
--
-- INGRESOS ACUMULADOS:
-- SUM() OVER() calcula un total progresivo.
--
-- PARTITION BY categoria separa los acumulados
-- para cada categoria.
--
-- ORDER BY mes establece el orden cronologico.
--
-- ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
-- indica que se suman los ingresos desde el primer
-- mes registrado hasta el mes actual.


metricas_ventana AS (

    SELECT

        mes,
        categoria,
        venta_total,

        RANK() OVER (
            PARTITION BY mes
            ORDER BY venta_total DESC
        ) AS ranking_mensual,

        SUM(venta_total) OVER (
            PARTITION BY categoria
            ORDER BY mes
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS venta_acumulada

    FROM ventas_mensuales

)


-- ============================================================
-- CONSULTA FINAL: REPORTE DE ANALISIS DE VENTAS
-- ============================================================

-- Mostramos los cinco componentes solicitados:
--
-- 1. Identificadores: mes y categoria.
-- 2. Metrica base: venta total mensual.
-- 3. Ranking mensual de la categoria.
-- 4. Ingresos acumulados por categoria.
-- 5. Clasificacion del rendimiento.
--
-- AVG(venta_total) OVER(PARTITION BY categoria)
-- calcula el promedio de ingresos mensuales
-- de cada categoria.
--
-- CASE WHEN compara los ingresos del mes
-- con el promedio de esa misma categoria.
--
-- Si el ingreso mensual es mayor o igual
-- al promedio, devuelve 'Exitoso'.
--
-- Si el ingreso mensual es inferior,
-- devuelve 'Bajo el promedio'.
--
-- Se consideran los meses con ventas registradas.
-- Los meses sin ventas no se incluyen en el promedio.
--
-- ORDER BY organiza el reporte cronologicamente
-- y muestra primero las categorias mejor posicionadas.


SELECT

    mes,

    categoria,

    venta_total,

    ranking_mensual,

    venta_acumulada,

    CASE

        WHEN venta_total >= AVG(venta_total) OVER (
            PARTITION BY categoria
        )

        THEN 'Exitoso'

        ELSE 'Bajo el promedio'

    END AS resultado

FROM metricas_ventana

ORDER BY
    mes,
    ranking_mensual,
    categoria;


-- ============================================================
-- FIN DEL SCRIPT
-- ============================================================