CREATE DATABASE IF NOT EXISTS banking_project;

USE banking_project;

USE banking_project;

SELECT DATABASE();

USE banking_project;

SELECT DATABASE();

USE banking_project;

CREATE TABLE banking_transactions (
    TransactionID VARCHAR(30) PRIMARY KEY,
    CustomerID VARCHAR(30),
    CustomerDOB DATE,
    CustGender VARCHAR(10),
    CustLocation VARCHAR(255),
    CustAccountBalance BIGINT,
    TransactionDate DATE,
    TransactionTime TIME,
    TransactionAmount BIGINT,
    Age INT,
    Monthly_income BIGINT,
    Monthly_expense BIGINT,
    Saving BIGINT,
    Trip_Count INT,
    Travel_Spend DECIMAL(15,2),
    Loan_Status VARCHAR(20),
    EMI_Amount BIGINT,
    Income_Level VARCHAR(20),
    Travel_Type VARCHAR(30),
    Card_Type VARCHAR(30),
    Transaction_Hour INT,
    Age_Group VARCHAR(20)
);

SHOW TABLES;

SHOW VARIABLES LIKE 'secure_file_priv';

SHOW VARIABLES LIKE 'local_infile';

SHOW VARIABLES LIKE 'local_infile';

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Banking_Python_Final.csv'
INTO TABLE banking_project.banking_transactions
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
TransactionID,
CustomerID,
@dob,
CustGender,
CustLocation,
CustAccountBalance,
TransactionDate,
@txn_time,
TransactionAmount,
@age,
Monthly_income,
Monthly_expense,
Saving,
@trip_count,
@travel_spend,
Loan_Status,
EMI_Amount,
Income_Level,
@travel_type,
Card_Type,
Transaction_Hour,
@age_group
)
SET
CustomerDOB = NULLIF(@dob, ''),
TransactionTime = SUBSTRING_INDEX(@txn_time, ' ', -1),
Age = NULLIF(@age, ''),
Trip_Count = NULLIF(@trip_count, ''),
Travel_Spend = NULLIF(@travel_spend, ''),
Travel_Type = NULLIF(@travel_type, ''),
Age_Group = NULLIF(@age_group, '');

SELECT COUNT(*) AS Total_Records
FROM banking_project.banking_transactions;

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT TransactionID) AS Unique_Transactions,
    COUNT(DISTINCT CustomerID) AS Unique_Customers
FROM banking_project.banking_transactions;

SELECT
    COUNT(*) - COUNT(CustomerDOB) AS Missing_DOB,
    COUNT(*) - COUNT(Age) AS Missing_Age,
    COUNT(*) - COUNT(Trip_Count) AS Missing_Trip,
    COUNT(*) - COUNT(Travel_Spend) AS Missing_Travel_Spend,
    COUNT(*) - COUNT(Travel_Type) AS Missing_Travel_Type,
    COUNT(*) - COUNT(Age_Group) AS Missing_Age_Group
FROM banking_project.banking_transactions;

SELECT
    SUM(CustAccountBalance < 0) AS Negative_Balance,
    SUM(TransactionAmount < 0) AS Negative_Amount,
    SUM(CustAccountBalance = 0) AS Zero_Balance,
    SUM(TransactionAmount = 0) AS Zero_Amount
FROM banking_project.banking_transactions;

SELECT
    MIN(TransactionDate) AS Start_Date,
    MAX(TransactionDate) AS End_Date,
    MIN(TransactionTime) AS Min_Time,
    MAX(TransactionTime) AS Max_Time,
    MIN(Transaction_Hour) AS Min_Hour,
    MAX(Transaction_Hour) AS Max_Hour
FROM banking_project.banking_transactions;

SELECT
    MIN(Age) AS Min_Age,
    MAX(Age) AS Max_Age,
    MIN(Trip_Count) AS Min_Trip,
    MAX(Trip_Count) AS Max_Trip,
    MIN(Travel_Spend) AS Min_Spend,
    MAX(Travel_Spend) AS Max_Spend,
    SUM(HOUR(TransactionTime) <> Transaction_Hour)
        AS Hour_Mismatch
FROM banking_project.banking_transactions;

SELECT
    COUNT(*) AS Total_Transactions,
    COUNT(DISTINCT CustomerID) AS Total_Customers,
    SUM(TransactionAmount) AS Total_Amount,
    ROUND(AVG(TransactionAmount), 2) AS Avg_Transaction,
    ROUND(AVG(CustAccountBalance), 2) AS Avg_Balance
