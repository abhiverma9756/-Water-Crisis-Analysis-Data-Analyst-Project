# Power BI Dashboard — Design Specification
## Water Crisis Analysis Dashboard

> **Note on deliverable format:** This environment cannot run Power BI Desktop (a
> licensed Windows application), so a `.pbix` binary cannot be generated here. What
> follows is a complete, build-ready design spec — every visual, field mapping, DAX
> measure, and layout decision — so the dashboard can be built in Power BI Desktop in
> well under an hour by connecting to `data/water_crisis_dataset_cleaned.csv` (or the
> `water_crisis.db` SQLite database via the SQLite connector). This is the same
> approach a data analyst uses to hand off dashboard specs to a BI developer.

---

## 1. Data Model

Single source table `water_data` (from `water_crisis_dataset_cleaned.csv`), plus one
supporting date table.

**Suggested DAX measures** (create in a dedicated "Measures" table):

```dax
Avg Water Stress = AVERAGE(water_data[Water_Stress_Index])
Avg Water Availability = AVERAGE(water_data[Water_Availability_L_per_person])
Avg Clean Water Access % = AVERAGE(water_data[Clean_Water_Access_Percentage])
Avg Groundwater Level = AVERAGE(water_data[Groundwater_Level])
Total Countries = DISTINCTCOUNT(water_data[Country])
High Risk Countries = CALCULATE(DISTINCTCOUNT(water_data[Country]), water_data[Water_Scarcity_Level] IN {"High","Extreme"})
Population at Risk = CALCULATE(SUM(water_data[Population]), water_data[Water_Scarcity_Level] IN {"High","Extreme"})
Avg Agricultural Use = AVERAGE(water_data[Agricultural_Water_Use])
Avg Industrial Use = AVERAGE(water_data[Industrial_Water_Use])
Avg Domestic Use = AVERAGE(water_data[Domestic_Water_Use])
YoY Water Stress Change =
    VAR CurrYear = [Avg Water Stress]
    VAR PrevYear = CALCULATE([Avg Water Stress], SAMEPERIODLASTYEAR('Date'[Date]))
    RETURN DIVIDE(CurrYear - PrevYear, PrevYear)
```

---

## 2. Report Pages

### Page 1 — Overview
| Visual | Type | Fields |
|---|---|---|
| Total Countries | Card | `[Total Countries]` |
| Avg Water Stress | Card | `[Avg Water Stress]` |
| Avg Water Availability | Card | `[Avg Water Availability]` |
| Clean Water Access % | Card | `[Avg Clean Water Access %]` |
| Avg Groundwater Level | Card | `[Avg Groundwater Level]` |
| World map — stress by country | Filled/Shape map | Location: `Country`, Color saturation: `Water_Stress_Index` |
| Water stress trend | Line chart | X: `Year`, Y: `[Avg Water Stress]` |
| Scarcity level split | Donut chart | Legend: `Water_Scarcity_Level`, Values: count of `Country` |

### Page 2 — Water Stress Analysis
| Visual | Type | Fields |
|---|---|---|
| Water stress by country | Bar chart (top N=20) | Axis: `Country`, Value: `Water_Stress_Index`, sorted desc |
| Water stress by region | Column chart | Axis: `Region`, Value: `[Avg Water Stress]` |
| High-risk countries table | Table | `Country`, `Region`, `Water_Stress_Index`, `Water_Scarcity_Level` — filtered to High/Extreme |
| Water scarcity distribution | Stacked bar | Axis: `Region`, Legend: `Water_Scarcity_Level`, Value: count |

### Page 3 — Water Consumption
| Visual | Type | Fields |
|---|---|---|
| Consumption by sector | Stacked column | Axis: `Year`, Values: `Agricultural_Water_Use`, `Industrial_Water_Use`, `Domestic_Water_Use` (averaged) |
| Sector split (current year) | Pie chart | Values: sector averages, filtered to latest year |
| Consumption trend | Line chart | X: `Year`, Y: average `Water_Consumption_L_per_person`, Legend: `Region` |
| Top consumers table | Table | `Country`, `Water_Consumption_L_per_person`, ranked desc |

### Page 4 — Environmental Factors
| Visual | Type | Fields |
|---|---|---|
| Rainfall trend | Line chart | X: `Year`, Y: average `Rainfall_mm`, small multiples by `Region` |
| Drought index heatmap | Matrix / heat table | Rows: `Country`, Columns: `Year`, Values: `Drought_Index` (conditional formatting) |
| Groundwater level trend | Area chart | X: `Year`, Y: average `Groundwater_Level`, Legend: `Region` |
| Reservoir level by region | Column chart | Axis: `Region`, Value: average `Reservoir_Level` |

### Page 5 — Water Quality
| Visual | Type | Fields |
|---|---|---|
| Water Quality Index distribution | Histogram | `Water_Quality_Index` |
| Clean water access by region | Bar chart | Axis: `Region`, Value: `[Avg Clean Water Access %]` |
| Quality vs Access scatter | Scatter chart | X: `Water_Quality_Index`, Y: `Clean_Water_Access_Percentage`, size: `Population`, color: `Region` |
| Poor-quality regions table | Table | `Country`, `Region`, `Water_Quality_Index` — filtered <50 |

---

## 3. Interactive Filters (Slicers panel, applied to every page)

- **Country** — dropdown slicer, `water_data[Country]`
- **Region** — dropdown slicer, `water_data[Region]`
- **Year** — slider/range slicer, `water_data[Year]`
- **Water Scarcity Level** — button slicer (Low/Moderate/High/Extreme)

Place slicers in a persistent left-hand panel (sync slicers across all 5 pages via
*Format > Edit Interactions* / the *Sync Slicers* pane).

---

## 4. Visual Design Guidelines

- **Color palette:** blue-to-red diverging scale for stress/risk (`#2ca25f` low →
  `#fed976` moderate → `#fd8d3c` high → `#e31a1c` extreme), consistent across all
  pages and matching the Python chart palette for brand consistency.
- **Typography:** Segoe UI (Power BI default), 24pt page titles, 11pt body.
- **KPI cards:** include sparkline trend where space allows (`Year` on the sparkline axis).
- **Tooltips:** enable report-page tooltips showing a mini country profile (stress,
  availability, access) on hover over map/bar visuals.
- **Accessibility:** all charts use both color AND labels/patterns to distinguish
  categories (not color alone), per WCAG guidance.

---

## 5. Build Steps (for the person building this in Power BI Desktop)

1. `Get Data` → Text/CSV → `data/water_crisis_dataset_cleaned.csv` (or SQLite → `data/water_crisis.db`).
2. Create the `Date` table (`Year` → full date table) for time-intelligence DAX (YoY, etc.).
3. Add the measures listed in Section 1 to a dedicated Measures table.
4. Build the 5 pages per the tables above.
5. Add the 4 slicers, sync across pages.
6. Publish to Power BI Service; schedule refresh against the CSV/DB if the data is updated.
