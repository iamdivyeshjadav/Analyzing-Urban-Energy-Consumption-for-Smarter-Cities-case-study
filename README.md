<div align="center">

# -- ! WattWatch: Urban Energy Consumption Analysis ! --
### *SQL Analysis & Excel Dashboard for Smarter City Energy Management*

[![MySQL](https://img.shields.io/badge/MySQL-8.0%2B-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com/)
[![SQL](https://img.shields.io/badge/SQL-Window%20Functions%20%26%20Aggregations-F29111?style=for-the-badge&logo=databricks&logoColor=white)](https://dev.mysql.com/doc/)
[![Excel](https://img.shields.io/badge/Excel-Dashboard%20%26%20Charts-217346?style=for-the-badge&logo=microsoftexcel&logoColor=white)](https://www.microsoft.com/en-us/microsoft-365/excel)
[![Domain](https://img.shields.io/badge/Domain-Smart%20City%20Energy-FFC107?style=for-the-badge&logo=googleanalytics&logoColor=black)](https://www.mysql.com/)

<br/>

> *"You can't save what you don't measure — every kilowatt-hour tells a story."*

</div>

---

## 📋 Table of Contents

- [📌 Overview](#-overview)
- [🎯 Problem Statement](#-problem-statement)
- [✨ Key Features](#-key-features)
- [🏗️ Project Structure](#️-project-structure)
- [🔄 Project Workflow](#-project-workflow)
- [🗄️ Part A — SQL Analysis](#️-part-a--sql-analysis)
- [📊 Part B — Excel Dashboard](#-part-b--excel-dashboard)
- [🛠️ Tech Stack](#️-tech-stack)
- [📈 Results & Insights](#-results--insights)
- [🏆 Advantages](#-advantages)
- [📄 License](#-license)
- [👤 Author](#-author)
- [🙏 Acknowledgements](#-acknowledgements)

---

## 📌 Overview

**WattWatch: Analyzing Urban Energy Consumption for Smarter Cities** is a business case study that analyzes one year (January to December 2024) of smart-meter data from **500 meters** across **5 city zones**. The data has **183,000 daily readings** covering energy use, peak demand, outage minutes, meter status and tariff rate. The project answers business questions with **MySQL**, then presents the results in an **Excel dashboard** with KPI cards, a zone heatmap and four charts.

This project is designed to:
- Find which **zones** and **consumer types** use the most energy
- Detect **unreliable zones** and **faulty meters** using outage and fault data
- Compare **weekday vs weekend** peak demand and **seasonal** patterns
- Estimate **billing** by zone using consumption and tariff
- Turn data into **actionable recommendations** for a city energy team

---

## 🎯 Problem Statement

> **Objective:** Use smart-meter data to find where energy is used, where the grid is unreliable, and what actions the city should take.

A city energy department needs to know which zones to prioritise for energy audits, which meters need repair, and when demand peaks. The analysis is built on one table, `energy`, loaded from `SmartCityEnergy.csv`.

| 📂 Column | 📄 Type | 🔍 Description |
|-----------|---------|----------------|
| MeterID | VARCHAR(10) | Unique meter identifier (M0001 to M0500) |
| Zone | VARCHAR(20) | North, South, East, West or Central |
| ConsumerType | VARCHAR(20) | Residential, Commercial or Industrial |
| Date | DATE | Reading date (1 Jan 2024 to 31 Dec 2024) |
| EnergyConsumed_kWh | DECIMAL(10,2) | Energy used that day |
| PeakUsage_kWh | DECIMAL(10,2) | Peak usage that day |
| OutageMinutes | INT | Minutes of outage that day |
| MeterStatus | VARCHAR(10) | Active or Faulty |
| TariffRate | DECIMAL(5,2) | Rate per kWh in Rs |

The dataset has **183,000 rows** (500 meters × 366 days) and no missing values.

---

## ✨ Key Features

| Feature | Description |
|--------|-------------|
| 🗄️ **Complete SQL Script** | One MySQL file with setup, data load and 9 analysis queries |
| 🪟 **Window Functions** | `ROW_NUMBER() OVER (PARTITION BY ...)` for top 5 meters per consumer type |
| 📅 **Date Functions** | `DATE_FORMAT`, `DAYOFWEEK`, `DAYNAME` for monthly and weekday analysis |
| 🔢 **Conditional Aggregation** | `SUM(MeterStatus='Faulty')` and `CASE WHEN` for fault and weekend logic |
| 📊 **Excel Dashboard** | 4 KPI cards, a colour-scaled zone table and 4 charts |
| 🗂️ **Result Sheets** | Each SQL query result stored in its own sheet |
| 📋 **Summary Table** | Month × Zone × Consumer Type table (180 rows) for pivoting |
| 💡 **Findings Report** | 7 insights, each with a recommended action |

---

## 🏗️ Project Structure

```
📦 wattwatch-energy-analysis/
│
├── 📄 SmartCityEnergy.csv        ← Dataset (183,000 daily meter readings)
├── 📄 SmartCity_SQL.sql          ← MySQL setup + analysis queries
├── 📄 WattWatchDashboard.xlsx    ← Excel dashboard, query results and summary data
├── 📄 EnergyFindings.txt         ← 7 key findings with recommended actions
│
└── 📄 README.md                  ← Project documentation
```

---

## 🔄 Project Workflow

```
SmartCityEnergy.csv  (183,000 rows)
      │
      ▼
┌─────────────────────────────┐
│   Load into MySQL           │  ← CREATE TABLE + LOAD DATA LOCAL INFILE
└────────────┬────────────────┘
             │
             ▼
┌─────────────────────────────┐
│   Run SQL Queries           │  ← Q1 to Q7b + KPI summary
└────────────┬────────────────┘
             │
             ▼
┌─────────────────────────────┐
│   Export Results to Excel   │  ← One sheet per query + Summary_Data
└────────────┬────────────────┘
             │
             ▼
┌─────────────────────────────┐
│   Build Dashboard           │  ← KPI cards + heatmap + 4 charts
└────────────┬────────────────┘
             │
             ▼
   Write Findings & Actions ✅
```

---

## 🗄️ Part A — SQL Analysis

### 📝 1. Setup

```sql
CREATE DATABASE IF NOT EXISTS smartcity;
USE smartcity;
-- CREATE TABLE energy (...);

LOAD DATA LOCAL INFILE 'D:/data/SmartCityEnergy.csv'
INTO TABLE energy
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM energy;   -- should return 183000
```

> Change the file path to where your CSV is saved, and use forward slashes. `LOCAL INFILE` must be enabled in your MySQL client and server.

---

### 🗺️ 2. Queries — Overview

| Query | Question | Technique Used |
|-------|----------|----------------|
| **Q1** | Total and average daily energy by zone | `GROUP BY`, `SUM`, `AVG`, `COUNT(DISTINCT)` |
| **Q2** | Top 5 energy-consuming meters per consumer type | `ROW_NUMBER() OVER (PARTITION BY ...)` in a subquery |
| **Q2b** | Which consumer type uses the most power | Percentage share with a scalar subquery |
| **Q3** | Monthly consumption trend across zones | `DATE_FORMAT(Date,'%Y-%m')`, `GROUP BY` month and zone |
| **Q4** | Average and total cost per zone | `SUM(EnergyConsumed_kWh * TariffRate)` |
| **Q5** | Meters with the most faults and outages | `SUM(MeterStatus='Faulty')`, `SUM(OutageMinutes>0)`, `LIMIT 10` |
| **Q6** | Least efficient zones (high usage + outages) | Outage minutes per 1,000 kWh and faulty % |
| **Q7** | Peak usage on weekdays vs weekends | `CASE WHEN DAYOFWEEK(Date) IN (1,7)` |
| **Q7b** | Peak usage by day of week | `DAYNAME`, `DAYOFWEEK` |
| **KPI** | Total consumption, avg peak, outage minutes, estimated cost | Single-row summary |

---

### 🪟 3. Example — Top 5 Meters per Consumer Type

> Ranks meters inside each consumer type and keeps the top 5.

**Logic:**
```sql
SELECT ConsumerType, MeterID, Total_kWh FROM (
  SELECT ConsumerType, MeterID,
         ROUND(SUM(EnergyConsumed_kWh),2) AS Total_kWh,
         ROW_NUMBER() OVER (PARTITION BY ConsumerType
                            ORDER BY SUM(EnergyConsumed_kWh) DESC) AS rn
  FROM energy
  GROUP BY ConsumerType, MeterID
) AS t
WHERE rn <= 5
ORDER BY ConsumerType, Total_kWh DESC;
```

**Key Concepts Used:**

| Concept | Detail |
|---------|--------|
| 🪟 Window Function | `ROW_NUMBER()` restarts for every consumer type |
| 🧱 Subquery | Needed because `rn` can't be filtered in the same `SELECT` |
| 🔢 Aggregation | `SUM()` per meter before ranking |

**Sample Output (top 2 per type):**
```
Commercial   M0492   43,520.07
Commercial   M0102   41,201.20
Industrial   M0439   118,213.67
Industrial   M0481   117,693.74
Residential  M0087   13,145.38
Residential  M0242   12,934.62
```

---

### ⚡ 4. Example — Zone Efficiency

> Compares zones by outage minutes relative to energy used.

**Logic:**
```sql
SELECT Zone,
       ROUND(SUM(EnergyConsumed_kWh),2) AS Total_kWh,
       SUM(OutageMinutes) AS Total_Outage_Minutes,
       ROUND(SUM(OutageMinutes)*1000.0/SUM(EnergyConsumed_kWh),3) AS Outage_Min_per_1000kWh
FROM energy
GROUP BY Zone
ORDER BY Total_Outage_Minutes DESC;
```

**Sample Output:**
```
Zone     Total_kWh      Outage_Minutes   Outage_Min_per_1000kWh
West     2,741,717.07   456,222          166.4
North    2,868,461.94   245,406          85.6
East     2,563,930.89   233,359          91.0
Central  2,096,823.88   195,888          93.4
South    1,743,014.68   140,818          80.8
```

---

## 📊 Part B — Excel Dashboard

## 📸 Dashboard Preview

<div align="center">

<img src="Dashboard.png" alt="WattWatch Dashboard" width="90%"/>

</div>

### 🖥️ 5. Dashboard Sheet

The **Dashboard** sheet, titled *"WattWatch – Urban Energy Consumption Dashboard (2024)"*, shows four KPI cards, a colour-scaled zone table and four charts.

| Visual | Type | Data Used |
|--------|------|-----------|
| 🔢 Total Consumption | KPI Card | 12,013,948 kWh |
| 🔢 Avg Peak Usage | KPI Card | 8.24 kWh |
| 🔢 Total Outage Minutes | KPI Card | 1,271,693 |
| 🔢 Total Estimated Cost | KPI Card | Rs 103,215,813 |
| 🌡️ Energy Use by Zone (heatmap) | Table with colour scales | Total kWh and outage minutes per zone |
| 📊 Total kWh by Zone | Bar Chart | `Q1_Zone` |
| 📊 Energy Usage by Consumer Type | Bar Chart | `Q2b_Type` |
| 📈 Monthly kWh Trend by Zone | Line Chart | `Monthly_Pivot` |
| 📊 Avg Peak Usage by Day of Week | Bar Chart | `Q7b_DayOfWeek` |

---

### 🗂️ 6. Workbook Sheets

| Sheet | Content |
|-------|---------|
| `Dashboard` | KPI cards, zone heatmap and 4 charts |
| `Q1_Zone` | Energy by zone |
| `Q2_Top5` | Top 5 meters per consumer type |
| `Q2b_Type` | Energy by consumer type |
| `Q3_Monthly` | Monthly energy by zone |
| `Q4_Cost` | Cost by zone |
| `Q5_Faults` | Top 10 meters by fault days |
| `Q6_Efficiency` | Zone efficiency metrics |
| `Q7_WeekdayWeekend` | Weekday vs weekend peak |
| `Q7b_DayOfWeek` | Peak by day of week |
| `Summary_Data` | Month × Zone × Consumer Type table (`SummaryData`) |
| `Monthly_Pivot` | Month × Zone matrix feeding the trend chart |

---

## 🛠️ Tech Stack

| Tool | Version | Purpose |
|------|---------|---------|
| 🐬 **MySQL** | 8.0+ | Data storage and analysis (window functions need 8.0+) |
| 🧮 **SQL** | Built-in | Aggregations, window functions, date functions, conditional logic |
| 📗 **Microsoft Excel** | Any recent | Dashboard, charts, conditional formatting |
| 📄 **CSV** | — | Source dataset (183,000 rows) |
| 📝 **Text Report** | — | Findings and recommended actions |

---

## 📈 Results & Insights

| # | Finding | Recommended Action |
|---|---------|--------------------|
| 1️⃣ | **Hotspot zones:** North (2.87M kWh) and West (2.74M kWh) use the most energy; South uses the least (1.74M kWh) | Prioritise North and West for demand-response programs and energy audits |
| 2️⃣ | **West is the least reliable zone:** 456,222 outage minutes (36% of the city total) and 166 minutes per 1,000 kWh, about double the other zones (81–93) | Inspect West grid, transformers and feeders first |
| 3️⃣ | **Industrial users dominate:** 46.9% of energy from about 13% of meters, then Commercial (32.3%) and Residential (20.8%) | Offer off-peak tariffs and efficiency incentives to industrial users |
| 4️⃣ | **Weekdays peak higher:** average peak 8.85 kWh vs 6.71 kWh on weekends (about 32% higher), flat from Monday to Friday | Use time-of-use pricing on weekdays; plan maintenance on weekends |
| 5️⃣ | **Seasonal pattern:** consumption peaks in May to July (about 1.12–1.14M kWh a month) and is lowest in February (0.89M kWh) | Prepare extra supply capacity before summer |
| 6️⃣ | **Faulty meters:** meters such as M0433, M0110 and M0387 report Faulty status on 220+ days; the worst also have the most outage minutes | Replace or recalibrate them, since faulty meters distort billing |
| 7️⃣ | **Billing:** estimated billing is Rs 103.2M for the year, and North and West generate 47% of it | Protect revenue by fixing faulty meters in these zones first |

---

## 🏆 Advantages

| Advantage | Detail |
|-----------|--------|
| 🎓 **Business Focused** | Every query ends in a recommended action, not just a table |
| 🔄 **Reproducible** | One SQL script rebuilds every result from the CSV |
| 🪟 **Advanced SQL** | Uses window functions, subqueries and conditional aggregation |
| 📊 **Clear Dashboard** | KPI cards, heatmap and charts readable at a glance |
| 🗂️ **Traceable** | Each dashboard chart links to a named query sheet |
| 🧪 **Extensible** | Easy to add queries or a Power BI version of the dashboard |
| 🖥️ **Lightweight** | Needs only MySQL and Excel |
| 🛡️ **Clean Data** | No missing values in the dataset |

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for full details.

```
MIT License — Free to use, modify, and distribute with attribution.
```

---

## 👤 Author

<div align="center">

### Divyesh Jadav

[![GitHub](https://img.shields.io/badge/GitHub-iamdivyeshjadav-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/iamdivyeshjadav)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/iamdivyeshjadav/)

> *"Every dashboard starts with a question — and ends with a better decision."*

**🎓 Role:** Data Analyst | SQL & Excel Enthusiast \
**📍 Location:** India\
**🛠️ Skills:** SQL · MySQL · Excel · Data Analysis · Dashboard Design

</div>

---

## 🙏 Acknowledgements

Special thanks to the following resources and communities that made this project possible:

- 📚 [MySQL Documentation](https://dev.mysql.com/doc/) — Official MySQL reference
- 🪟 [MySQL Window Functions](https://dev.mysql.com/doc/refman/8.0/en/window-functions.html) — `ROW_NUMBER()` and `OVER` clauses
- 🧮 [W3Schools SQL](https://www.w3schools.com/sql/) — Beginner SQL reference
- 📗 [Microsoft Excel Support](https://support.microsoft.com/excel) — Charts and conditional formatting
- 💬 [Stack Overflow Community](https://stackoverflow.com/) — Problem-solving support
- 📖 [Kaggle Learn](https://www.kaggle.com/learn) — SQL and data analysis courses

---

<div align="center">

---

*Made with ❤️ and ☕ — Last updated: 9 December, 2026*

</div>