FROM banking_project.banking_transactions;

SELECT
    CustGender,
    COUNT(DISTINCT CustomerID) AS Total_Customers,
    COUNT(*) AS Total_Transactions,
    SUM(TransactionAmount) AS Total_Amount,
    ROUND(AVG(TransactionAmount), 2) AS Avg_Transaction
FROM banking_project.banking_transactions
GROUP BY CustGender
ORDER BY Total_Transactions DESC;

SELECT
    Age_Group,
    COUNT(DISTINCT CustomerID) AS Total_Customers,
    COUNT(*) AS Total_Transactions,
    SUM(TransactionAmount) AS Total_Amount,
    ROUND(AVG(TransactionAmount), 2) AS Avg_Transaction,
    ROUND(AVG(CustAccountBalance), 2) AS Avg_Balance
FROM banking_project.banking_transactions
WHERE Age_Group IS NOT NULL
GROUP BY Age_Group
ORDER BY Total_Transactions DESC;

SELECT
    CustLocation,
    COUNT(DISTINCT CustomerID) AS Total_Customers,
    COUNT(*) AS Total_Transactions,
    SUM(TransactionAmount) AS Total_Amount,
    ROUND(AVG(TransactionAmount), 2) AS Avg_Transaction
FROM banking_project.banking_transactions
WHERE CustLocation <> 'Review Required'
GROUP BY CustLocation
ORDER BY Total_Transactions DESC
LIMIT 10;

SELECT
    DATE_FORMAT(TransactionDate, '%Y-%m') AS Transaction_Month,
    COUNT(*) AS Total_Transactions,
    COUNT(DISTINCT CustomerID) AS Total_Customers,
    SUM(TransactionAmount) AS Total_Amount,
    ROUND(AVG(TransactionAmount), 2) AS Avg_Transaction
FROM banking_project.banking_transactions
GROUP BY Transaction_Month
ORDER BY Transaction_Month;

SELECT
    Transaction_Hour,
    COUNT(*) AS Total_Transactions,
    SUM(TransactionAmount) AS Total_Amount,
    ROUND(AVG(TransactionAmount), 2) AS Avg_Transaction
FROM banking_project.banking_transactions
GROUP BY Transaction_Hour
ORDER BY Total_Transactions DESC;

SELECT
    CustomerID,
    COUNT(*) AS Total_Transactions,
    SUM(TransactionAmount) AS Total_Spending,
    ROUND(AVG(TransactionAmount), 2) AS Avg_Transaction
FROM banking_project.banking_transactions
GROUP BY CustomerID
ORDER BY Total_Spending DESC
LIMIT 10;

SELECT
    CustomerID,
    COUNT(*) AS Total_Transactions,
    SUM(TransactionAmount) AS Total_Amount,
    ROUND(AVG(TransactionAmount), 2) AS Avg_Transaction
FROM banking_project.banking_transactions
GROUP BY CustomerID
ORDER BY Total_Transactions DESC, Total_Amount DESC
LIMIT 10;

SELECT
    CASE
        WHEN Total_Transactions = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS Customer_Type,
    COUNT(*) AS Total_Customers
FROM (
    SELECT
        CustomerID,
        COUNT(*) AS Total_Transactions
    FROM banking_project.banking_transactions
    GROUP BY CustomerID
) AS Customer_Summary
GROUP BY Customer_Type;

SELECT
    Total_Transactions AS Transaction_Frequency,
    COUNT(*) AS Total_Customers
FROM (
    SELECT
        CustomerID,
        COUNT(*) AS Total_Transactions
    FROM banking_project.banking_transactions
    GROUP BY CustomerID
) AS Customer_Summary
GROUP BY Total_Transactions
ORDER BY Transaction_Frequency;

SELECT
    CustomerID,
    COUNT(*) AS Total_Transactions,
    ROUND(AVG(CustAccountBalance), 2) AS Avg_Balance,
    SUM(TransactionAmount) AS Total_Amount
FROM banking_project.banking_transactions
GROUP BY CustomerID
ORDER BY Avg_Balance DESC
LIMIT 10;

SELECT
    CustAccountBalance,
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT CustomerID) AS Total_Customers
FROM banking_project.banking_transactions
WHERE CustAccountBalance >= 10000000
GROUP BY CustAccountBalance
ORDER BY CustAccountBalance DESC
LIMIT 10;

