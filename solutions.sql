-- ============================================================
-- SOLUTIONS — Pharma Commercial Analytics Practice Project
-- Written for PostgreSQL syntax.
-- ============================================================

-- ---------- SECTION A: Joins & Filtering ----------

-- Q1: Rep name, territory, region
SELECT r.rep_name, t.territory_name, t.region
FROM Sales_Reps r
JOIN Territories t ON r.territory_id = t.territory_id;

-- Q2: HCPs who never prescribed Oncovera
SELECT h.hcp_name
FROM HCPs h
WHERE h.hcp_id NOT IN (
    SELECT p.hcp_id
    FROM Prescriptions p
    JOIN Products pr ON p.product_id = pr.product_id
    WHERE pr.product_name = 'Oncovera'
);

-- Q3: Products with zero sales
SELECT pr.product_name
FROM Products pr
LEFT JOIN Sales s ON pr.product_id = s.product_id
WHERE s.sale_id IS NULL;

-- Q4: Prescriptions in Feb 2024 with HCP and product names
SELECT h.hcp_name, pr.product_name, p.rx_date, p.quantity
FROM Prescriptions p
JOIN HCPs h ON p.hcp_id = h.hcp_id
JOIN Products pr ON p.product_id = pr.product_id
WHERE p.rx_date >= '2024-02-01' AND p.rx_date < '2024-03-01';


-- ---------- SECTION B: Aggregation & HAVING ----------

-- Q5: Total revenue by territory, highest first
SELECT t.territory_name, SUM(s.revenue) AS total_revenue
FROM Sales s
JOIN Territories t ON s.territory_id = t.territory_id
GROUP BY t.territory_name
ORDER BY total_revenue DESC;

-- Q6: Avg quantity per product, only products prescribed more than once
SELECT pr.product_name, AVG(p.quantity) AS avg_qty, COUNT(*) AS rx_count
FROM Prescriptions p
JOIN Products pr ON p.product_id = pr.product_id
GROUP BY pr.product_name
HAVING COUNT(*) > 1;

-- Q7: Reps with total revenue > $30,000
SELECT r.rep_name, SUM(s.revenue) AS total_revenue
FROM Sales s
JOIN Sales_Reps r ON s.rep_id = r.rep_id
GROUP BY r.rep_name
HAVING SUM(s.revenue) > 30000
ORDER BY total_revenue DESC;

-- Q8: Distinct prescribing HCPs per region
SELECT t.region, COUNT(DISTINCT p.hcp_id) AS prescribing_hcps
FROM Prescriptions p
JOIN HCPs h ON p.hcp_id = h.hcp_id
JOIN Territories t ON h.territory_id = t.territory_id
GROUP BY t.region;


-- ---------- SECTION C: Subqueries ----------

-- Q9: Product with highest total revenue (subquery approach)
SELECT product_name
FROM Products
WHERE product_id = (
    SELECT product_id
    FROM Sales
    GROUP BY product_id
    ORDER BY SUM(revenue) DESC
    LIMIT 1
);

-- Q10: Reps above overall average rep revenue
SELECT rep_name, total_revenue
FROM (
    SELECT r.rep_name, SUM(s.revenue) AS total_revenue
    FROM Sales s
    JOIN Sales_Reps r ON s.rep_id = r.rep_id
    GROUP BY r.rep_name
) rep_totals
WHERE total_revenue > (
    SELECT AVG(rep_total) FROM (
        SELECT SUM(revenue) AS rep_total
        FROM Sales
        GROUP BY rep_id
    ) avg_calc
);

-- Q11a: HCPs who prescribed the same product more than once (GROUP BY approach)
SELECT h.hcp_name, pr.product_name, COUNT(*) AS times_prescribed
FROM Prescriptions p
JOIN HCPs h ON p.hcp_id = h.hcp_id
JOIN Products pr ON p.product_id = pr.product_id
GROUP BY h.hcp_name, pr.product_name
HAVING COUNT(*) > 1;

-- Q11b: Same result, correlated subquery approach (EXISTS style)
SELECT DISTINCT h.hcp_name, pr.product_name
FROM Prescriptions p1
JOIN HCPs h ON p1.hcp_id = h.hcp_id
JOIN Products pr ON p1.product_id = pr.product_id
WHERE EXISTS (
    SELECT 1 FROM Prescriptions p2
    WHERE p2.hcp_id = p1.hcp_id
      AND p2.product_id = p1.product_id
      AND p2.rx_id <> p1.rx_id
);


-- ---------- SECTION D: CASE Statements ----------

