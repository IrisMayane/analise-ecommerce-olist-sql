-- =============================================================
-- 10 - Quais categorias têm os clientes mais insatisfeitos?
-- Pergunta: nota média, % de notas ruins e taxa de atraso por categoria.
-- Só categorias com pelo menos 500 pedidos avaliados, para a comparação ser justa.
-- Ajuda a separar problema de produto de problema de entrega.
-- =============================================================
WITH nota_por_pedido AS (
    SELECT order_id, AVG(review_score) AS nota
    FROM avaliacoes
    GROUP BY order_id
),
pedido_categoria AS (
    -- uma linha por pedido e categoria (evita contar o mesmo pedido duas vezes)
    SELECT DISTINCT
        i.order_id,
        COALESCE(pr.product_category_name, 'sem_categoria') AS categoria
    FROM itens_pedido i
    LEFT JOIN produtos pr ON pr.product_id = i.product_id
)
SELECT
    pc.categoria,
    COUNT(*)                                                     AS pedidos_avaliados,
    ROUND(AVG(n.nota), 2)                                        AS nota_media,
    ROUND(100.0 * AVG(CASE WHEN n.nota <= 2 THEN 1 ELSE 0 END), 1) AS notas_ruins_pct,
    ROUND(100.0 * AVG(CASE WHEN date(p.order_delivered_customer_date)
                               > date(p.order_estimated_delivery_date)
                           THEN 1 ELSE 0 END), 1)               AS taxa_atraso_pct
FROM pedido_categoria pc
JOIN pedidos p          ON p.order_id = pc.order_id
JOIN nota_por_pedido n  ON n.order_id = pc.order_id
WHERE p.order_status = 'delivered'
  AND p.order_delivered_customer_date IS NOT NULL
GROUP BY pc.categoria
HAVING COUNT(*) >= 500
ORDER BY nota_media ASC
LIMIT 10;
