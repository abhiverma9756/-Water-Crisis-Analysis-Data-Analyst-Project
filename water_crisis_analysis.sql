-- ============================================================
-- Water Crisis Analysis - SQL Query Library (22 queries)
-- Database: water_crisis.db | Table: water_data
-- Techniques: SELECT, WHERE, GROUP BY, HAVING, ORDER BY, CASE,
--             JOIN, Subqueries, CTEs, Window Functions,
--             RANK(), DENSE_RANK(), LAG()
-- ============================================================

-- ============================================================
-- Query: 01_highest_water_consumption_countries
-- ============================================================
-- Top 15 countries by average water consumption per person (all years)
SELECT Country, ROUND(AVG(Water_Consumption_L_per_person),1) AS avg_consumption
FROM water_data
GROUP BY Country
ORDER BY avg_consumption DESC
LIMIT 15;

-- ============================================================
-- Query: 02_lowest_water_availability_countries
-- ============================================================
-- Bottom 15 countries by average water availability per person
SELECT Country, ROUND(AVG(Water_Availability_L_per_person),1) AS avg_availability
FROM water_data
GROUP BY Country
ORDER BY avg_availability ASC
LIMIT 15;

-- ============================================================
-- Query: 03_avg_water_stress_by_region
-- ============================================================
-- Average water stress index by region, most recent year
SELECT Region, ROUND(AVG(Water_Stress_Index),1) AS avg_stress
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data)
GROUP BY Region
ORDER BY avg_stress DESC;

-- ============================================================
-- Query: 04_total_water_consumption_by_year
-- ============================================================
-- Total (population-weighted) water consumption trend by year
SELECT Year,
       ROUND(SUM(Water_Consumption_L_per_person * Population) * 365.0 / 1e12, 2) AS total_consumption_billion_m3_per_year
FROM water_data
GROUP BY Year
ORDER BY Year;

-- ============================================================
-- Query: 05_top10_drought_affected_regions
-- ============================================================
-- Top 10 country-year combinations with the most severe drought conditions
SELECT Country, Year, Drought_Index
FROM water_data
ORDER BY Drought_Index DESC
LIMIT 10;

-- ============================================================
-- Query: 06_countries_with_groundwater_decline
-- ============================================================
-- Countries where groundwater level dropped the most from first to latest year (CTE + window)
WITH bounds AS (
    SELECT Country,
           MIN(Year) AS min_year,
           MAX(Year) AS max_year
    FROM water_data
    GROUP BY Country
),
first_last AS (
    SELECT w.Country, w.Year, w.Groundwater_Level,
           b.min_year, b.max_year
    FROM water_data w
    JOIN bounds b ON w.Country = b.Country AND w.Year IN (b.min_year, b.max_year)
)
SELECT f1.Country,
       f1.Groundwater_Level AS start_level,
       f2.Groundwater_Level AS end_level,
       ROUND(f2.Groundwater_Level - f1.Groundwater_Level, 1) AS change,
       ROUND((f2.Groundwater_Level - f1.Groundwater_Level) / f1.Groundwater_Level * 100, 1) AS pct_change
FROM first_last f1
JOIN first_last f2 ON f1.Country = f2.Country AND f1.Year = f1.min_year AND f2.Year = f2.max_year
ORDER BY change ASC
LIMIT 15;

-- ============================================================
-- Query: 07_countries_clean_water_access_below_50
-- ============================================================
-- Countries with clean water access below 50% in the latest year
SELECT Country, Region, Clean_Water_Access_Percentage
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data)
  AND Clean_Water_Access_Percentage < 50
ORDER BY Clean_Water_Access_Percentage ASC;

