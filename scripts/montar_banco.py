"""
Monta o banco SQLite (olist.db) a partir dos CSVs da Olist.

Como usar:
    1. Coloque os arquivos CSV da Olist na pasta dados/
    2. Rode:  python scripts/montar_banco.py

Usa só a biblioteca padrão do Python (não precisa instalar nada).
"""
import csv
import sqlite3
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
PASTA_DADOS = RAIZ / "dados"
BANCO = RAIZ / "olist.db"
SQL_TABELAS = RAIZ / "sql" / "00_criar_tabelas.sql"

# tabela no banco -> arquivo CSV
ARQUIVOS = {
    "clientes": "olist_customers_dataset.csv",
    "vendedores": "olist_sellers_dataset.csv",
    "produtos": "olist_products_dataset.csv",
    "categorias_traducao": "product_category_name_translation.csv",
    "pedidos": "olist_orders_dataset.csv",
    "itens_pedido": "olist_order_items_dataset.csv",
    "pagamentos": "olist_order_payments_dataset.csv",
    "avaliacoes": "olist_order_reviews_dataset.csv",
}


def vazio_para_nulo(valor):
    """Campos vazios no CSV viram NULL no banco."""
    return None if valor == "" else valor


def main():
    con = sqlite3.connect(BANCO)
    con.executescript(SQL_TABELAS.read_text(encoding="utf-8"))

    for tabela, arquivo in ARQUIVOS.items():
        caminho = PASTA_DADOS / arquivo
        if not caminho.exists():
            raise SystemExit(f"Arquivo não encontrado: {caminho}")
        # utf-8-sig remove o BOM que alguns arquivos têm no início
        with open(caminho, encoding="utf-8-sig", newline="") as f:
            leitor = csv.reader(f)
            colunas = next(leitor)
            marcadores = ", ".join("?" for _ in colunas)
            linhas = ([vazio_para_nulo(v) for v in linha] for linha in leitor)
            con.executemany(
                f"INSERT INTO {tabela} ({', '.join(colunas)}) VALUES ({marcadores})",
                linhas,
            )
        total = con.execute(f"SELECT COUNT(*) FROM {tabela}").fetchone()[0]
        print(f"{tabela:<22} {total:>8,} linhas")

    con.commit()
    con.close()
    print(f"\nBanco criado em: {BANCO}")


if __name__ == "__main__":
    main()
