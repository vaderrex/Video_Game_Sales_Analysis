TEST 1 — Referential Integrity (You Already Passed, But Run Once More)

This is your master validation query:

SELECT
    SUM(CASE WHEN g.game_id IS NULL THEN 1 ELSE 0 END) AS orphan_game,
    SUM(CASE WHEN p.platform_id IS NULL THEN 1 ELSE 0 END) AS orphan_platform,
    SUM(CASE WHEN d.publisher_id IS NULL THEN 1 ELSE 0 END) AS orphan_publisher,
    SUM(CASE WHEN dt.date_id IS NULL THEN 1 ELSE 0 END) AS orphan_date
FROM fact_sales f
LEFT JOIN dim_game g       ON f.game_id = g.game_id
LEFT JOIN dim_platform p   ON f.platform_id = p.platform_id
LEFT JOIN dim_publisher d  ON f.publisher_id = d.publisher_id
LEFT JOIN dim_date dt      ON f.date_id = dt.date_id;

Expected:
0 | 0 | 0 | 0


👉 If yes → Referential Integrity is certified.



TEST 2 — Grain Validation (CRITICAL — Architects Care About This Most)

We must ensure NO duplicate facts exist.

SELECT 
    game_id,
    platform_id,
    publisher_id,
    date_id,
    COUNT(*) AS duplicate_count
FROM fact_sales
GROUP BY 
    game_id,
    platform_id,
    publisher_id,
    date_id
HAVING COUNT(*) > 1;

Expected:
0 rows

TEST 3 — NULL Foreign Key Check (Fact Tables MUST NOT Allow This)
SELECT *
FROM fact_sales
WHERE game_id IS NULL
   OR platform_id IS NULL
   OR publisher_id IS NULL
   OR date_id IS NULL;

Expected:
0 rows

TEST 4 — Dimension Key Uniqueness

Even though PK enforces it — architects still verify.

SELECT game_id, COUNT(*)
FROM dim_game
GROUP BY game_id
HAVING COUNT(*) > 1;


Repeat for:

dim_platform

dim_publisher

dim_date

Expected:
0 rows


TEST 5 — Unknown Member Exists (VERY Senior Check)

Warehouses MUST support imperfect data.

SELECT * FROM dim_date WHERE year = 0;
SELECT * FROM dim_publisher WHERE publisher = 'Unknown';

TEST 6 — Fact Table Should Be Numeric Heavy (Performance Check)

Run:

EXEC sp_help 'fact_sales';

TEST 7 — Columnstore Index Verification (VERY Important)

Make sure it actually exists:

SELECT *
FROM sys.indexes
WHERE object_name(object_id) = 'fact_sales'
AND type_desc = 'CLUSTERED COLUMNSTORE';

Expected:
1 row

TEST 8 — Fact Table Row Count Sanity Check

We ensure no accidental row explosion happened during joins.

SELECT COUNT(*) FROM fact_sales;

TEST 9 — Sales Measure Validation (Silent Dashboard Killer)

Check for negative numbers:

SELECT *
FROM fact_sales
WHERE global_sales < 0
   OR na_sales < 0
   OR eu_sales < 0
   OR jp_sales < 0;

Expected:
0 rows

TEST 10 — Aggregation Smoke Test (My Favorite)

Run:

SELECT 
    d.year,
    SUM(f.global_sales) AS total_sales
FROM fact_sales f
JOIN dim_date d 
    ON f.date_id = d.date_id
GROUP BY d.year
ORDER BY d.year;



----------Bulk insert script-----
BULK INSERT sales_main
FROM ''					------past the file path-----
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK,
    CODEPAGE = '65001'
);
Go