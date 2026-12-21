-- =====================================================================
-- Saudi Real Estate Price Analysis (2020-2024): SQL queries
-- Engine: SQLite
--
-- Table: sales   (one row per real estate transaction, ~1.4M rows)
-- Columns used:
--   region       : Saudi region name
--   year         : deal year (derived from deal_date)
--   area         : property area in m2
--   price_per_m2 : price per square meter (SAR)
--   is_suspect   : 1 = flagged as suspicious (kept in the table, but
--                  excluded from the analysis), 0 = normal record
--
-- The table is built in notebooks/04_sql.ipynb from
-- data/clean/sales_clean.csv. These queries recompute the key numbers
-- so they can be cross-checked against the pandas results.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Number of deals per region (2020-2024, suspicious records excluded)
-- Business question: where is the market most active?
-- ---------------------------------------------------------------------
SELECT region, COUNT(*) AS deals
FROM sales
WHERE is_suspect = 0
  AND year <= 2024
GROUP BY region
ORDER BY deals DESC;


-- ---------------------------------------------------------------------
-- 2. Deals and AVERAGE price per m2 by year
-- Note: the average jumps around (1,844 in 2020, 1,106 in 2021) because
-- extreme values pull it up. This is why the analysis uses the MEDIAN
-- (query 4) instead of the average.
-- ---------------------------------------------------------------------
SELECT year,
       COUNT(*) AS deals,
       ROUND(AVG(price_per_m2), 0) AS avg_price_m2
FROM sales
WHERE is_suspect = 0
  AND year <= 2024
GROUP BY year
ORDER BY year;


-- ---------------------------------------------------------------------
-- 3. Data quality checks
-- 3a. Rows with invalid area or price
-- ---------------------------------------------------------------------
SELECT year, COUNT(*) AS bad_rows
FROM sales
WHERE area <= 0
   OR price_per_m2 IS NULL
   OR price_per_m2 > 1e9
GROUP BY year;

-- 3b. Inspect the invalid rows (they are already flagged is_suspect = 1)
SELECT year, area, is_suspect
FROM sales
WHERE area <= 0;


-- ---------------------------------------------------------------------
-- 4. MEDIAN price per m2 by year
-- SQLite has no MEDIAN function, so it is computed with window
-- functions: rank the rows by price inside each year, then take the
-- middle row (or average the two middle rows when the count is even).
-- ---------------------------------------------------------------------
WITH ranked AS (
  SELECT year, price_per_m2,
         ROW_NUMBER() OVER (PARTITION BY year ORDER BY price_per_m2) AS rn,
         COUNT(*)     OVER (PARTITION BY year) AS n
  FROM sales
  WHERE is_suspect = 0 AND year <= 2024
)
SELECT year, ROUND(AVG(price_per_m2), 0) AS median_price_m2
FROM ranked
WHERE rn IN ((n + 1) / 2, (n + 2) / 2)
GROUP BY year
ORDER BY year;


-- ---------------------------------------------------------------------
-- 5. Deals in 2020 vs 2024 by region
-- Shows which regions became more or less active.
-- ---------------------------------------------------------------------
SELECT region,
       SUM(CASE WHEN year = 2020 THEN 1 ELSE 0 END) AS deals_2020,
       SUM(CASE WHEN year = 2024 THEN 1 ELSE 0 END) AS deals_2024
FROM sales
WHERE is_suspect = 0
GROUP BY region
ORDER BY deals_2024 DESC;


-- ---------------------------------------------------------------------
-- 6. Median price per m2 growth by region, 2020 -> 2024
-- Main result: Riyadh +221% (458 -> 1,470 SAR/m2).
-- Output of this query is exported to data/clean/region_growth.csv
-- and used in the Power BI dashboard.
-- ---------------------------------------------------------------------
WITH ranked AS (
  SELECT region, year, price_per_m2,
         ROW_NUMBER() OVER (PARTITION BY region, year ORDER BY price_per_m2) AS rn,
         COUNT(*)     OVER (PARTITION BY region, year) AS n
  FROM sales
  WHERE is_suspect = 0 AND year IN (2020, 2024)
),
med AS (
  SELECT region, year, AVG(price_per_m2) AS median_price
  FROM ranked
  WHERE rn IN ((n + 1) / 2, (n + 2) / 2)
  GROUP BY region, year
)
SELECT region,
       ROUND(MAX(CASE WHEN year = 2020 THEN median_price END), 0) AS m2020,
       ROUND(MAX(CASE WHEN year = 2024 THEN median_price END), 0) AS m2024,
       ROUND((MAX(CASE WHEN year = 2024 THEN median_price END) /
              MAX(CASE WHEN year = 2020 THEN median_price END) - 1) * 100, 0) AS growth_pct
FROM med
GROUP BY region
ORDER BY growth_pct DESC;


-- ---------------------------------------------------------------------
-- 7. Deals per region and year
-- Output is exported to data/clean/region_year_deals.csv for Power BI.
-- ---------------------------------------------------------------------
SELECT region, year, COUNT(*) AS deals
FROM sales
WHERE is_suspect = 0 AND year <= 2024
GROUP BY region, year;
