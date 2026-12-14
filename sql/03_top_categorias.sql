-- =============================================================
-- 03 - As 10 categorias que mais faturam
-- Pergunta: onde está o dinheiro? Quanto cada categoria representa do total?
-- Técnica: participação percentual com SUM() OVER () e ranking com RANK().
-- =============================================================
WITH por_categoria AS (
    SELECT
        COALESCE(pr.product_category_name, 'sem_categoria') AS categoria,
        COUNT(DISTINCT i.order_id)                          AS pedidos,
        SUM(i.price)                                        AS faturamento,
        AVG(i.price)                                        AS preco_medio
    FROM itens_pedido i
    JOIN pedidos  p  ON p.order_id   = i.order_id
    LEFT JOIN produtos pr ON pr.product_id = i.product_id
    WHERE p.order_status = 'delivered'
    GROUP BY categoria
),
com_ranking AS (
    SELECT
        RANK() OVER (ORDER BY faturamento DESC)               AS posicao,
        categoria,
        pedidos,
        ROUND(faturamento, 2)                                 AS faturamento,
        ROUND(preco_medio, 2)                                 AS preco_medio,
        ROUND(100.0 * faturamento / SUM(faturamento) OVER (), 1) AS participacao_pct
    FROM por_categoria
)
SELECT
    *,
    ROUND(SUM(participacao_pct) OVER (ORDER BY posicao), 1)   AS participacao_acumulada_pct
FROM com_ranking
WHERE posicao <= 10
ORDER BY posicao;
