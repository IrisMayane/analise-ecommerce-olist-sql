-- =============================================================
-- 04 - Pedidos, ticket médio e peso do frete por estado do cliente
-- Pergunta: onde estão os clientes? O frete pesa mais em alguma região?
-- =============================================================
WITH por_pedido AS (
    SELECT
        p.order_id,
        c.customer_state     AS estado,
        SUM(i.price)         AS valor_produtos,
        SUM(i.freight_value) AS valor_frete
    FROM pedidos p
    JOIN clientes     c ON c.customer_id = p.customer_id
    JOIN itens_pedido i ON i.order_id    = p.order_id
    WHERE p.order_status = 'delivered'
    GROUP BY p.order_id, c.customer_state
)
SELECT
    estado,
    COUNT(*)                                               AS pedidos,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)     AS participacao_pedidos_pct,
    ROUND(AVG(valor_produtos), 2)                          AS ticket_medio,
    ROUND(AVG(valor_frete), 2)                             AS frete_medio,
    ROUND(100.0 * SUM(valor_frete) / SUM(valor_produtos), 1) AS frete_sobre_produto_pct
FROM por_pedido
GROUP BY estado
ORDER BY pedidos DESC;
