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
