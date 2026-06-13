use ecommerce_project;

WITH rfm_segments AS(
	SELECT
	CustomerID,
	DATEDIFF(
	(SELECT MAX(InvoiceDate_clean) FROM online_retail),
	MAX(InvoiceDate_clean)
	) AS recency,
	COUNT(DISTINCT InvoiceNo) AS frequency,
	SUM(revenue) AS monetary
	FROM online_retail
	GROUP BY CustomerID
),
rfm_score AS (
	SELECT *,
    NTILE(5) OVER (ORDER BY recency DESC) as r_score,
    NTILE(5) OVER (ORDER BY frequency) as f_score,
    NTILE(5) OVER (ORDER BY monetary) as m_score
    FROM rfm_segments
)
SELECT *,
CASE 
	 WHEN r_score >= 4 and f_score >= 4 and m_score >= 4 THEN 'Good Customer'
	 WHEN r_score between 2 and 3 and f_score between 2 and 3 and m_score between 2 and 3 THEN 'Avg Customer'
     ELSE 'Bad Customer'
     END AS segment
FROM rfm_score;

SELECT segment, COUNT(*) AS customers
FROM (
    WITH rfm_segments AS(
	SELECT
	CustomerID,
	DATEDIFF(
	(SELECT MAX(InvoiceDate_clean) FROM online_retail),
	MAX(InvoiceDate_clean)
	) AS recency,
	COUNT(DISTINCT InvoiceNo) AS frequency,
	SUM(revenue) AS monetary
	FROM online_retail
	GROUP BY CustomerID
),
rfm_score AS (
	SELECT *,
    NTILE(5) OVER (ORDER BY recency DESC) as r_score,
    NTILE(5) OVER (ORDER BY frequency) as f_score,
    NTILE(5) OVER (ORDER BY monetary) as m_score
    FROM rfm_segments
)
SELECT *,
CASE 
	 WHEN r_score >= 4 and f_score >= 4 and m_score >= 4 THEN 'Good Customer'
	 WHEN r_score between 2 and 3 and f_score between 2 and 3 and m_score between 2 and 3 THEN 'Avg Customer'
     ELSE 'Bad Customer'
     END AS segment
FROM rfm_score
) t
GROUP BY segment;

-- Revenue Contribution by segment---

SELECT 
segment,
COUNT(*) AS customers,
SUM(monetary) AS total_revenue,
ROUND(
    SUM(monetary) * 100 /
    SUM(SUM(monetary)) OVER(),
2) AS revenue_contribution_pct
FROM (
    WITH rfm_segments AS (
        SELECT
        CustomerID,
        DATEDIFF(
            (SELECT MAX(InvoiceDate_clean) FROM online_retail),
            MAX(InvoiceDate_clean)
        ) AS recency,
        COUNT(DISTINCT InvoiceNo) AS frequency,
        SUM(revenue) AS monetary
        FROM online_retail
        GROUP BY CustomerID
    ),
    rfm_score AS (
        SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency) AS f_score,
        NTILE(5) OVER (ORDER BY monetary) AS m_score
        FROM rfm_segments
    )
    SELECT *,
    CASE 
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Good Customer'
        WHEN r_score BETWEEN 2 AND 3 
             AND f_score BETWEEN 2 AND 3 
             AND m_score BETWEEN 2 AND 3 THEN 'Avg Customer'
        ELSE 'Bad Customer'
    END AS segment
    FROM rfm_score
) t
GROUP BY segment
ORDER BY total_revenue DESC;

-- COHORT ANALYSIS -- 

WITH customer_cohort AS (
	SELECT 
	CustomerID,
	MIN(InvoiceDate_clean) AS cohort_date
	FROM online_retail
	GROUP BY CustomerID
),
cohort_data AS (
	SELECT
	c.CustomerID,
	DATE_FORMAT(c.cohort_date,'%Y-%m') AS cohort_month,
	TIMESTAMPDIFF(
		MONTH,
		c.cohort_date,
		o.InvoiceDate_clean
	) AS cohort_index
	FROM customer_cohort c
	JOIN online_retail o
	ON c.CustomerID = o.CustomerID
)

SELECT 
cohort_month,
cohort_index,
COUNT(DISTINCT CustomerID) AS Customers
FROM cohort_data
GROUP BY cohort_month, cohort_index
ORDER BY cohort_month, cohort_index;


SELECT
InvoiceNo,
StockCode,
Description,
Quantity,
InvoiceDate_clean,
UnitPrice,
CustomerID,
Country,
revenue
FROM online_retail;

SELECT 
MIN(InvoiceDate_clean),
MAX(InvoiceDate_clean)
FROM online_retail;

use ecommerce_project;

SELECT *
FROM online_retail;

CREATE VIEW customer_segments_view AS
WITH rfm_segments AS(
    SELECT
    CustomerID,
    DATEDIFF(
        (SELECT MAX(InvoiceDate_clean) FROM online_retail),
        MAX(InvoiceDate_clean)
    ) AS recency,
    COUNT(DISTINCT InvoiceNo) AS frequency,
    SUM(revenue) AS monetary
    FROM online_retail
    GROUP BY CustomerID
),
rfm_score AS (
    SELECT *,
    NTILE(5) OVER (ORDER BY recency DESC) as r_score,
    NTILE(5) OVER (ORDER BY frequency) as f_score,
    NTILE(5) OVER (ORDER BY monetary) as m_score
    FROM rfm_segments
)
SELECT *,
CASE
    WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4
        THEN 'Good Customer'
    WHEN r_score BETWEEN 2 AND 3
         AND f_score BETWEEN 2 AND 3
         AND m_score BETWEEN 2 AND 3
        THEN 'Avg Customer'
    ELSE 'Bad Customer'
END AS segment
FROM rfm_score;



CREATE VIEW segment_revenue_analysis AS
SELECT
segment,
COUNT(*) AS customers,
SUM(monetary) AS total_revenue,
ROUND(
    SUM(monetary) * 100 /
    SUM(SUM(monetary)) OVER(),
2
) AS revenue_contribution_pct
FROM customer_segments_view
GROUP BY segment;


CREATE VIEW cohort_analysis AS
WITH customer_cohort AS (
    SELECT
    CustomerID,
    MIN(InvoiceDate_clean) AS cohort_date
    FROM online_retail
    GROUP BY CustomerID
),
cohort_data AS (
    SELECT
    c.CustomerID,
    DATE_FORMAT(c.cohort_date,'%Y-%m') AS cohort_month,
    TIMESTAMPDIFF(
        MONTH,
        c.cohort_date,
        o.InvoiceDate_clean
    ) AS cohort_index
    FROM customer_cohort c
    JOIN online_retail o
    ON c.CustomerID = o.CustomerID
)
SELECT
cohort_month,
cohort_index,
COUNT(DISTINCT CustomerID) AS customers
FROM cohort_data
GROUP BY cohort_month, cohort_index;