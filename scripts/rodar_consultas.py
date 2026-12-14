"""
Roda todas as consultas da pasta sql/ (de 01 em diante) no banco olist.db
e salva cada resultado em resultados/<nome_da_consulta>.csv.

Como usar (depois de montar o banco):
    python scripts/rodar_consultas.py
"""
import csv
import sqlite3
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
BANCO = RAIZ / "olist.db"
PASTA_SQL = RAIZ / "sql"
PASTA_RESULTADOS = RAIZ / "resultados"


def main():
    if not BANCO.exists():
        raise SystemExit("Banco não encontrado. Rode antes: python scripts/montar_banco.py")
    PASTA_RESULTADOS.mkdir(exist_ok=True)
    con = sqlite3.connect(BANCO)

    for arquivo in sorted(PASTA_SQL.glob("*.sql")):
        if arquivo.name.startswith("00_"):
            continue  # criação das tabelas, não é consulta
        cursor = con.execute(arquivo.read_text(encoding="utf-8"))
        colunas = [c[0] for c in cursor.description]
        linhas = cursor.fetchall()

        destino = PASTA_RESULTADOS / f"{arquivo.stem}.csv"
        with open(destino, "w", encoding="utf-8", newline="") as f:
            escritor = csv.writer(f)
            escritor.writerow(colunas)
            escritor.writerows(linhas)

        print(f"\n=== {arquivo.stem} ({len(linhas)} linhas)")
        print(" | ".join(colunas))
        for linha in linhas[:30]:
            print(" | ".join(str(v) for v in linha))

    con.close()


if __name__ == "__main__":
    main()