-- Q12: Categorize sales by revenue band, show counts
SELECT
    CASE
        WHEN revenue > 20000 THEN 'High'
        WHEN revenue BETWEEN 10000 AND 20000 THEN 'Medium'
        ELSE 'Low'
    END AS revenue_band,
    COUNT(*) AS num_sales
FROM Sales
GROUP BY revenue_band;

-- Q13: Label HCPs as High Prescriber / Standard
SELECT h.hcp_name,
       SUM(p.quantity) AS total_qty,
       CASE WHEN SUM(p.quantity) > 50 THEN 'High Prescriber'
            ELSE 'Standard' END AS prescriber_tier
FROM Prescriptions p
JOIN HCPs h ON p.hcp_id = h.hcp_id
GROUP BY h.hcp_name;


-- ---------- SECTION E: Window Functions ----------

-- Q14: Rank territories by total revenue (ties share rank, next rank skips)
SELECT t.territory_name,
       SUM(s.revenue) AS total_revenue,
       RANK() OVER (ORDER BY SUM(s.revenue) DESC) AS revenue_rank
FROM Sales s
JOIN Territories t ON s.territory_id = t.territory_id
GROUP BY t.territory_name;

-- Q15: Highest-revenue month per product
SELECT product_name, sale_month, monthly_revenue
FROM (
    SELECT pr.product_name,
           DATE_TRUNC('month', s.sale_date) AS sale_month,
           SUM(s.revenue) AS monthly_revenue,
           ROW_NUMBER() OVER (
               PARTITION BY pr.product_name
               ORDER BY SUM(s.revenue) DESC
           ) AS rn
    FROM Sales s
    JOIN Products pr ON s.product_id = pr.product_id
    GROUP BY pr.product_name, DATE_TRUNC('month', s.sale_date)
) ranked
WHERE rn = 1;

-- Q16: Month-over-month revenue change per territory
SELECT territory_name, sale_month, monthly_revenue,
       monthly_revenue - LAG(monthly_revenue) OVER (
           PARTITION BY territory_name ORDER BY sale_month
       ) AS mom_change
FROM (
    SELECT t.territory_name,
           DATE_TRUNC('month', s.sale_date) AS sale_month,
           SUM(s.revenue) AS monthly_revenue
    FROM Sales s
    JOIN Territories t ON s.territory_id = t.territory_id
    GROUP BY t.territory_name, DATE_TRUNC('month', s.sale_date)
) monthly;

-- Q17: Running total revenue per territory, ordered by date
SELECT territory_id, sale_date, revenue,
       SUM(revenue) OVER (
           PARTITION BY territory_id ORDER BY sale_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total
FROM Sales
ORDER BY territory_id, sale_date;

-- Q18: Rep revenue rank within their own territory
SELECT r.rep_name, t.territory_name,
       SUM(s.revenue) AS rep_revenue,
       RANK() OVER (
           PARTITION BY t.territory_name
           ORDER BY SUM(s.revenue) DESC
       ) AS rank_in_territory
FROM Sales s
JOIN Sales_Reps r ON s.rep_id = r.rep_id
JOIN Territories t ON s.territory_id = t.territory_id
GROUP BY r.rep_name, t.territory_name;


-- ---------- SECTION F: CTEs & Multi-Step Logic ----------

-- Q19: Top-selling product per region, using a CTE
WITH region_product_revenue AS (
    SELECT t.region, pr.product_name, SUM(s.revenue) AS total_revenue
    FROM Sales s
    JOIN Territories t ON s.territory_id = t.territory_id
    JOIN Products pr ON s.product_id = pr.product_id
    GROUP BY t.region, pr.product_name
),
ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY region ORDER BY total_revenue DESC) AS rn
    FROM region_product_revenue
)
SELECT region, product_name, total_revenue
FROM ranked
WHERE rn = 1;

-- Q20: Territories where revenue declined from Jan to Mar 2024
WITH jan_rev AS (
    SELECT territory_id, SUM(revenue) AS jan_revenue
    FROM Sales
    WHERE sale_date >= '2024-01-01' AND sale_date < '2024-02-01'
    GROUP BY territory_id
),
mar_rev AS (
    SELECT territory_id, SUM(revenue) AS mar_revenue
    FROM Sales
    WHERE sale_date >= '2024-03-01' AND sale_date < '2024-04-01'
    GROUP BY territory_id
)
SELECT t.territory_name,
       j.jan_revenue,
       m.mar_revenue,
       m.mar_revenue - j.jan_revenue AS change
FROM jan_rev j
JOIN mar_rev m ON j.territory_id = m.territory_id
JOIN Territories t ON t.territory_id = j.territory_id
WHERE m.mar_revenue < j.jan_revenue;
