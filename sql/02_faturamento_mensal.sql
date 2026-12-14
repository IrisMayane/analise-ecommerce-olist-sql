-- =============================================================
-- 02 - Faturamento e pedidos por mês, com crescimento mês a mês
-- Pergunta: o negócio está crescendo? Existe sazonalidade?
-- Período: jan/2017 a ago/2018 (os meses fora disso têm poucos dados).
-- Técnica: CTE + função de janela LAG para comparar com o mês anterior.
-- =============================================================
WITH mensal AS (
    SELECT
        strftime('%Y-%m', p.order_purchase_timestamp) AS mes,
        COUNT(DISTINCT p.order_id)                     AS pedidos,
        SUM(i.price)                                   AS faturamento
    FROM pedidos p
    JOIN itens_pedido i ON i.order_id = p.order_id
    WHERE p.order_status = 'delivered'
      AND p.order_purchase_timestamp >= '2017-01-01'
      AND p.order_purchase_timestamp <  '2018-09-01'
    GROUP BY mes
)
SELECT
    mes,
    pedidos,
    ROUND(faturamento, 2)                                   AS faturamento,
    ROUND(faturamento / pedidos, 2)                         AS ticket_medio,
    ROUND(100.0 * (faturamento - LAG(faturamento) OVER (ORDER BY mes))
          / LAG(faturamento) OVER (ORDER BY mes), 1)        AS crescimento_pct
FROM mensal
ORDER BY mes;