SELECT COUNT(*) AS Gender_Mismatch_Customers
FROM (
    SELECT CustomerID
    FROM banking_project.banking_transactions
    GROUP BY CustomerID
    HAVING COUNT(DISTINCT CustGender) > 1
) AS Gender_Check;

SELECT
    Gender_Values,
    COUNT(*) AS Total_Customers
FROM (
    SELECT
        CustomerID,
        GROUP_CONCAT(DISTINCT CustGender
                     ORDER BY CustGender) AS Gender_Values
    FROM banking_project.banking_transactions
    GROUP BY CustomerID
    HAVING COUNT(DISTINCT CustGender) > 1
) AS Gender_Check
GROUP BY Gender_Values;

WITH Customer_Summary AS (
    SELECT
        CustomerID,
        COUNT(*) AS Total_Transactions,
        SUM(TransactionAmount) AS Total_Amount
    FROM banking_project.banking_transactions
    GROUP BY CustomerID
)
SELECT
    CustomerID,
    Total_Transactions,
    Total_Amount,
    DENSE_RANK() OVER (
        ORDER BY Total_Amount DESC
    ) AS Customer_Rank
FROM Customer_Summary
ORDER BY Customer_Rank, CustomerID
LIMIT 10;

WITH Monthly_Summary AS (
    SELECT
        DATE_FORMAT(TransactionDate, '%Y-%m') AS Month,
        SUM(TransactionAmount) AS Total_Amount
    FROM banking_project.banking_transactions
    GROUP BY Month
),
Monthly_Comparison AS (
    SELECT
        Month,
        Total_Amount,
        LAG(Total_Amount) OVER (
            ORDER BY Month
        ) AS Previous_Month_Amount
    FROM Monthly_Summary
)
SELECT
    Month,
    Total_Amount,
    Previous_Month_Amount,
    ROUND(
        (Total_Amount - Previous_Month_Amount)
        / NULLIF(Previous_Month_Amount, 0) * 100,
        2
    ) AS Growth_Percentage
FROM Monthly_Comparison
ORDER BY Month;

WITH Monthly_Summary AS (
    SELECT
        DATE_FORMAT(TransactionDate, '%Y-%m') AS Month,
        SUM(TransactionAmount) AS Total_Amount
    FROM banking_project.banking_transactions
    GROUP BY Month
)
SELECT
    Month,
    Total_Amount,
    SUM(Total_Amount) OVER (
        ORDER BY Month
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS Running_Total
FROM Monthly_Summary
ORDER BY Month;

SELECT
    CustomerID,
    DATEDIFF(
        '2016-10-22',
        MAX(TransactionDate)
    ) AS Recency,
    COUNT(*) AS Frequency,
    SUM(TransactionAmount) AS Monetary
FROM banking_project.banking_transactions
GROUP BY CustomerID
ORDER BY Monetary DESC
LIMIT 10;

CREATE OR REPLACE VIEW banking_project.customer_segmentation AS
SELECT
    CustomerID,
    DATEDIFF('2016-10-22',
        MAX(TransactionDate)) AS Recency,
    COUNT(*) AS Frequency,
    SUM(TransactionAmount) AS Monetary,
    ROUND(AVG(CustAccountBalance), 2) AS Avg_Balance
FROM banking_project.banking_transactions
GROUP BY CustomerID;

SELECT COUNT(*) AS Total_Customers
FROM banking_project.customer_segmentation;

SELECT *
FROM banking_project.customer_segmentation
LIMIT 10;

SELECT
    CASE
        WHEN Monetary >= 10000 THEN 'High Value'
        WHEN Monetary >= 2000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS Customer_Value,
    COUNT(*) AS Total_Customers,
    SUM(Monetary) AS Total_Amount,
    ROUND(AVG(Monetary), 2) AS Avg_Amount
FROM banking_project.customer_segmentation
GROUP BY Customer_Value
ORDER BY Total_Amount DESC;

SELECT
    CASE
        WHEN Monetary >= 10000 THEN 'Premium Rewards'
        WHEN Monetary >= 2000 THEN 'Cashback Offers'
        ELSE 'Transaction Rewards'
    END AS Recommended_Offer,
    COUNT(*) AS Total_Customers
FROM banking_project.customer_segmentation
GROUP BY Recommended_Offer
ORDER BY Total_Customers DESC;
