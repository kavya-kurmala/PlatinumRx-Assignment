--query_1--
SELECT b.user_id, b.room_no
FROM bookings b
JOIN (
    SELECT user_id, MAX(booking_date) AS last_date
    FROM bookings
    GROUP BY user_id
) t
ON b.user_id = t.user_id 
AND b.booking_date = t.last_date;


--query_2--
SELECT 
    bc.booking_id,
    SUM(i.item_rate * bc.item_quantity) AS total_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 11
  AND YEAR(bc.bill_date) = 2021
GROUP BY bc.booking_id;


--query_3--
SELECT 
    bc.bill_id,
    SUM(i.item_rate * bc.item_quantity) AS total_bill
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 10
  AND YEAR(bc.bill_date) = 2021
GROUP BY bc.bill_id
HAVING total_bill > 1000;

--query_4--
SELECT month, item_id, total_qty
FROM (
    SELECT 
        MONTH(bill_date) AS month,
        item_id,
        SUM(item_quantity) AS total_qty
    FROM booking_commercials
    WHERE YEAR(bill_date) = 2021
    GROUP BY month, item_id
) t
WHERE total_qty = (
    SELECT MAX(total_qty)
    FROM (
        SELECT SUM(item_quantity) AS total_qty
        FROM booking_commercials
        WHERE YEAR(bill_date) = 2021
        GROUP BY MONTH(bill_date), item_id
    ) x
)
OR total_qty = (
    SELECT MIN(total_qty)
    FROM (
        SELECT SUM(item_quantity) AS total_qty
        FROM booking_commercials
        WHERE YEAR(bill_date) = 2021
        GROUP BY MONTH(bill_date), item_id
    ) y
);


--query_5--
SELECT *
FROM (
    SELECT 
        b.user_id,
        MONTH(bc.bill_date) AS month,
        SUM(i.item_rate * bc.item_quantity) AS total_bill,
        DENSE_RANK() OVER (
            PARTITION BY MONTH(bc.bill_date)
            ORDER BY SUM(i.item_rate * bc.item_quantity) DESC
        ) AS rnk
    FROM booking_commercials bc
    JOIN bookings b ON bc.booking_id = b.booking_id
    JOIN items i ON bc.item_id = i.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY b.user_id, month
) t
WHERE rnk = 2;


