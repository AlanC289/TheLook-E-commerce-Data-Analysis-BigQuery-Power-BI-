-- Total de Clientes registrados

SELECT COUNT(DISTINCT id) AS total_clientes_registrados FROM `bigquery-public-data.thelook_ecommerce.users`;

-- Cambio de usuarios a lo largo del tiempo
--  agrupar usuarios por año y mes
WITH usuarios_por_mes AS (
  SELECT
    EXTRACT(YEAR FROM created_at) AS anio,
    EXTRACT(MONTH FROM created_at) AS mes,
    COUNT(DISTINCT id) AS usuarios_mes
  FROM `bigquery-public-data.thelook_ecommerce.users`
  GROUP BY anio, mes
)

--  calcular diferencia contra mes anterior
SELECT
  anio,
  mes,
  usuarios_mes,
  LAG(usuarios_mes) OVER (ORDER BY anio, mes) AS usuarios_mes_anterior,
  usuarios_mes - LAG(usuarios_mes) OVER (ORDER BY anio, mes) AS diferencia_vs_mes_anterior
FROM usuarios_por_mes
ORDER BY anio, mes;

-- Usuarios que compraron 
SELECT COUNT(DISTINCT u.id) AS usuarios_con_pedido, 
(SELECT COUNT(DISTINCT id) FROM `bigquery-public-data.thelook_ecommerce.users`) AS total_usuarios, COUNT(DISTINCT u.id) / (SELECT COUNT(DISTINCT id)  FROM `bigquery-public-data.thelook_ecommerce.users`) AS porcentaje_usuarios_activos
 FROM `bigquery-public-data.thelook_ecommerce.users` u
JOIN `bigquery-public-data.thelook_ecommerce.orders` o
ON u.id = o.user_id
WHERE o.created_at IS NOT NULL
AND o.status != 'Cancelled' AND o.status != 'Returned';

--Ingresos totale generados

SELECT
SUM(oi.sale_price) AS total_vendido
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
WHERE oi.status NOT IN ('Cancelled','Returned');

-- Ingresos totales acumulados con el tiempo 

SELECT
EXTRACT(YEAR FROM created_at) AS anio,
EXTRACT(MONTH FROM created_at) AS mes,
SUM(sale_price) AS total_venta
FROM `bigquery-public-data.thelook_ecommerce.order_items`
WHERE status NOT IN ('Cancelled','Returned')
GROUP BY anio, mes
ORDER BY anio, mes;
