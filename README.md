# Retail & Omnichannel Analytics Dashboard

An end-to-end data analytics and business intelligence project built to analyze executive KPIs, inventory stockout risks, and customer geographic distribution using SQL, Star Schema data modeling, DAX, and Power BI.

## 📌 Project Architecture & Workflow

## 📐 Data Model (Star Schema)
The reporting engine is built on a Star Schema architecture:
- **Fact Table:** `Fact_Sales`
- **Dimension Tables:** `Dim_Customer`, `Dim_Date`, `Dim_Geography`, `Dim_Product`
- **Measure Group:** `_All_Measures` (Disconnected DAX folder)

## 📊 Dashboard Overview
1. **Overview:** YoY growth trends, total revenue, and high-level KPIs.
2. **Executive Dashboard:** Category, regional, and product performance breakdowns.
3. **Inventory Risk:** Days of Supply (DOS) monitoring matrix with automated high-risk stockout alerts.
4. **Customer & Geography:** Interactive US geographic sales map and customer segment tiers.

## 🛠️ Repository Structure
- `01_BRD/`: Business Requirements Document.
- `02_FRD_and_User_Stories/`: Functional Requirements & JIRA user backlog.
- `03_Process_Maps/`: System architecture and star schema diagrams.
- `04_Data_Architecture_SQL/`: SQL data transformations and warehouse scripts.
- `05_UAT_Testing/`: Requirements Traceability Matrix and test cases.
- `06_PowerBI_Dashboard/`: Core `.pbix` file and dashboard screenshots.
