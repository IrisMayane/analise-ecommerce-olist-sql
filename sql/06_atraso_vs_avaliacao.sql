-- =============================================================
-- 06 - O atraso na entrega derruba a nota do cliente?
-- Pergunta: qual a nota média e a % de notas ruins (1 ou 2) por faixa de atraso?
-- Técnica: CASE para criar faixas; média de avaliações por pedido.
-- =============================================================
WITH nota_por_pedido AS (
    -- alguns pedidos têm mais de uma avaliação: usamos a média
    SELECT order_id, AVG(review_score) AS nota
    FROM avaliacoes
    GROUP BY order_id
),
entregas AS (
    SELECT
        p.order_id,
        CAST(julianday(date(p.order_delivered_customer_date))
           - julianday(date(p.order_estimated_delivery_date)) AS INTEGER) AS dias_de_atraso
    FROM pedidos p
    WHERE p.order_status = 'delivered'
      AND p.order_delivered_customer_date IS NOT NULL
),
com_faixa AS (
    SELECT
        e.order_id,
        n.nota,
        CASE
            WHEN e.dias_de_atraso <= 0  THEN '1. No prazo ou antes'
            WHEN e.dias_de_atraso <= 3  THEN '2. Atraso de 1 a 3 dias'
            WHEN e.dias_de_atraso <= 7  THEN '3. Atraso de 4 a 7 dias'
            WHEN e.dias_de_atraso <= 14 THEN '4. Atraso de 8 a 14 dias'
            ELSE                             '5. Atraso de mais de 14 dias'
        END AS faixa_atraso
    FROM entregas e
    JOIN nota_por_pedido n ON n.order_id = e.order_id
)
SELECT
    faixa_atraso,
    COUNT(*)                                                   AS pedidos,
    ROUND(AVG(nota), 2)                                        AS nota_media,
    ROUND(100.0 * AVG(CASE WHEN nota <= 2 THEN 1 ELSE 0 END), 1) AS notas_ruins_pct
FROM com_faixa
GROUP BY faixa_atraso
ORDER BY faixa_atraso;
