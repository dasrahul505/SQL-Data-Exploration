# Global Layoffs | SQL Exploratory Data Analysis

A MySQL portfolio project exploring the scale, distribution and timing of global layoffs using the cleaned layoffs dataset.

## Business questions
- What was the largest recorded layoff event?
- Which events involved 100% of the workforce, including highly funded companies?
- Which companies, industries and countries recorded the most layoffs?
- How did layoffs evolve annually and monthly?
- How did layoffs accumulate over time?
- Which companies occupied the five highest layoff ranks in each year?

## Methods
Aggregations, date functions, common table expressions, cumulative SUM window functions and DENSE_RANK with yearly partitions. Ties can produce more than five companies in a year.

## Findings
Independent checks of the supplied dataset after deduplication and removal of events missing both layoff metrics found 383,659 reported layoffs. The largest single reported event was Google (12,000). Missing layoff counts are excluded from sums, not interpreted as zero; totals are not necessarily complete.

## Run locally
Use MySQL 8+. Complete the companion SQL-Data-Cleaning project first, then execute `data_exploration.sql` against the same database (`layoffs_project`). Its input table is `layoffs_staging2`.

## Credit
Learning project based on Alex The Analyst's SQL exploratory data analysis tutorial and the supplied layoffs dataset.
