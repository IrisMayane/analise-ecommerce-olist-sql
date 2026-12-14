-- =============================================================
-- 00 - Criação das tabelas
-- Base: Brazilian E-Commerce Public Dataset by Olist (2016-2018)
-- Banco: SQLite
-- =============================================================
-- Cada tabela corresponde a um arquivo CSV da base da Olist.
-- A tabela de geolocalização não foi usada neste projeto.

DROP TABLE IF EXISTS clientes;
CREATE TABLE clientes (
    customer_id              TEXT PRIMARY KEY,  -- id do cliente naquele pedido
    customer_unique_id       TEXT NOT NULL,     -- id único da pessoa (identifica recompra)
    customer_zip_code_prefix TEXT,
    customer_city            TEXT,
    customer_state           TEXT
);

DROP TABLE IF EXISTS vendedores;
CREATE TABLE vendedores (
    seller_id              TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city            TEXT,
    seller_state           TEXT
);

DROP TABLE IF EXISTS produtos;
CREATE TABLE produtos (
    product_id                 TEXT PRIMARY KEY,
    product_category_name      TEXT,
    product_name_lenght        INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty         INTEGER,
    product_weight_g           INTEGER,
    product_length_cm          INTEGER,
    product_height_cm          INTEGER,
    product_width_cm           INTEGER
);

DROP TABLE IF EXISTS categorias_traducao;
CREATE TABLE categorias_traducao (
    product_category_name         TEXT PRIMARY KEY,
    product_category_name_english TEXT
);

DROP TABLE IF EXISTS pedidos;
CREATE TABLE pedidos (
    order_id                      TEXT PRIMARY KEY,
    customer_id                   TEXT NOT NULL REFERENCES clientes(customer_id),
    order_status                  TEXT,
    order_purchase_timestamp      TEXT,  -- data e hora da compra
    order_approved_at             TEXT,
    order_delivered_carrier_date  TEXT,
    order_delivered_customer_date TEXT,  -- data real da entrega
    order_estimated_delivery_date TEXT   -- data prometida ao cliente
);

DROP TABLE IF EXISTS itens_pedido;
CREATE TABLE itens_pedido (
    order_id            TEXT NOT NULL REFERENCES pedidos(order_id),
    order_item_id       INTEGER NOT NULL,   -- número do item dentro do pedido
    product_id          TEXT REFERENCES produtos(product_id),
    seller_id           TEXT REFERENCES vendedores(seller_id),
    shipping_limit_date TEXT,
    price               REAL,
    freight_value       REAL,
    PRIMARY KEY (order_id, order_item_id)
);

DROP TABLE IF EXISTS pagamentos;
CREATE TABLE pagamentos (
    order_id             TEXT NOT NULL REFERENCES pedidos(order_id),
    payment_sequential   INTEGER,
    payment_type         TEXT,
    payment_installments INTEGER,
    payment_value        REAL
);

DROP TABLE IF EXISTS avaliacoes;
CREATE TABLE avaliacoes (
    review_id               TEXT,  -- não é único na base original
    order_id                TEXT REFERENCES pedidos(order_id),
    review_score            INTEGER,  -- nota de 1 a 5
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    TEXT,
    review_answer_timestamp TEXT
);

-- Índices para deixar as junções mais rápidas
CREATE INDEX idx_pedidos_cliente   ON pedidos(customer_id);
CREATE INDEX idx_itens_produto     ON itens_pedido(product_id);
CREATE INDEX idx_itens_vendedor    ON itens_pedido(seller_id);
CREATE INDEX idx_pagamentos_pedido ON pagamentos(order_id);
CREATE INDEX idx_avaliacoes_pedido ON avaliacoes(order_id);
