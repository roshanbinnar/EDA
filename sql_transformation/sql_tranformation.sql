create database world_layoff;
use world_layoff;
select * from layoffs;

create table layoffs_staging like layoffs;

Insert into layoffs_staging
select * from layoffs;

## Try to removing duplictaes records
with duplicate_cte as(
select * ,
ROW_NUMBER() over(
partition by company ,location,  industry , 
total_laid_off ,percentage_laid_off, stage,country,funds_raised_millions,`date`) as row_num
from layoffs_staging
)
select * from duplicate_cte where row_num > 1;



CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * from layoffs_staging2;

insert into layoffs_staging2 (
select * ,
ROW_NUMBER() over(
partition by company ,location,  industry , 
total_laid_off ,percentage_laid_off, stage,country,funds_raised_millions,`date`) as row_num
from layoffs_staging
);
select * from layoffs_staging2;
delete from layoffs_staging2 where row_num > 1;

## Standardizing data
select company , TRIM(company) from layoffs_staging2;
## To remove extra spaces and characters
update layoffs_staging2 set company = TRIM(company);

select DISTINCT industry from layoffs_staging2 order by 1;
select * from layoffs_staging2 where industry LIKE "Crypto%";
update layoffs_staging2 set industry = "Crypto"
where industry LIKE "Crypto%";

select DISTINCT country from layoffs_staging2 order by 1;

UPDATE layoffs_staging2
SET country = REPLACE(country, 'United States.', 'United States')
WHERE country = 'United States.';

select `date`, str_to_date(`date`,"%m/%d/%Y")
from layoffs_staging2;

update layoffs_staging2 set `date` = str_to_date(`date`,"%m/%d/%Y");
alter table layoffs_staging2 modify `date` DATE;
select * from layoffs_staging2;

## HANDLING NULLS
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL;

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- Delete Useless data we can't really use
DELETE FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT * 
FROM layoffs_staging2;

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;



























