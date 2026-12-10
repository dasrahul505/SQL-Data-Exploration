-- Global layoffs | Exploratory data analysis (MySQL 8+)
-- Prerequisite: cleaned layoffs_staging2 table from the data cleaning project.
USE layoffs_project;

-- What is the highest number of employees laid off in a single recorded layoff event in the entire dataset?

SELECT MAX(total_laid_off) FROM layoffs_staging2;

-- which company recorded the highest number of layoffs in a single event?
SELECT company, industry, total_laid_off, percentage_laid_off FROM layoffs_staging2
ORDER BY total_laid_off DESC
LIMIT 1;

-- Write a single query that returns:
-- The earliest recorded layoff date.
-- The latest recorded layoff date.
SELECT MIN(date), MAX(date) FROM layoffs_staging2;

-- Find all records WHERE a company laid off 100% of its workforce.
-- 1 is 100 here, since it is represented in decimal
-- Display the company name, industry, total employees laid off and funds raised.
-- Sort by total_laid_off in descending order
SELECT company, industry, total_laid_off, percentage_laid_off, funds_raised_millions FROM layoffs_staging2
WHERE percentage_laid_off = 1
order by total_laid_off DESC;

-- Find the companies that laid off 100% of their workforce, ranked FROM highest to lowest funding raised.
-- Business question: Which heavily funded companies still ended up laying off their entire workforce?
SELECT company, industry, total_laid_off, percentage_laid_off, funds_raised_millions FROM layoffs_staging2
WHERE percentage_laid_off = 1
order by funds_raised_millions DESC;

-- Find the total number of employees laid off by each company throughout the entire dataset.
SELECT company, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
GROUP BY company
ORDER BY sum_total_laid_off DESC;

-- Business question: Which industries were most affected by layoffs throughout the entire dataset?
SELECT industry, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
GROUP BY industry
ORDER BY sum_total_laid_off DESC;

-- Country-wise layoff analysis
SELECT country, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
GROUP BY country
ORDER BY sum_total_laid_off DESC
LIMIT 10;

-- Year-wise layoff analysis
SELECT YEAR(date) AS year, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
WHERE date IS NOT NULL
GROUP BY YEAR(date)
ORDER BY sum_total_laid_off DESC;

-- Monthly layoff analysis
SELECT DATE_FORMAT(date, '%Y-%m') AS month, 
SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
WHERE DATE is NOT NULL
GROUP BY month
ORDER BY month ASC;

-- Rolling total of layoffs
WITH monthly_layoffs AS (
    SELECT DATE_FORMAT(date, '%Y-%m') AS month, 
    SUM(total_laid_off) AS sum_total_laid_off
    FROM layoffs_staging2
    WHERE DATE is NOT NULL
    GROUP BY month
)
SELECT month, sum_total_laid_off, 
SUM(sum_total_laid_off) OVER (ORDER BY month) AS rolling_total
FROM monthly_layoffs
ORDER BY month ASC;


-- Which five companies had the highest total layoffs in each year?
SELECT company, YEAR(date) AS year, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
WHERE DATE is not null
GROUP BY company, YEAR(date)
ORDER BY sum_total_laid_off DESC;

-- applying window function
WITH annual_layoffs AS (
    SELECT company, YEAR(date) AS year, SUM(total_laid_off) AS sum_total_laid_off
    FROM layoffs_staging2
    WHERE DATE is not null
    GROUP BY company, YEAR(date)
)
SELECT company, year, sum_total_laid_off,
DENSE_RANK() OVER (
    PARTITION BY year
) AS ranking
FROM annual_layoffs;

-- Selecting the top 5
WITH annual_layoffs AS (
    SELECT company, YEAR(date) AS year,
           SUM(total_laid_off) AS sum_total_laid_off
    FROM layoffs_staging2
    WHERE date IS NOT NULL
    GROUP BY company, YEAR(date)
),
ranked_layoffs AS (
    SELECT company, year, sum_total_laid_off,
           DENSE_RANK() OVER (
               PARTITION BY year
                      ) AS ranking
    FROM annual_layoffs
)
SELECT *
FROM ranked_layoffs
WHERE ranking <= 5
ORDER BY year ASC, ranking ASC;
