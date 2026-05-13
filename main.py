

import os
import pandas as pd
import matplotlib
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
from sqlalchemy import create_engine, text

DB_USER     = os.getenv("DB_USER",     "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "3822213")
DB_HOST     = os.getenv("DB_HOST",     "localhost")
DB_PORT     = os.getenv("DB_PORT",     "5432")
DB_NAME     = os.getenv("DB_NAME",     "shop_analytics")

DATABASE_URL = (
    f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}"
    f"@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)

# ─────────────────────────────────────────────
# 1. Подключение и выгрузка данных
# ─────────────────────────────────────────────
engine = create_engine(DATABASE_URL)

query = text("""
    SELECT
        s.sale_date::date  AS sale_date,
        s.total_amount
    FROM sales s
    ORDER BY s.sale_date;
""")

with engine.connect() as conn:
    df = pd.read_sql(query, conn, parse_dates=["sale_date"])

print(f"Загружено строк: {len(df)}")
print(df.head())

# ─────────────────────────────────────────────
# 2. Аналитика временных рядов (Часть 4)
# ─────────────────────────────────────────────

# Устанавливаем дату как индекс
df.set_index("sale_date", inplace=True)

# Метрика 1: Ежедневная выручка
daily_revenue = df["total_amount"].resample("D").sum()
daily_revenue.name = "daily_revenue"

# Метрика 2: Накопительный итог
cumulative_revenue = daily_revenue.cumsum()
cumulative_revenue.name = "cumulative_revenue"

# Метрика 3: Скользящее среднее за 7 дней
rolling_mean = daily_revenue.rolling(7, min_periods=1).mean()
rolling_mean.name = "rolling_mean_7d"

# Сводный датафрейм
ts = pd.DataFrame({
    "daily_revenue":      daily_revenue,
    "cumulative_revenue": cumulative_revenue,
    "rolling_mean_7d":    rolling_mean,
})

print("\nПервые строки временного ряда:")
print(ts.head(10))

# ─────────────────────────────────────────────
# 3. Dashboard — Matplotlib (Часть 5)
# ─────────────────────────────────────────────

matplotlib.rcParams.update({
    "font.family": "DejaVu Sans",
    "axes.spines.top":   False,
    "axes.spines.right": False,
})

fig, (ax1, ax2) = plt.subplots(
    nrows=2, ncols=1,
    figsize=(14, 10),
    constrained_layout=True,
)

fig.suptitle("Shop Analytics — Dashboard 2023–2024", fontsize=16, fontweight="bold")

# ── Верхний график: столбчатая + тренд ──────────────────────
ax1.bar(
    ts.index, ts["daily_revenue"],
    color="#4C9BE8", alpha=0.6, width=1.0,
    label="Ежедневная выручка",
)
ax1.plot(
    ts.index, ts["rolling_mean_7d"],
    color="#E84C4C", linewidth=2,
    label="Скользящее среднее (7 дн.)",
)
ax1.set_title("Ежедневная выручка и скользящий тренд", fontsize=13)
ax1.set_xlabel("Дата")
ax1.set_ylabel("Выручка (₸)")
ax1.yaxis.set_major_formatter(
    mticker.FuncFormatter(lambda x, _: f"{x/1_000_000:.1f}M")
)
ax1.legend(loc="upper left")
ax1.grid(axis="y", linestyle="--", alpha=0.4)

# ── Нижний график: накопительный итог с заливкой ────────────
ax2.plot(
    ts.index, ts["cumulative_revenue"],
    color="#2ECC71", linewidth=2.5,
    label="Накопительная выручка",
)
ax2.fill_between(
    ts.index, ts["cumulative_revenue"],
    alpha=0.25, color="#2ECC71",
)
ax2.set_title("Накопительная выручка за период", fontsize=13)
ax2.set_xlabel("Дата")
ax2.set_ylabel("Накопительная выручка (₸)")
ax2.yaxis.set_major_formatter(
    mticker.FuncFormatter(lambda x, _: f"{x/1_000_000:.0f}M")
)
ax2.legend(loc="upper left")
ax2.grid(axis="y", linestyle="--", alpha=0.4)

# Сохранение и показ
output_path = "dashboard.png"
fig.savefig(output_path, dpi=150, bbox_inches="tight")
print(f"\nDashboard сохранён: {output_path}")
plt.show()
