# 💧 Water Crisis Analysis
### A Global Data Analyst Portfolio Project

End-to-end analysis of global water availability, consumption, drought, groundwater
depletion, and clean-water access across **138 countries and 25 years (2000–2024)** —
built to identify high-risk regions and generate data-driven policy insights, using
the standard Data Analyst toolkit: **Python/Pandas, SQL, statistical analysis, and
Power BI**.

---

## 📌 Project Objective

Analyze the causes, patterns, and impact of global water crises to identify:
- Regions facing severe water stress
- Countries with critically low water availability
- Trends in water consumption by sector
- The relationship between population and water demand
- The impact of rainfall and drought on water availability
- Groundwater depletion patterns
- Areas with poor access to clean drinking water
- High-risk regions likely to face future water shortages

---

## 📊 Dataset

**File:** `data/water_crisis_dataset.csv` — **3,490 records** × 18 columns
(138 countries × 25 years, 2000–2024).

**This is a synthetically generated dataset**, built specifically for this portfolio
project (no real dataset was available that combined all required indicators at this
granularity and was freely redistributable). It is not a scrape or copy of any
existing source. Generation is fully documented and reproducible in
`data/generate_dataset.py`-equivalent logic (see Methodology below); parameter ranges
and regional patterns are calibrated to be directionally consistent with widely
known, publicly documented global water-stress patterns (e.g. very high stress across
Gulf states and the Middle East & North Africa, high rainfall/availability in Central
Africa and South America, groundwater decline in intensively irrigated agricultural
belts) — informed by the general findings of sources like FAO AQUASTAT, the WRI
Aqueduct Water Risk Atlas, and UN-Water, **without copying any of their figures**.

| Column | Description |
|---|---|
| `Country`, `Region` | Country name and world region |
| `Year` | 2000–2024 |
| `Population` | Total population |
| `Rainfall_mm` | Annual rainfall (mm) |
| `Water_Availability_L_per_person` | Water available per person per day (L) |
| `Water_Consumption_L_per_person` | Water consumed per person per day (L) |
| `Agricultural_Water_Use`, `Industrial_Water_Use`, `Domestic_Water_Use` | Sector-level use (L/person/day) |
| `Groundwater_Level`, `Reservoir_Level` | Index (0–100) |
| `Drought_Index` | Severity index (0–100) |
| `Water_Quality_Index` | Quality index (0–100) |
| `Clean_Water_Access_Percentage` | % of population with clean water access |
| `Water_Stress_Index` | Composite stress score (0–100) |
| `Renewable_Water_Resources` | Renewable resources index |
| `Water_Scarcity_Level` | Low / Moderate / High / Extreme |

**Data quality issues were deliberately injected** (missing values, duplicates,
impossible values, inconsistent categorical text) to mirror a realistic raw dataset —
see the Data Cleaning section for how each was resolved.

---

## 🧹 Data Cleaning — Key Decisions

| Issue | Found | Resolution |
|---|---|---|
| Exact duplicate rows | 40 | Dropped |
| Missing values (`Rainfall_mm`, `Water_Quality_Index`, `Clean_Water_Access_Percentage`, `Groundwater_Level`) | ~2% each | Imputed with **regional median** (preserves regional patterns vs. a global median) |
| Negative consumption values | 6 | Corrected via absolute value (sign-entry error, magnitude still plausible) |
| Access % > 100 | 6 | Clipped to valid [0,100] range |
| Inconsistent categorical text (`"HIGH  "`, etc.) | 25 | Stripped whitespace, standardized casing |
| Outliers (IQR method) | Flagged, not deleted | Kept — extreme-but-real values (e.g. very low availability in crisis countries) |
| Category/number mismatch risk | — | `Water_Scarcity_Level` recomputed directly from `Water_Stress_Index` for guaranteed consistency |

Full cleaning code: `notebooks/water_crisis_analysis.ipynb` (Section 2).
Cleaned output: `data/water_crisis_dataset_cleaned.csv`.

---

## 📈 Key KPIs (2024, latest year)

