DROP TABLE IF EXISTS fact_sales;

DROP TABLE IF EXISTS dim_game;
DROP TABLE IF EXISTS dim_platform;
DROP TABLE IF EXISTS dim_genre;
DROP TABLE IF EXISTS dim_publisher;
DROP TABLE IF EXISTS dim_date;

SELECT COUNT(*) FROM silver_sales;
SELECT COUNT(*) FROM silver_games;

CREATE TABLE dim_game(
    game_id INT IDENTITY(1,1) PRIMARY KEY,
    title NVARCHAR(255) NOT NULL
);

INSERT INTO dim_game(title)
SELECT DISTINCT title_clean
FROM games;
Go

CREATE TABLE dim_platform(
    platform_id INT IDENTITY(1,1) PRIMARY KEY,
    platform NVARCHAR(50) NOT NULL
);

INSERT INTO dim_platform(platform)
SELECT DISTINCT platform
FROM sales;
GO

CREATE TABLE dim_date(
    date_id INT IDENTITY(1,1) PRIMARY KEY,
    year INT NOT NULL
);

INSERT INTO dim_date(year)
SELECT DISTINCT year
FROM sales
WHERE year IS NOT NULL;
GO

DROP TABLE IF EXISTS dim_publisher;
GO

CREATE TABLE dim_publisher(
    publisher_id INT IDENTITY(1,1) PRIMARY KEY,
    publisher NVARCHAR(255) NOT NULL
);

INSERT INTO dim_publisher(publisher)
SELECT DISTINCT publisher
FROM sales
WHERE publisher IS NOT NULL;



SELECT DISTINCT publisher
FROM sales
ORDER BY publisher;

SELECT DISTINCT 
    UPPER(LTRIM(RTRIM(publisher))) AS publisher
FROM sales;


SELECT COUNT(*)
FROM sales s
JOIN dim_game g ON s.title_clean = g.title
JOIN dim_platform p ON s.platform = p.platform
JOIN dim_date d ON s.year = d.year
JOIN dim_publisher pb ON s.publisher = pb.publisher; -------966 reocrds

SELECT COUNT(*) FROM sales;---- 16598 records-----

SELECT TOP 50 s.title_clean
FROM sales s
LEFT JOIN dim_game g
    ON s.title_clean = g.title
WHERE g.game_id IS NULL;

select * from dim_game ---- 1099 records

SELECT COUNT(DISTINCT title_clean)  ------  11493 unique titles----
FROM sales;


DROP TABLE dim_game;

CREATE TABLE dim_game(
    game_id INT IDENTITY(1,1) PRIMARY KEY,
    title NVARCHAR(255) NOT NULL
);

INSERT INTO dim_game(title)
SELECT DISTINCT title_clean
FROM sales
WHERE title_clean IS NOT NULL;


SELECT COUNT(*) FROM dim_game;

SELECT COUNT(*)
FROM sales s
LEFT JOIN dim_game g
    ON s.title_clean = g.title
WHERE g.game_id IS NULL;


SELECT COUNT(*)
FROM sales s
JOIN dim_game g ON s.title_clean = g.title
JOIN dim_platform p ON s.platform = p.platform
JOIN dim_date d ON s.year = d.year
JOIN dim_publisher pb ON s.publisher = pb.publisher;----- 16291 records ------


SELECT *
FROM sales s
LEFT JOIN dim_game g ON s.title_clean = g.title
LEFT JOIN dim_platform p ON s.platform = p.platform
LEFT JOIN dim_date d ON s.year = d.year
LEFT JOIN dim_publisher pb ON s.publisher = pb.publisher
WHERE 
    g.game_id IS NULL
    OR p.platform_id IS NULL
    OR d.date_id IS NULL
    OR pb.publisher_id IS NULL;

    select *from dim_publisher;
    select * from sales;

    select * from dim_game

    SELECT COUNT(*)
FROM sales s
LEFT JOIN dim_publisher pb 
    ON s.publisher = pb.publisher   -----58 records -----
WHERE pb.publisher_id IS NULL;


SELECT
    CASE WHEN g.game_id IS NULL THEN 1 ELSE 0 END AS game_fail,
    CASE WHEN p.platform_id IS NULL THEN 1 ELSE 0 END AS platform_fail,
    CASE WHEN d.date_id IS NULL THEN 1 ELSE 0 END AS date_fail,
    CASE WHEN pb.publisher_id IS NULL THEN 1 ELSE 0 END AS publisher_fail,
    COUNT(*) AS total_rows
