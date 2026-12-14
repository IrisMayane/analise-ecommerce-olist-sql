-- =============================================================
-- 08 - Os clientes voltam a comprar?
-- Pergunta: quantos clientes fizeram 1, 2, 3 ou mais pedidos?
-- Usa customer_unique_id, que identifica a mesma pessoa em pedidos diferentes.
-- =============================================================
WITH pedidos_por_cliente AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT p.order_id) AS qtd_pedidos
    FROM pedidos p
    JOIN clientes c ON c.customer_id = p.customer_id
    WHERE p.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE WHEN qtd_pedidos >= 3 THEN '3 ou mais pedidos'
         ELSE qtd_pedidos || ' pedido' || CASE WHEN qtd_pedidos > 1 THEN 's' ELSE '' END
    END                                                  AS grupo,
    COUNT(*)                                             AS clientes,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)   AS participacao_pct
FROM pedidos_por_cliente
GROUP BY grupo
ORDER BY MIN(qtd_pedidos);
