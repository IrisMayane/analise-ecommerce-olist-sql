-- =============================================================
-- 01 - Visão geral do negócio
-- Pergunta: qual é o tamanho da operação?
-- Considera só pedidos entregues. Faturamento = valor dos produtos, sem frete.
-- =============================================================
WITH itens_entregues AS (
    SELECT i.order_id, i.price, i.freight_value, c.customer_unique_id
    FROM itens_pedido i
    JOIN pedidos  p ON p.order_id    = i.order_id
    JOIN clientes c ON c.customer_id = p.customer_id
    WHERE p.order_status = 'delivered'
)
SELECT
    COUNT(DISTINCT order_id)                                  AS pedidos,
    COUNT(DISTINCT customer_unique_id)                        AS clientes,
    COUNT(*)                                                  AS itens_vendidos,
    ROUND(SUM(price), 2)                                      AS faturamento,
    ROUND(SUM(freight_value), 2)                              AS frete_total,
    ROUND(SUM(price) / COUNT(DISTINCT order_id), 2)           AS ticket_medio,
    ROUND(1.0 * COUNT(*) / COUNT(DISTINCT order_id), 2)       AS itens_por_pedido
FROM itens_entregues;
