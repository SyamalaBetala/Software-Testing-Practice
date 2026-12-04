-- TC001: Customer ID Completeness
-- Objective: Verify that customer_id contains no NULL values.

SELECT COUNT(*) AS Null_Customer_ID_Count
FROM Customers
WHERE customer_id IS NULL;

-- =========================================
-- TC001: Customer ID Completeness
-- Category: Data Completeness
-- Expected Result: 0 NULL records
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- TC002: Order ID Completeness

SELECT COUNT(*) AS Null_Order_ID_Count
FROM Orders
WHERE order_id IS NULL;

-- =========================================
-- TC002: Order ID Completeness
-- Category: Data Completeness
-- Expected Result: 0 NULL records
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- TC003: Product ID Completeness

SELECT COUNT(*) AS Null_Product_ID_Count
FROM Order_Items
WHERE product_id IS NULL;

-- =========================================
-- TC003: Product ID Completeness
-- Category: Data Completeness
-- Expected Result: 0 NULL records
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- TC004: Order-Customer Referential Integrity

SELECT COUNT(*) AS Invalid_Customer_References
FROM Orders o
LEFT JOIN Customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- =========================================
-- TC004: Order-Customer Referential Integrity
-- Category: Data Consistency
-- Expected Result: 0 invalid references
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- TC005: Order Item-Product Referential Integrity

SELECT COUNT(*) AS Invalid_Product_References
FROM Order_Items oi
LEFT JOIN Products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- =========================================
-- TC005: Order Item-Product Referential Integrity
-- Category: Data Consistency
-- Expected Result: 0 invalid references
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- TC006: Order Item-Seller Referential Integrity

SELECT COUNT(*) AS Invalid_Seller_References
FROM Order_Items oi
LEFT JOIN Sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- =========================================
-- TC006: Order Item-Seller Referential Integrity
-- Category: Data Consistency
-- Expected Result: 0 invalid references
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- TC007: Duplicate Customer ID Validation

SELECT
    customer_id,
    COUNT(*) AS Duplicate_Count
FROM Customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- =========================================
-- TC007: Duplicate Customer ID Validation
-- Category: Data Quality
-- Expected Result: No duplicate IDs
-- Actual Result: No rows returned
-- Status: PASS
-- =========================================

-- TC008: Duplicate Order ID Validation

SELECT
    order_id,
    COUNT(*) AS Duplicate_Count
FROM Orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- =========================================
-- TC008: Duplicate Order ID Validation
-- Category: Data Quality
-- Expected Result: No duplicate IDs
-- Actual Result: No rows returned
-- Status: PASS
-- =========================================

-- TC009: Order Purchase and Estimated Delivery Date Validation

SELECT COUNT(*) AS Invalid_Order_Date_Count
FROM Orders
WHERE order_purchase_timestamp > order_estimated_delivery_date;

-- =========================================
-- TC009: Order Date Validation
-- Category: Date Validation
-- Expected Result: 0 invalid records
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- TC010: Approval and Carrier Date Validation

SELECT COUNT(*) AS Invalid_Delivery_Date_Count
FROM Orders
WHERE order_approved_at IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL
  AND order_delivered_carrier_date < order_approved_at;

  -- =========================================
-- TC010: Approval and Carrier Date Validation
-- Category: Date Validation
-- Expected Result: 0 invalid records
-- Actual Result: 1359
-- Status: FAIL
-- =========================================

-- TC010: Defect Investigation
-- Purpose: Retrieve sample records causing the date validation failure.
-- Result: 10 sample records retrieved.

SELECT TOP 10
    order_id,
    order_approved_at,
    order_delivered_carrier_date
FROM Orders
WHERE order_approved_at IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL
  AND order_delivered_carrier_date < order_approved_at
ORDER BY order_approved_at;

-- TC010: Defect Analysis
-- Purpose: Calculate minimum, maximum and average date differences.

SELECT
    MIN(DATEDIFF(MINUTE, order_delivered_carrier_date, order_approved_at))
        AS Minimum_Difference_Minutes,
    MAX(DATEDIFF(MINUTE, order_delivered_carrier_date, order_approved_at))
        AS Maximum_Difference_Minutes,
    AVG(CAST(DATEDIFF(MINUTE, order_delivered_carrier_date, order_approved_at) AS FLOAT))
        AS Average_Difference_Minutes
