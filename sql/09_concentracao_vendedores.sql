-- =============================================================
-- 09 - O faturamento está concentrado em poucos vendedores?
-- Pergunta: quanto os 10%, 20%... maiores vendedores representam do total?
-- Técnica: NTILE(10) divide os vendedores em 10 grupos do maior para o menor
--          (parecido com uma curva ABC).
-- =============================================================
WITH por_vendedor AS (
    SELECT i.seller_id, SUM(i.price) AS faturamento
    FROM itens_pedido i
    JOIN pedidos p ON p.order_id = i.order_id
    WHERE p.order_status = 'delivered'
    GROUP BY i.seller_id
),
em_grupos AS (
    SELECT
        seller_id,
        faturamento,
        NTILE(10) OVER (ORDER BY faturamento DESC) AS grupo
    FROM por_vendedor
)
SELECT
    grupo * 10                                                  AS top_vendedores_pct,
    COUNT(*)                                                    AS vendedores_no_grupo,
    ROUND(SUM(faturamento), 2)                                  AS faturamento_do_grupo,
    ROUND(100.0 * SUM(SUM(faturamento)) OVER (ORDER BY grupo)
          / SUM(SUM(faturamento)) OVER (), 1)                   AS faturamento_acumulado_pct
FROM em_grupos
GROUP BY grupo
ORDER BY grupo;
