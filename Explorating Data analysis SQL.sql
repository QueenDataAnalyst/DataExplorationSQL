# Exploratory dataset to identify the highest number of people laid off per year, per industry and per company

#viewing dataset 

SELECT *
FROM layoffs_staging2;

# Identifing the company with highest layoff 

SELECT MAX(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging2;

# Identifing the company that laid off 100% of staff

SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off =1
ORDER BY total_laid_off DESC;

# Identify company total laid off, group by company In descending order 

SELECT company, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY Company
ORDER BY 2 DESC;

# Identify the start and ending date of layoff

SELECT MIN(`date`), MAX(`date`)
FROM layoffs_staging2;

# identify industry with high total layoff

SELECT industry, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

# identify country with high total layoff

SELECT country, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;


# identify year and company with high total layoff

SELECT country, YEAR(`date`),SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country, YEAR(`date`)
ORDER BY 3 DESC;

#Identify year  with high total layoff

SELECT YEAR(`date`),SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY  YEAR(`date`)
ORDER BY 2 DESC;

# Identify the progressing of laid off using rolling total 
#Identify the total layoff per month

SELECT SUBSTRING(`date`, 1,7) AS `MONTH`, SUM(total_laid_off)
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1,7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC;

#Appling a rolling sum

WITH Rolling_Total AS
(
SELECT SUBSTRING(`date`, 1,7) AS `MONTH`, SUM(total_laid_off) AS total_off
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1,7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC
)
SELECT  `MONTH`,total_off, SUM(total_off)  OVER(ORDER BY `MONTH`) AS Rolling_total
FROM Rolling_Total;

# Identify the total layoff per month, company and ranking 

SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY Company, YEAR (`date`)
ORDER BY 3 DESC;

WITH Company_Year (Company,Years, total_laid_off) AS
(
SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY Company, YEAR(`date`)
)
SELECT *, DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC)
FROM Company_Year
WHERE years IS NOT NULL;

# Identify the total laid off Of each company, ranking ( 1 means the company with highest laid off)

SELECT company, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY Company
ORDER BY 2 DESC;

WITH Company_layoff_Rank (Company, total_laid_off) AS
(
SELECT company, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY Company
)
SELECT *, DENSE_RANK() OVER(ORDER BY total_laid_off DESC) AS `RANK`
FROM Company_layoff_Rank;

# Identify the company top 5 ranking per year ( 1 the highest laid off)

WITH Company_Year (Company,Years, total_laid_off) AS
(
SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY Company, YEAR(`date`)
),
Company_Year_Rank AS
(
SELECT *, DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS 'Ranking'
FROM Company_Year
WHERE years IS NOT NULL
)
SELECT*
FROM Company_Year_Rank
WHERE Ranking <= 5;

# Identify the Industry top 5 ranking per year ( 1 the highest laid off)

WITH Industry_Year (Industry,Years, total_laid_off) AS
(
SELECT industry, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY Industry, YEAR(`date`)
),
Industry_Year_Rank AS
(
SELECT *, DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS 'Ranking'
FROM Industry_Year
WHERE years IS NOT NULL
)
SELECT*
FROM Industry_Year_Rank
WHERE Ranking <= 5;


