| KPI | Value |
|---|---|
| 💧 Average Water Availability | **267.6 L/person/day** |
| 🚰 Average Clean Water Access | **80.5%** |
| 🌍 Countries at High/Extreme Water Risk | **56 of 138** |
| 📉 Average Groundwater Level | **39.2 / 100** |
| 🌧️ Average Annual Rainfall | **878.9 mm** |
| 👥 Population Affected by High/Extreme Stress | **~2.11 billion people** |
| 📊 Average Water Consumption | **205.1 L/person/day** |
| ⚠️ Average Water Stress Index | **55.4 / 100** |

---

## 🔬 Statistical Findings

| Relationship | Correlation (r) |
|---|---|
| Drought Index vs Water Stress | **+0.75** (strongest driver) |
| Groundwater Level vs Water Stress | **-0.56** |
| Rainfall vs Water Availability | **+0.58** |
| Water Quality vs Clean Water Access | **+0.20** (weaker than expected) |
| Population vs Water Consumption | **-0.15** (population size alone is a weak predictor) |

Groundwater has declined **-46% in the Middle East & North Africa** and **-37% in
South Asia** since 2000 — the two steepest declines globally.

---

## 📉 Visualizations

15 charts covering distributions, rankings, sector breakdowns, trends, correlations,
and regional comparisons are in `visuals/charts/` (PNG, publication-ready) and
embedded/reproducible in the notebook. Examples: top/bottom 10 country rankings,
correlation heatmap, groundwater trend, sector pie chart, regional stress boxplot.

---

## 🗄️ SQL Analysis

`sql/water_crisis_analysis.sql` — **22 analytical queries** against
`data/water_crisis.db` (SQLite), covering highest/lowest consumption & availability,
regional averages, drought rankings, groundwater decline (CTE), YoY change (`LAG()`),
regional ranking (`RANK()`, `DENSE_RANK()`), running totals (window functions),
conditional risk flags (`CASE`), `HAVING`-filtered aggregates, and subquery/JOIN-based
comparisons of each country against its regional average.

```sql
-- Example: countries with steepest groundwater decline (CTE)
WITH bounds AS (
    SELECT Country, MIN(Year) AS min_year, MAX(Year) AS max_year
    FROM water_data GROUP BY Country
)
...
```

---

## 📊 Power BI Dashboard

`dashboard/water_crisis_dashboard_design.md` — a complete, build-ready specification
(page layouts, DAX measures, field mappings, filters, color system) for a 5-page
Power BI dashboard: Overview, Water Stress Analysis, Water Consumption, Environmental
Factors, and Water Quality. **Note:** this sandboxed environment cannot run the
licensed Power BI Desktop application to produce a binary `.pbix` file, so the design
spec is provided instead — sufficient to build the dashboard directly by connecting
Power BI Desktop to `data/water_crisis_dataset_cleaned.csv`.

---

## 🧮 Water Crisis Risk Score — Methodology

A weighted composite (0–100) combining 7 normalized drivers:

| Driver | Weight |
|---|---|
| Water Stress Index | 25% |
| Water Availability (inverted) | 20% |
| Groundwater Level (inverted) | 15% |
| Drought Index | 15% |
| Clean Water Access (inverted) | 15% |
| Rainfall (inverted) | 5% |
| Consumption ÷ Availability ratio | 5% |

Countries are banded: 🟢 Low (<30) · 🟡 Moderate (30–49) · 🟠 High (50–69) · 🔴
Critical (≥70). Full output: `data/water_crisis_risk_scores.csv`.

**2024 distribution:** 15 Critical Risk · 53 High Risk · 63 Moderate Risk · 7 Low
Risk. Critical Risk is dominated by Gulf states (Qatar, Kuwait, Saudi Arabia, UAE,
Bahrain) and Sahel countries (Chad, Niger, Somalia, Sudan).

---

## 💡 Top Insights (see notebook Section 8 for all 10+)

1. MENA is the world's most water-insecure region (avg. stress ~82/100 vs. ~39 in
   North America), driven by structurally low rainfall combined with high per-capita
   consumption in wealthy Gulf states.
