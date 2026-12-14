-- =============================================================
-- 07 - Como os clientes pagam?
-- Pergunta: participação de cada forma de pagamento e média de parcelas.
-- =============================================================
SELECT
    pg.payment_type                                             AS forma_pagamento,
    COUNT(DISTINCT pg.order_id)                                 AS pedidos,
    ROUND(SUM(pg.payment_value), 2)                             AS valor_pago,
    ROUND(100.0 * SUM(pg.payment_value)
          / SUM(SUM(pg.payment_value)) OVER (), 1)              AS participacao_valor_pct,
    ROUND(AVG(pg.payment_value), 2)                             AS valor_medio,
    ROUND(AVG(pg.payment_installments), 1)                      AS parcelas_medias
FROM pagamentos pg
JOIN pedidos p ON p.order_id = pg.order_id
WHERE p.order_status = 'delivered'
  AND pg.payment_type <> 'not_defined'
GROUP BY pg.payment_type
ORDER BY valor_pago DESC;
