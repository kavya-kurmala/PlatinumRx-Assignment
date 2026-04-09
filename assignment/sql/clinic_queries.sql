
--query_1--
SELECT 
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;

--query_2--
SELECT 
    uid,
    SUM(amount) AS total_spent
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;

--query_3--
SELECT 
    MONTH(cs.datetime) AS month,
    SUM(cs.amount) AS revenue,
    COALESCE(SUM(e.amount), 0) AS expense,
    SUM(cs.amount) - COALESCE(SUM(e.amount), 0) AS profit,
    CASE 
        WHEN SUM(cs.amount) > COALESCE(SUM(e.amount), 0)
        THEN 'Profitable'
        ELSE 'Not Profitable'
    END AS status
FROM clinic_sales cs
LEFT JOIN expenses e 
ON cs.cid = e.cid 
AND MONTH(cs.datetime) = MONTH(e.datetime)
WHERE YEAR(cs.datetime) = 2021
GROUP BY month;

--query_4--
SELECT *
FROM (
    SELECT 
        c.city,
        c.cid,
        SUM(cs.amount) - COALESCE(SUM(e.amount),0) AS profit,
        RANK() OVER (
            PARTITION BY c.city
            ORDER BY SUM(cs.amount) - COALESCE(SUM(e.amount),0) DESC
        ) AS rnk
    FROM clinics c
    LEFT JOIN clinic_sales cs ON c.cid = cs.cid
    LEFT JOIN expenses e ON c.cid = e.cid
    WHERE MONTH(cs.datetime) = 9
    GROUP BY c.city, c.cid
) t
WHERE rnk = 1;


--query_5--
SELECT *
FROM (
    SELECT 
        c.state,
        c.cid,
        SUM(cs.amount) - COALESCE(SUM(e.amount),0) AS profit,
        DENSE_RANK() OVER (
            PARTITION BY c.state
            ORDER BY SUM(cs.amount) - COALESCE(SUM(e.amount),0)
        ) AS rnk
    FROM clinics c
    LEFT JOIN clinic_sales cs ON c.cid = cs.cid
    LEFT JOIN expenses e ON c.cid = e.cid
    WHERE MONTH(cs.datetime) = 9
    GROUP BY c.state, c.cid
) t
WHERE rnk = 2;