-- ============================================================
-- Query: 08_yoy_water_availability_change
-- ============================================================
-- Year-over-year change in GLOBAL average water availability using LAG()
WITH yearly AS (
    SELECT Year, AVG(Water_Availability_L_per_person) AS avg_avail
    FROM water_data
    GROUP BY Year
)
SELECT Year,
       ROUND(avg_avail,1) AS avg_availability,
       ROUND(avg_avail - LAG(avg_avail) OVER (ORDER BY Year), 1) AS yoy_change,
       ROUND((avg_avail - LAG(avg_avail) OVER (ORDER BY Year)) / LAG(avg_avail) OVER (ORDER BY Year) * 100, 2) AS yoy_pct_change
FROM yearly
ORDER BY Year;

-- ============================================================
-- Query: 09_avg_water_consumption_by_sector
-- ============================================================
-- Average consumption by sector, most recent year
SELECT
    ROUND(AVG(Agricultural_Water_Use),1) AS avg_agricultural,
    ROUND(AVG(Industrial_Water_Use),1) AS avg_industrial,
    ROUND(AVG(Domestic_Water_Use),1) AS avg_domestic
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data);

-- ============================================================
-- Query: 10_countries_extreme_water_stress
-- ============================================================
-- Countries currently classified as Extreme water scarcity
SELECT Country, Region, Water_Stress_Index, Water_Scarcity_Level
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data)
  AND Water_Scarcity_Level = 'Extreme'
ORDER BY Water_Stress_Index DESC;

-- ============================================================
-- Query: 11_regional_ranking_window_function
-- ============================================================
-- Rank each country's water stress within its own region (latest year) using RANK()
SELECT Country, Region, Water_Stress_Index,
       RANK() OVER (PARTITION BY Region ORDER BY Water_Stress_Index DESC) AS regional_rank
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data)
ORDER BY Region, regional_rank
LIMIT 40;

-- ============================================================
-- Query: 12_running_water_consumption_total
-- ============================================================
-- Running (cumulative) total of global average water consumption over years
WITH yearly AS (
    SELECT Year, AVG(Water_Consumption_L_per_person) AS avg_consumption
    FROM water_data
    GROUP BY Year
)
SELECT Year, ROUND(avg_consumption,1) AS avg_consumption,
       ROUND(SUM(avg_consumption) OVER (ORDER BY Year),1) AS running_total
FROM yearly
ORDER BY Year;

-- ============================================================
-- Query: 13_dense_rank_countries_by_stress
-- ============================================================
-- DENSE_RANK() of countries globally by water stress index (latest year)
SELECT Country, Region, Water_Stress_Index,
       DENSE_RANK() OVER (ORDER BY Water_Stress_Index DESC) AS global_stress_rank
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data)
LIMIT 20;

-- ============================================================
-- Query: 14_yoy_lag_stress_by_country
-- ============================================================
-- Year-over-year water stress comparison for a specific country (Egypt) using LAG()
SELECT Country, Year, Water_Stress_Index,
       Water_Stress_Index - LAG(Water_Stress_Index) OVER (PARTITION BY Country ORDER BY Year) AS change_from_prev_year
FROM water_data
WHERE Country = 'Egypt'
ORDER BY Year;

-- ============================================================
-- Query: 15_regional_averages_groupby
-- ============================================================
-- Regional averages across all key indicators (latest year)
SELECT Region,
       ROUND(AVG(Water_Stress_Index),1) AS avg_stress,
       ROUND(AVG(Water_Availability_L_per_person),1) AS avg_availability,
       ROUND(AVG(Clean_Water_Access_Percentage),1) AS avg_access,
       ROUND(AVG(Groundwater_Level),1) AS avg_groundwater,
       COUNT(DISTINCT Country) AS num_countries
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data)
GROUP BY Region
ORDER BY avg_stress DESC;