FROM Orders
WHERE order_approved_at IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL
  AND order_delivered_carrier_date < order_approved_at;


-- =========================================
-- DEF001: Carrier Delivery Date Before Approval Date
-- Related Test Case: TC010
-- Category: Date Validation
-- Purpose: Reproduce the issue recorded in DEF001
-- =========================================

SELECT COUNT(*) AS Defect_Record_Count
FROM Orders
WHERE order_approved_at IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL
  AND order_delivered_carrier_date < order_approved_at;

-- DEF001: Sample Affected Records
-- Purpose: Retrieve sample orders that violate the expected date sequence.

SELECT TOP 10
    order_id,
    order_approved_at,
    order_delivered_carrier_date
FROM Orders
WHERE order_approved_at IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL
  AND order_delivered_carrier_date < order_approved_at
ORDER BY order_approved_at;

  -- =========================================
-- TC011: Customer Order Relationship Validation
-- Category: Data Consistency
-- Purpose: Identify customers without matching orders.
-- Expected Result: 0 orphan customer records
-- =========================================

SELECT COUNT(*) AS Customers_Without_Orders
FROM Customers c
LEFT JOIN Orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- =========================================
-- TC011: Customer Order Relationship Validation
-- Category: Data Consistency
-- Expected Result: 0 customers without orders
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- =========================================
-- TC012: Payment Amount Validation
-- Category: Data Accuracy
-- Expected Result: 0 invalid payment records
-- =========================================

SELECT COUNT(*) AS Invalid_Payment_Count
FROM Payments
WHERE payment_value <= 0;

-- =========================================
-- TC012: Payment Amount Validation
-- Category: Data Validation
-- Expected Result: 0 payment records with zero or negative values
-- Actual Result: 9 zero-value records, 0 negative-value records
-- Status: FAIL
-- =========================================

-- TC012: Payment Amount Investigation
-- Purpose: Retrieve payment records with zero or negative values.

SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM Payments
WHERE payment_value <= 0
ORDER BY payment_value;

-- TC012: Payment Investigation
-- Purpose: Check whether affected orders have other positive payments.

SELECT
    p.order_id,
    p.payment_sequential,
    p.payment_type,
    p.payment_value,
    SUM(p2.payment_value) AS Total_Order_Payment
FROM Payments p
JOIN Payments p2
    ON p.order_id = p2.order_id
WHERE p.payment_value <= 0
GROUP BY
    p.order_id,
    p.payment_sequential,
    p.payment_type,
    p.payment_value
ORDER BY p.order_id;

-- TC012: Order Status Investigation
-- Purpose: Check order status for zero-value not_defined payments.

SELECT
    p.order_id,
    p.payment_type,
    p.payment_value,
    o.order_status,
    o.order_purchase_timestamp
FROM Payments p
LEFT JOIN Orders o
    ON p.order_id = o.order_id
WHERE p.payment_type = 'not_defined'
  AND p.payment_value <= 0
ORDER BY o.order_status;

-- TC012: Canceled Order Payment Investigation
-- Purpose: Identify canceled orders with positive payment values.

SELECT
    p.order_id,
    p.payment_type,
    p.payment_value,
    o.order_status
FROM Payments p
INNER JOIN Orders o
    ON p.order_id = o.order_id
WHERE o.order_status = 'canceled'
  AND p.payment_value > 0
ORDER BY p.payment_value DESC;

-- TC012: Payment Summary by Order Status
-- Purpose: Summarize payment values for each order status.

SELECT
    o.order_status,
    COUNT(*) AS Payment_Record_Count,
    SUM(CASE WHEN p.payment_value = 0 THEN 1 ELSE 0 END)
        AS Zero_Value_Count,
    SUM(CASE WHEN p.payment_value > 0 THEN 1 ELSE 0 END)
        AS Positive_Value_Count,
    SUM(CASE WHEN p.payment_value < 0 THEN 1 ELSE 0 END)
        AS Negative_Value_Count
