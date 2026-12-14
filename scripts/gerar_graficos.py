"""
Gera os gráficos do README a partir dos CSVs da pasta resultados/.

Como usar (depois de rodar as consultas):
    pip install matplotlib
    python scripts/gerar_graficos.py
"""
import csv
from pathlib import Path

import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter

RAIZ = Path(__file__).resolve().parent.parent
RESULTADOS = RAIZ / "resultados"
IMAGENS = RAIZ / "imagens"

AZUL = "#2563eb"
CINZA = "#9ca3af"
VERMELHO = "#dc2626"
TEXTO = "#1f2937"

plt.rcParams.update({
    "font.size": 11,
    "axes.edgecolor": "#d1d5db",
    "axes.labelcolor": TEXTO,
    "xtick.color": TEXTO,
    "ytick.color": TEXTO,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.titleweight": "bold",
    "axes.titlesize": 13,
    "axes.titlelocation": "left",
})


def ler(nome):
    with open(RESULTADOS / f"{nome}.csv", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def salvar(fig, nome):
    fig.tight_layout()
    fig.savefig(IMAGENS / nome, dpi=150)
    plt.close(fig)


def grafico_faturamento_mensal():
    dados = ler("02_faturamento_mensal")
    meses = [d["mes"] for d in dados]
    valores = [float(d["faturamento"]) / 1000 for d in dados]
    fig, ax = plt.subplots(figsize=(10, 4.5))
    ax.plot(meses, valores, color=AZUL, linewidth=2.5, marker="o", markersize=4)
    pico = meses.index("2017-11")
    ax.annotate("Black Friday\n(nov/2017)", xy=(pico, valores[pico]),
                xytext=(pico - 4, valores[pico] - 60), color=TEXTO,
                arrowprops=dict(arrowstyle="->", color=CINZA))
    ax.set_title("Faturamento mensal (pedidos entregues, sem frete)")
    ax.set_ylabel("R$ mil")
    ax.yaxis.set_major_formatter(FuncFormatter(lambda v, _: f"{v:,.0f}".replace(",", ".")))
    ax.set_xticks(range(len(meses)))
    ax.set_xticklabels(meses, rotation=45, ha="right")
    ax.grid(axis="y", color="#e5e7eb")
    salvar(fig, "faturamento_mensal.png")


def grafico_atraso_vs_nota():
    dados = ler("06_atraso_vs_avaliacao")
    faixas = ["No prazo", "1 a 3 dias", "4 a 7 dias", "8 a 14 dias", "Mais de 14 dias"]
    notas = [float(d["nota_media"]) for d in dados]
    cores = [AZUL] + [VERMELHO] * 4
    fig, ax = plt.subplots(figsize=(9, 4.5))
    barras = ax.bar(faixas, notas, color=cores, width=0.6)
    for barra, nota in zip(barras, notas):
        ax.text(barra.get_x() + barra.get_width() / 2, nota + 0.08,
                f"{nota:.2f}".replace(".", ","), ha="center", color=TEXTO, fontweight="bold")
    ax.set_title("Nota média do cliente (1 a 5) por tempo de atraso na entrega")
    ax.set_ylim(0, 5)
    ax.set_yticks([1, 2, 3, 4, 5])
    ax.grid(axis="y", color="#e5e7eb")
    ax.set_axisbelow(True)
    salvar(fig, "atraso_vs_nota.png")


def grafico_atraso_por_estado():
    dados = ler("05_prazo_e_atraso_por_estado")
    dados.sort(key=lambda d: float(d["taxa_atraso_pct"]))
    estados = [d["estado"] for d in dados]
    taxas = [float(d["taxa_atraso_pct"]) for d in dados]
    # média geral ponderada pelo número de pedidos de cada estado
    total = sum(int(d["pedidos_entregues"]) for d in dados)
    media = sum(float(d["taxa_atraso_pct"]) * int(d["pedidos_entregues"]) for d in dados) / total
    cores = [VERMELHO if t > media else CINZA for t in taxas]
    fig, ax = plt.subplots(figsize=(8, 7))
    ax.barh(estados, taxas, color=cores)
    ax.axvline(media, color=TEXTO, linestyle="--", linewidth=1)
    ax.text(media + 0.3, 0, f"média geral: {media:.1f}%".replace(".", ","), color=TEXTO, va="bottom")
    ax.set_title("% de pedidos entregues com atraso, por estado")
    ax.set_xticks(range(0, int(max(taxas)) + 5, 5))
    ax.xaxis.set_major_formatter(FuncFormatter(lambda v, _: f"{v:.0f}%"))
    ax.grid(axis="x", color="#e5e7eb")
    ax.set_axisbelow(True)
    salvar(fig, "atraso_por_estado.png")


if __name__ == "__main__":
    IMAGENS.mkdir(exist_ok=True)
    grafico_faturamento_mensal()
    grafico_atraso_vs_nota()
    grafico_atraso_por_estado()
    print("Gráficos salvos em", IMAGENS)
