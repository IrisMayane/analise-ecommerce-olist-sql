-- =============================================================
-- 05 - Tempo de entrega e taxa de atraso por estado
-- Pergunta: onde a entrega demora mais e onde mais atrasa?
-- Atraso = entregue depois da data prometida ao cliente.
-- Técnica: julianday() para calcular diferença entre datas; CASE para contar atrasos.
-- =============================================================
WITH entregas AS (
    SELECT
        c.customer_state AS estado,
        julianday(p.order_delivered_customer_date)
          - julianday(p.order_purchase_timestamp)              AS dias_ate_entrega,
        CASE WHEN date(p.order_delivered_customer_date)
                  > date(p.order_estimated_delivery_date)
             THEN 1 ELSE 0 END                                  AS atrasou
    FROM pedidos p
    JOIN clientes c ON c.customer_id = p.customer_id
    WHERE p.order_status = 'delivered'
      AND p.order_delivered_customer_date IS NOT NULL
)
SELECT
    estado,
    COUNT(*)                         AS pedidos_entregues,
    ROUND(AVG(dias_ate_entrega), 1)  AS dias_medios_ate_entrega,
    ROUND(100.0 * AVG(atrasou), 1)   AS taxa_atraso_pct
FROM entregas
GROUP BY estado
HAVING COUNT(*) >= 100           -- ignora estados com poucos pedidos
ORDER BY taxa_atraso_pct DESC;