FROM Payments p
INNER JOIN Orders o
    ON p.order_id = o.order_id
GROUP BY o.order_status
ORDER BY o.order_status;

-- TC013: Order Item Quantity Validation
-- Purpose: Check whether order item IDs are valid positive values.

SELECT
    COUNT(*) AS Invalid_Quantity_Count
FROM Order_Items
WHERE order_item_id IS NULL
   OR order_item_id <= 0;

-- =========================================
-- TC013: Order Item Sequence Validation
-- Category: Data Validation
-- Expected Result: 0 null or non-positive order item sequence numbers
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- TC014: Order Item Price Validation
-- Purpose: Identify null or non-positive item prices.

SELECT
    COUNT(*) AS Invalid_Item_Price_Count
FROM Order_Items
WHERE price IS NULL
   OR price <= 0;

   -- =========================================
-- TC014: Order Item Price Validation
-- Category: Data Validation
-- Expected Result: 0 null or non-positive item prices
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- TC015: Freight Value Validation
-- Purpose: Identify order items with null or non-positive freight values.

SELECT
    COUNT(*) AS Invalid_Freight_Count
FROM Order_Items
WHERE freight_value IS NULL
   OR freight_value <= 0;

-- =========================================
-- TC015: Order Item Freight Value Validation
-- Category: Data Validation
-- Expected Result: No null or negative freight values; zero values require business rule validation
-- Actual Result: 383 zero-value records, 0 null and 0 negative records
-- Status: PASS
-- =========================================

-- TC015: Freight Value Investigation
-- Purpose: Categorize invalid freight values.

SELECT
    COUNT(*) AS Total_Invalid_Records,
    SUM(CASE WHEN freight_value IS NULL THEN 1 ELSE 0 END) AS Null_Count,
    SUM(CASE WHEN freight_value = 0 THEN 1 ELSE 0 END) AS Zero_Count,
    SUM(CASE WHEN freight_value < 0 THEN 1 ELSE 0 END) AS Negative_Count
FROM Order_Items
WHERE freight_value IS NULL
   OR freight_value <= 0;

-- TC015: Zero Freight Order Status Investigation
-- Purpose: Check order statuses for items with zero freight value.

SELECT
    o.order_status,
    COUNT(*) AS Zero_Freight_Item_Count
FROM Order_Items oi
INNER JOIN Orders o
    ON oi.order_id = o.order_id
WHERE oi.freight_value = 0
GROUP BY o.order_status
ORDER BY o.order_status;

-- TC016: Payment-Order Referential Integrity
-- Purpose: Identify payment records without a matching order.

SELECT
    COUNT(*) AS Orphan_Payment_Count
FROM Payments p
LEFT JOIN Orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

-- =========================================
-- TC016: Payment-Order Referential Integrity
-- Category: Data Consistency
-- Expected Result: 0 payment records without matching orders
-- Actual Result: 0
-- Status: PASS
-- =========================================

-- TC017: Payment-Order Referential Integrity
-- Purpose: Compare total payment amounts with total order item prices and freight charges to identify discrepancies.

WITH PaymentTotals AS
(
    SELECT
        order_id,
        SUM(payment_value) AS Total_Payment
    FROM Payments
    GROUP BY order_id
),
ItemTotals AS
(
    SELECT
        order_id,
        SUM(price + freight_value) AS Total_Order_Amount
    FROM Order_Items
    GROUP BY order_id
),
Differences AS
(
    SELECT
        p.order_id,
        p.Total_Payment,
        i.Total_Order_Amount,
        p.Total_Payment - i.Total_Order_Amount AS Difference
    FROM PaymentTotals p
    INNER JOIN ItemTotals i
        ON p.order_id = i.order_id
    WHERE ABS(p.Total_Payment - i.Total_Order_Amount) > 0.01
)
SELECT
    COUNT(*) AS Mismatched_Order_Count,
    SUM(CASE WHEN Difference > 0 THEN 1 ELSE 0 END)
        AS Payment_Greater_Count,
    SUM(CASE WHEN Difference < 0 THEN 1 ELSE 0 END)
        AS Payment_Lower_Count,
    MIN(Difference) AS Minimum_Difference,
    MAX(Difference) AS Maximum_Difference,
    AVG(ABS(Difference)) AS Average_Absolute_Difference