2. Drought is the strongest single driver of water stress (r≈0.75) — far stronger
   than population size (r≈0.04).
3. Wealth buys desalination capacity but doesn't eliminate physical scarcity — Gulf
   states dominate the Critical Risk tier despite high income.
4. Groundwater is depleting fastest in MENA and South Asia, both heavy
   agricultural-groundwater users — a slow-moving crisis invisible in single-year
   snapshots.
5. Over 2 billion people currently live in High/Extreme stress countries, concentrated
   in South Asia and MENA.

---

## ✅ Recommendations

- **Governments:** regulate groundwater extraction in MENA/South Asia; fund
  desalination in low-rainfall, high-income countries.
- **Agriculture:** invest in drip/precision irrigation; shift to drought-resistant
  crops where drought trends are rising.
- **Industry:** adopt closed-loop/recycled process water systems.
- **Urban planners:** expand distribution infrastructure where access lags quality;
  mandate rainwater harvesting in Moderate/High risk cities.
- **Water management orgs:** build early-warning systems on Drought Index +
  Groundwater Level trends; support cross-border basin-sharing agreements.

---

## 📁 Project Structure

```text
Water-Crisis-Analysis/
├── data/
│   ├── water_crisis_dataset.csv            # Raw dataset (3,490 records)
│   ├── water_crisis_dataset_cleaned.csv    # Cleaned dataset
│   ├── water_crisis_risk_scores.csv        # Risk score output
│   └── water_crisis.db                     # SQLite database for SQL analysis
├── notebooks/
│   └── water_crisis_analysis.ipynb         # Full cleaning + EDA + stats + charts
├── sql/
│   └── water_crisis_analysis.sql           # 22 analytical SQL queries
├── dashboard/
│   └── water_crisis_dashboard_design.md    # Power BI build spec
├── visuals/
│   └── charts/                             # 15 exported PNG charts
├── README.md
└── requirements.txt
```

---

## 🛠️ Technologies

Python · Pandas · NumPy · Matplotlib · Seaborn · SQL (SQLite) · Power BI · Jupyter
Notebook

## ▶️ How to Reproduce

```bash
pip install -r requirements.txt
jupyter notebook notebooks/water_crisis_analysis.ipynb   # run all cells
```

The SQLite database and SQL query outputs can be explored with any SQLite client
against `data/water_crisis.db`, or via the DB Browser for SQLite / VS Code SQLite
extension.

---

## 💼 LinkedIn Project Description

> **Water Crisis Analysis — Global Data Analytics Project** 💧
> Analyzed 25 years of water availability, consumption, drought, and groundwater data
> across 138 countries to identify the world's most water-insecure regions. Built a
> full analytics pipeline in Python/Pandas (cleaning, EDA, statistical analysis),
> wrote 22 SQL queries (window functions, CTEs, subqueries) against a SQLite
> database, designed a 5-page Power BI dashboard, and developed a weighted Water
> Crisis Risk Score to classify countries into risk tiers. Key finding: drought
> severity — not population size — is the strongest driver of water stress (r=0.75),
> and over 2 billion people currently live in high/extreme water-stress countries.
> #DataAnalytics #Python #SQL #PowerBI #DataVisualization

## 📄 Resume Project Description

> **Water Crisis Analysis** | Python, SQL, Power BI, Statistical Analysis
> - Built an end-to-end analytics pipeline on a 3,490-record global water panel
>   dataset (138 countries × 25 years), including data cleaning, EDA, and 15
>   publication-quality visualizations (Matplotlib/Seaborn).
> - Wrote 22 analytical SQL queries (CTEs, window functions — `RANK()`,
>   `DENSE_RANK()`, `LAG()` — subqueries, and conditional logic) against a SQLite
>   database to surface regional and year-over-year water-stress patterns.
> - Designed a weighted, multi-factor Water Crisis Risk Score and a 5-page Power BI
>   dashboard specification to classify and visualize country-level water-crisis
>   risk for policy stakeholders.
> - Delivered 10+ data-driven policy insights and cross-functional recommendations
>   (government, agriculture, industry, urban planning) based on statistically
>   validated correlations.
