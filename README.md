# Saudi Real Estate Price Analysis (2020-2024)

**Business question:** Where did price per m² grow fastest in Saudi Arabia between 2020 and 2024, and where is the market most active?

## Dashboard

![Dashboard preview](dashboard/dashboard_preview.png)

## Key findings

- **Prices rose sharply nationwide.** The median price per m² grew from 395 SAR (2020) to 1,107 SAR (2024), about +180%.
- **Riyadh led on growth.** Median price per m² rose from 458 to 1,470 SAR (+221%), followed by Makkah (+147%) and the Eastern Province (+109%).
- **Riyadh is also the most active market.** It accounts for about 35% of all deals (415,284 of 1.17M), and the top three regions (Riyadh, Makkah, Eastern) account for about 68%.
- **Some regions fell.** Northern Borders (-46%), Hail (-29%) and Al-Jawf (-7%) saw median prices decline.

## Data

- **Source:** Saudi Ministry of Justice (MOJ) real estate transactions, via the open repository `civillizard/Saudi-Real-Estate-Data`.
- **Coverage:** 2020-Q1 to 2026-Q1. About 1.4 million deals after cleaning.
- **Comparison period:** 2020-2024 (the only full years available).

## Method

1. **Cleaning (Python / pandas):** merged 24 quarterly files (one duplicate file excluded), unified a changed column schema, fixed region name spellings (16 variants down to 13 regions), and converted price and area to numbers.
2. **Data validation:** checked each file's deal dates against its quarter, which exposed a duplicated file (see limitations).
3. **Outliers:** deals were **flagged, not deleted** (`is_suspect`) if price per m² < 10 SAR, price = 5,000 SAR, or area <= 0. About 2.7% of deals were flagged and excluded from the metrics.
4. **Metric:** **median** price per m² (robust to outliers), grouped by region and year.
5. **Cross-check:** every key number was calculated in both pandas and SQL (SQLite) and the results matched.
6. **Dashboard:** built in Power BI from the two aggregated tables in `data/clean/`.

## Tools

Python (pandas), SQL (SQLite), Power BI, Git / GitHub

## Known limitations

- The median mixes land, buildings and commercial properties, so it is not a like-for-like price index.
- The source file labelled 2025-Q2 was a duplicate of 2024-Q2 and was excluded. Real 2025-Q2 data is missing, so 2025 is incomplete and not used in comparisons.
- Fewer deals in some regions (for example Asir, -51% from 2020 to 2024) may reflect changes in registration coverage, not a weaker market.
- Small regions have few deals, so their medians are less stable.
- This analysis shows what happened, not why (correlation is not causation).

## Author

Maha Alotaibi