FROM sales s
LEFT JOIN dim_game g ON s.title_clean = g.title
LEFT JOIN dim_platform p ON s.platform = p.platform
LEFT JOIN dim_date d ON s.year = d.year
LEFT JOIN dim_publisher pb ON s.publisher = pb.publisher
WHERE 
    g.game_id IS NULL
    OR p.platform_id IS NULL
    OR d.date_id IS NULL
    OR pb.publisher_id IS NULL
GROUP BY
    CASE WHEN g.game_id IS NULL THEN 1 ELSE 0 END,
    CASE WHEN p.platform_id IS NULL THEN 1 ELSE 0 END,
    CASE WHEN d.date_id IS NULL THEN 1 ELSE 0 END,
    CASE WHEN pb.publisher_id IS NULL THEN 1 ELSE 0 END;
GO

SELECT DISTINCT year
FROM sales
WHERE year NOT IN (SELECT year FROM dim_date)
ORDER BY year;
GO

SELECT COUNT(*)
FROM sales
WHERE year IS NULL; ---- 271 records ----

SELECT COUNT(*)
FROM sales
WHERE year IS NULL;----- 271 records ----


SET IDENTITY_INSERT dim_date ON;

INSERT INTO dim_date (date_id, year)
VALUES (0, -1);

SET IDENTITY_INSERT dim_date OFF;

    SELECT COUNT(*)
    FROM sales s
    JOIN dim_game g ON s.title_clean = g.title
    JOIN dim_platform p ON s.platform = p.platform
    JOIN dim_publisher pb ON s.publisher = pb.publisher
    LEFT JOIN dim_date d ON s.year = d.year;            --------16743 records -------

SELECT *
FROM sales s
LEFT JOIN dim_game g ON s.title_clean = g.title
LEFT JOIN dim_platform p ON s.platform = p.platform
LEFT JOIN dim_publisher pb ON s.publisher = pb.publisher
LEFT JOIN dim_date d ON s.year = d.year
WHERE 
    g.game_id IS NULL
    OR p.platform_id IS NULL
    OR pb.publisher_id IS NULL;


    SET IDENTITY_INSERT dim_publisher ON;

INSERT INTO dim_publisher (publisher_id, publisher)
VALUES (0, 'UNKNOWN');

SET IDENTITY_INSERT dim_publisher OFF;


SELECT publisher, COUNT(*)
FROM dim_publisher
GROUP BY publisher
HAVING COUNT(*) > 1;

SELECT title, COUNT(*)
FROM dim_game
GROUP BY title
HAVING COUNT(*) > 1;


SELECT DISTINCT publisher
FROM sales;

SELECT 
    publisher,
    LEN(publisher) AS length
FROM dim_publisher
WHERE publisher LIKE '%unknown%';
GO

DROP TABLE dim_publisher;
GO

CREATE TABLE dim_publisher(
    publisher_id INT IDENTITY(1,1) PRIMARY KEY,
    publisher NVARCHAR(255) NOT NULL
);

INSERT INTO dim_publisher(publisher)
SELECT DISTINCT
    UPPER(TRIM(publisher))
FROM sales
WHERE publisher IS NOT NULL;
GO

SELECT COUNT(*)
FROM sales s
JOIN dim_game g 
    ON s.title_clean = g.title
JOIN dim_platform p 
    ON s.platform = p.platform
JOIN dim_publisher pb 
    ON UPPER(TRIM(s.publisher)) = pb.publisher
LEFT JOIN dim_date d 
    ON s.year = d.year; ----16540   records -----


SELECT *
FROM sales s
LEFT JOIN dim_game g 
    ON s.title_clean = g.title
LEFT JOIN dim_platform p 
    ON s.platform = p.platform
LEFT JOIN dim_publisher pb 
    ON UPPER(TRIM(s.publisher)) = pb.publisher
WHERE 
    g.game_id IS NULL
    OR p.platform_id IS NULL
    OR pb.publisher_id IS NULL;


select count(*) from sales
where publisher is null; ---58 records

select COUNT(*) from sales;

SET IDENTITY_INSERT dim_publisher ON;

INSERT INTO dim_publisher (publisher_id, publisher)
VALUES (0, 'UNKNOWN');

SET IDENTITY_INSERT dim_publisher OFF;

LEFT JOIN dim_publisher pb
    ON UPPER(TRIM(s.publisher)) = pb.publisher