FROM Differences;

-- TC018: Order Status Validation
-- Purpose: Identify orders with missing or invalid status values.

SELECT COUNT(*) AS Invalid_Order_Status_Count
FROM Orders
WHERE order_status IS NULL
   OR order_status NOT IN
   (
       'approved',
       'canceled',
       'created',
       'delivered',
       'invoiced',
       'processing',
       'shipped',
       'unavailable'
   );

-- =========================================
-- TC018: Order Status Validation
-- Category: Data Validation
-- Expected Result: No null or invalid order statuses
-- Actual Result: 0 invalid records found
-- Status: PASS
-- =========================================

-- TC019: Review Score Validation
-- Purpose: Identify null or out-of-range review scores.

SELECT COUNT(*) AS Invalid_Review_Score_Count
FROM Order_Reviews
WHERE review_score IS NULL
   OR review_score < 1
   OR review_score > 5;

-- =========================================
-- TC019: Review Score Validation
-- Category: Data Validation
-- Expected Result: Review scores should be between 1 and 5
-- Actual Result: 0 invalid records found
-- Status: PASS
-- =========================================

-- TC020: Product Dimension Validation
-- Purpose: Identify products with missing, zero or negative
-- weight and dimension values.

SELECT
    COUNT(*) AS Invalid_Product_Count
FROM Products
WHERE product_weight_g IS NULL OR product_weight_g <= 0
   OR product_length_cm IS NULL OR product_length_cm <= 0
   OR product_height_cm IS NULL OR product_height_cm <= 0
   OR product_width_cm IS NULL OR product_width_cm <= 0;

-- TC020: Product Dimension Investigation
-- Purpose: Count missing, zero and negative values
-- separately for each product dimension.

SELECT
    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END)
        AS Null_Weight_Count,
    SUM(CASE WHEN product_weight_g = 0 THEN 1 ELSE 0 END)
        AS Zero_Weight_Count,
    SUM(CASE WHEN product_weight_g < 0 THEN 1 ELSE 0 END)
        AS Negative_Weight_Count,

    SUM(CASE WHEN product_length_cm IS NULL THEN 1 ELSE 0 END)
        AS Null_Length_Count,
    SUM(CASE WHEN product_length_cm = 0 THEN 1 ELSE 0 END)
        AS Zero_Length_Count,
    SUM(CASE WHEN product_length_cm < 0 THEN 1 ELSE 0 END)
        AS Negative_Length_Count,

    SUM(CASE WHEN product_height_cm IS NULL THEN 1 ELSE 0 END)
        AS Null_Height_Count,
    SUM(CASE WHEN product_height_cm = 0 THEN 1 ELSE 0 END)
        AS Zero_Height_Count,
    SUM(CASE WHEN product_height_cm < 0 THEN 1 ELSE 0 END)
        AS Negative_Height_Count,

    SUM(CASE WHEN product_width_cm IS NULL THEN 1 ELSE 0 END)
        AS Null_Width_Count,
    SUM(CASE WHEN product_width_cm = 0 THEN 1 ELSE 0 END)
        AS Zero_Width_Count,
    SUM(CASE WHEN product_width_cm < 0 THEN 1 ELSE 0 END)
        AS Negative_Width_Count
FROM Products;

-- =========================================
-- TC020: Product Dimension Validation
-- Category: Data Validation
-- Expected Result: No null or non-positive product dimensions
-- Actual Result: 6 affected products identified
-- Status: FAIL
-- =========================================


-- =========================================
-- DEF002: Missing Product Dimensions
-- Related Test Case: TC020
-- Category: Data Completeness
-- Purpose: Identify products with all dimension fields missing.
-- =========================================

SELECT
    product_id,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM Products
WHERE product_weight_g IS NULL
  AND product_length_cm IS NULL
  AND product_height_cm IS NULL
  AND product_width_cm IS NULL;

-- =========================================
-- DEF002: Defect Verification
-- Related Test Case: TC020
-- Expected Result: No products should have all dimension fields missing.
-- Actual Result: 2 products identified.
-- Status: OPEN
-- =========================================
