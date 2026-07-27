# Practice Questions — Intermediate SQL (Pharma Commercial Analytics)

Try to write and run each query before checking `solutions.sql`.

## Section A — Joins & Filtering
1. List every sales rep's name along with their territory name and region.
2. Find all HCPs who have never written a prescription for **Oncovera**.
3. List all products that have had **zero sales** recorded (use a LEFT JOIN).
4. Show all prescriptions written in **February 2024**, along with the
   HCP name and product name.

## Section B — Aggregation & HAVING
5. Calculate total revenue by territory. Order highest to lowest.
6. Find the average quantity prescribed per product, but only for products
   prescribed **more than once**.
7. Which sales reps generated more than $30,000 in total revenue across all months?
8. For each region, count the number of distinct HCPs who have prescribed
   at least one product.

## Section C — Subqueries
9. Find the product with the highest total revenue (use a subquery, not
   `LIMIT`/`ORDER BY` alone — assume the interviewer wants to see subquery logic).
10. List sales reps whose total revenue is above the **overall average**
    rep revenue.
11. Find HCPs who prescribed the same product more than once
    (correlated subquery or GROUP BY — try both).

## Section D — CASE Statements
12. Categorize each sale as `'High'` (revenue > 20000), `'Medium'`
    (10000–20000), or `'Low'` (< 10000), and show counts of each category.
13. Label each HCP as `'High Prescriber'` if their total prescribed quantity
    across all products exceeds 50, else `'Standard'`.

## Section E — Window Functions (the section procDNA-style interviews lean on hardest)
14. Rank territories by total revenue using `RANK()`. Show ties correctly.
15. For each product, find the month with the highest revenue using
    `ROW_NUMBER()` partitioned by product.
16. Calculate month-over-month revenue change per territory using `LAG()`.
17. Show each sale's revenue alongside the **running total** revenue for
    that territory, ordered by date (`SUM() OVER`).
18. For each rep, show their revenue rank **within their own territory**
    (not overall) — this tests your understanding of `PARTITION BY`.

## Section F — CTEs & Multi-Step Logic
19. Using a CTE, find the top-selling product (by revenue) in each region.
    (Hint: CTE for region-product revenue, then `RANK()` or `ROW_NUMBER()`
    to pick the top one per region.)
20. Using a CTE, identify territories where revenue **declined** from
    January to March 2024, and by how much.
