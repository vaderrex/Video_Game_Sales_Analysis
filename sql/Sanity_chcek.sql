------SANITY CHECK #1 — Row Integrity-------
SELECT COUNT(*) FROM sales; ---16598    -- total rows in sales  ------

SELECT COUNT(*)
FROM sales s
JOIN dim_game g
    ON s.title_clean = g.title
JOIN dim_platform p
    ON s.platform = p.platform
LEFT JOIN dim_publisher pb
    ON UPPER(LTRIM(RTRIM(s.publisher))) = pb.publisher
LEFT JOIN dim_date d
    ON s.year = d.year;     ------  15336  -- rows that successfully join to all dimension tables ----- 

-----SANITY CHECK #2 — Revenue Reconciliation-----

SELECT SUM(global_sales) FROM sales; --- 8920.43999756686  -- total global sales in sales table ------

SELECT SUM(s.global_sales)
FROM sales s
JOIN dim_game g
    ON s.title_clean = g.title
JOIN dim_platform p
    ON s.platform = p.platform
LEFT JOIN dim_publisher pb
    ON UPPER(LTRIM(RTRIM(s.publisher))) = pb.publisher
LEFT JOIN dim_date d
    ON s.year = d.year;         ------  8313.57999753952  -- global sales for rows that successfully join to all dimension tables ----- 

----SANITY CHECK #3 — Dimension Uniqueness-----

SELECT title, COUNT(*)
FROM dim_game
GROUP BY title
HAVING COUNT(*) > 1; ----passed ---- 0 duplicates found---

SELECT platform, COUNT(*)
FROM dim_platform
GROUP BY platform
HAVING COUNT(*) > 1; ----   passed ---- 0 duplicates found---   

SELECT publisher, COUNT(*)
FROM dim_publisher
GROUP BY publisher
HAVING COUNT(*) > 1;    ---- passed ---- 0 duplicates found---

SELECT year, COUNT(*)
FROM dim_date
GROUP BY year
HAVING COUNT(*) > 1;  ---- passed ---- 0 duplicates found---

--------SANITY CHECK #4 — NULL Key Protection---------
SELECT *
FROM dim_publisher
WHERE publisher IS NULL;        -----   no nulls found -----    


-------------SANITY CHECK #5 — Unknown Mapping Works------------
SELECT COUNT(*)
FROM sales
WHERE publisher IS NULL; ---588  -- rows with NULL publisher in sales table ----- test passed------
GO
    
    -----END OF SCRIPT---------


