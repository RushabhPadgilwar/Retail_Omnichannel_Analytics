-- ===============================================================================
-- PROJECT: Enterprise Omnichannel Retail Analytics & Inventory Platform
-- FILE: Data_Warehouse_Transformations.sql
-- AUTHOR: Rushabh Padgilwar (Lead Business Analyst)
-- DESCRIPTION: Database creation, Star Schema table definitions, and SQL RFM Analysis
-- ===============================================================================

-- STEP 1: CREATE ENTERPRISE DATA WAREHOUSE DATABASE
CREATE DATABASE Retail_Omnichannel_DW;
GO
USE Retail_Omnichannel_DW;
GO

-- STEP 2: CREATE DIMENSION TABLES (STAR SCHEMA)

-- Dim_Date
CREATE TABLE Dim_Date (
    Date_Key INT PRIMARY KEY,
    Full_Date DATE NOT NULL,
    Year INT NOT NULL,
    Quarter INT NOT NULL,
    Month_Number INT NOT NULL,
    Month_Name VARCHAR(20) NOT NULL,
    Day_Of_Week VARCHAR(20) NOT NULL
);

-- Dim_Customer
CREATE TABLE Dim_Customer (
    Customer_ID VARCHAR(50) PRIMARY KEY,
    Customer_Name VARCHAR(100) NOT NULL,
    Customer_Segment VARCHAR(50) NOT NULL,
    City VARCHAR(50) NOT NULL,
    State VARCHAR(50) NOT NULL,
    Country VARCHAR(50) NOT NULL
);

-- Dim_Product
CREATE TABLE Dim_Product (
    Product_ID VARCHAR(50) PRIMARY KEY,
    Product_Name VARCHAR(255) NOT NULL,
    Category VARCHAR(50) NOT NULL,
    Sub_Category VARCHAR(50) NOT NULL,
    Unit_Cost DECIMAL(18,2) NOT NULL,
    Current_Stock_Level INT NOT NULL
);

-- Dim_Store_Geography
CREATE TABLE Dim_Store_Geography (
    Store_ID VARCHAR(50) PRIMARY KEY,
    Store_Name VARCHAR(100) NOT NULL,
    Region VARCHAR(50) NOT NULL,
    State VARCHAR(50) NOT NULL,
    City VARCHAR(50) NOT NULL
);

-- Dim_Sales_Channel
CREATE TABLE Dim_Sales_Channel (
    Channel_ID VARCHAR(20) PRIMARY KEY,
    Channel_Name VARCHAR(50) NOT NULL -- POS (Store), E-Commerce, Mobile App
);


-- STEP 3: CREATE FACT TABLE

CREATE TABLE Fact_Omnichannel_Sales (
    Order_ID VARCHAR(50) NOT NULL,
    Customer_ID VARCHAR(50) NOT NULL FOREIGN KEY REFERENCES Dim_Customer(Customer_ID),
    Product_ID VARCHAR(50) NOT NULL FOREIGN KEY REFERENCES Dim_Product(Product_ID),
    Store_ID VARCHAR(50) NOT NULL FOREIGN KEY REFERENCES Dim_Store_Geography(Store_ID),
    Order_Date_Key INT NOT NULL FOREIGN KEY REFERENCES Dim_Date(Date_Key),
    Channel_ID VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES Dim_Sales_Channel(Channel_ID),
    Order_Date DATE NOT NULL,
    Sales_Amount DECIMAL(18,2) NOT NULL,
    Profit_Amount DECIMAL(18,2) NOT NULL,
    Discount_Amount DECIMAL(18,2) DEFAULT 0.00,
    Quantity_Sold INT NOT NULL
);


-- STEP 4: ADVANCED BUSINESS ANALYTICS (RFM CUSTOMER SEGMENTATION QUERY)

WITH Customer_Aggregates AS (
    SELECT 
        Customer_ID,
        DATEDIFF(DAY, MAX(Order_Date), '2026-08-01') AS Recency_Days,
        COUNT(DISTINCT Order_ID) AS Frequency,
        SUM(Sales_Amount) AS Monetary_Value
    FROM Fact_Omnichannel_Sales
    GROUP BY Customer_ID
),
RFM_Scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY Recency_Days DESC) AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary_Value ASC) AS M_Score
    FROM Customer_Aggregates
)
SELECT 
    Customer_ID,
    Recency_Days,
    Frequency,
    Monetary_Value,
    R_Score,
    F_Score,
    M_Score,
    CASE 
        WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4 THEN 'Champions / VIP'
        WHEN F_Score >= 3 AND M_Score >= 3 THEN 'Loyal Customers'
        WHEN R_Score <= 2 AND F_Score >= 3 THEN 'At-Risk / Need Attention'
        ELSE 'One-Time Shoppers'
    END AS RFM_Customer_Segment
FROM RFM_Scores;