-- ============================================================
-- Query: 16_case_conditional_risk_flag
-- ============================================================
-- Conditional analysis using CASE: flag countries by combined risk criteria
SELECT Country, Region,
       Water_Stress_Index, Groundwater_Level, Clean_Water_Access_Percentage,
       CASE
           WHEN Water_Stress_Index >= 80 AND Groundwater_Level < 30 THEN 'Severe - Stress & Groundwater Crisis'
           WHEN Water_Stress_Index >= 80 THEN 'Severe - High Stress'
           WHEN Clean_Water_Access_Percentage < 50 THEN 'Access Crisis'
           WHEN Water_Stress_Index >= 60 THEN 'Elevated Risk'
           ELSE 'Stable'
       END AS risk_flag
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data)
ORDER BY Water_Stress_Index DESC
LIMIT 25;

-- ============================================================
-- Query: 17_having_high_avg_stress_countries
-- ============================================================
-- Countries whose AVERAGE water stress across all years exceeds 75 (HAVING clause)
SELECT Country, ROUND(AVG(Water_Stress_Index),1) AS avg_stress_all_years
FROM water_data
GROUP BY Country
HAVING AVG(Water_Stress_Index) > 75
ORDER BY avg_stress_all_years DESC;

-- ============================================================
-- Query: 18_join_country_region_summary
-- ============================================================
-- Self-contained JOIN: compare each country's latest stress to its region's average (subquery + JOIN)
SELECT w.Country, w.Region, w.Water_Stress_Index AS country_stress,
       r.region_avg_stress,
       ROUND(w.Water_Stress_Index - r.region_avg_stress, 1) AS diff_from_region_avg
FROM water_data w
JOIN (
    SELECT Region, AVG(Water_Stress_Index) AS region_avg_stress
    FROM water_data
    WHERE Year = (SELECT MAX(Year) FROM water_data)
    GROUP BY Region
) r ON w.Region = r.Region
WHERE w.Year = (SELECT MAX(Year) FROM water_data)
ORDER BY diff_from_region_avg DESC
LIMIT 20;

-- ============================================================
-- Query: 19_population_weighted_stress_subquery
-- ============================================================
-- Population living under High/Extreme water stress, by region (subquery)
SELECT Region,
       SUM(Population) AS population_high_extreme_stress
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data)
  AND Water_Scarcity_Level IN ('High', 'Extreme')
GROUP BY Region
ORDER BY population_high_extreme_stress DESC;

-- ============================================================
-- Query: 20_water_quality_vs_access_correlation_bucket
-- ============================================================
-- Bucketed analysis: average clean-water access grouped by water-quality tier (CASE + GROUP BY)
SELECT
    CASE
        WHEN Water_Quality_Index >= 75 THEN 'Good (75-100)'
        WHEN Water_Quality_Index >= 50 THEN 'Moderate (50-74)'
        WHEN Water_Quality_Index >= 25 THEN 'Poor (25-49)'
        ELSE 'Very Poor (<25)'
    END AS quality_tier,
    COUNT(*) AS num_records,
    ROUND(AVG(Clean_Water_Access_Percentage),1) AS avg_access
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data)
GROUP BY quality_tier
ORDER BY avg_access DESC;

-- ============================================================
-- Query: 21_top_countries_agri_water_use
-- ============================================================
-- Top 10 countries by agricultural water use share of total consumption
SELECT Country, Region,
       ROUND(Agricultural_Water_Use * 100.0 / NULLIF(Water_Consumption_L_per_person,0), 1) AS agri_share_pct
FROM water_data
WHERE Year = (SELECT MAX(Year) FROM water_data)
ORDER BY agri_share_pct DESC
LIMIT 10;

-- ============================================================
-- Query: 22_multi_year_trend_south_asia
-- ============================================================
-- Multi-year trend of key indicators for South Asia region (GROUP BY Year + Region filter)
SELECT Year,
       ROUND(AVG(Water_Stress_Index),1) AS avg_stress,
       ROUND(AVG(Rainfall_mm),1) AS avg_rainfall,
       ROUND(AVG(Groundwater_Level),1) AS avg_groundwater
FROM water_data
WHERE Region = 'South Asia'
GROUP BY Year
ORDER BY Year;

