-- ============================================================
-- WattWatch: Analyzing Urban Energy Consumption for Smarter Cities
-- MySQL version
-- ============================================================

-- ---------- SETUP (run once) ----------
CREATE DATABASE IF NOT EXISTS smartcity;
USE smartcity;

DROP TABLE IF EXISTS energy;
CREATE TABLE energy (
  MeterID            VARCHAR(10),
  Zone               VARCHAR(20),
  ConsumerType       VARCHAR(20),
  Date               DATE,
  EnergyConsumed_kWh DECIMAL(10,2),
  PeakUsage_kWh      DECIMAL(10,2),
  OutageMinutes      INT,
  MeterStatus        VARCHAR(10),
  TariffRate         DECIMAL(5,2)
);

-- Change the path to where YOUR csv is (use forward slashes /)
LOAD DATA LOCAL INFILE 'D:/data/SmartCityEnergy.csv'
INTO TABLE energy
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Check: should return 183000
SELECT COUNT(*) FROM energy;

-- ---------- ANALYSIS ----------

-- Q1. Total and average daily energy consumption by zone
SELECT Zone,
       ROUND(SUM(EnergyConsumed_kWh),2) AS Total_kWh,
       ROUND(AVG(EnergyConsumed_kWh),2) AS Avg_Daily_kWh_per_Meter,
       ROUND(SUM(EnergyConsumed_kWh)/COUNT(DISTINCT Date),2) AS Avg_Daily_kWh_Zone_Total
FROM energy
GROUP BY Zone
ORDER BY Total_kWh DESC;

-- Q2. Top 5 highest energy-consuming meters in each consumer type
SELECT ConsumerType, MeterID, Total_kWh FROM (
  SELECT ConsumerType, MeterID,
         ROUND(SUM(EnergyConsumed_kWh),2) AS Total_kWh,
         ROW_NUMBER() OVER (PARTITION BY ConsumerType ORDER BY SUM(EnergyConsumed_kWh) DESC) AS rn
  FROM energy
  GROUP BY ConsumerType, MeterID
) AS t
WHERE rn <= 5
ORDER BY ConsumerType, Total_kWh DESC;

-- Q2b. Total consumption by consumer type (which type uses most power)
SELECT ConsumerType,
       ROUND(SUM(EnergyConsumed_kWh),2) AS Total_kWh,
       ROUND(100.0*SUM(EnergyConsumed_kWh)/(SELECT SUM(EnergyConsumed_kWh) FROM energy),1) AS Pct_of_Total
FROM energy
GROUP BY ConsumerType
ORDER BY Total_kWh DESC;

-- Q3. Monthly trend of consumption across zones
SELECT DATE_FORMAT(Date,'%Y-%m') AS Month, Zone,
       ROUND(SUM(EnergyConsumed_kWh),2) AS Total_kWh
FROM energy
GROUP BY Month, Zone
ORDER BY Month, Zone;

-- Q4. Average cost per zone (EnergyConsumed x TariffRate)
SELECT Zone,
       ROUND(AVG(EnergyConsumed_kWh*TariffRate),2) AS Avg_Cost_per_Reading,
       ROUND(SUM(EnergyConsumed_kWh*TariffRate),2) AS Total_Cost
FROM energy
GROUP BY Zone
ORDER BY Total_Cost DESC;

-- Q5. Meters with the highest number of faults / outages
SELECT MeterID, Zone, ConsumerType,
       SUM(MeterStatus='Faulty') AS Fault_Days,
       SUM(OutageMinutes>0) AS Outage_Days,
       SUM(OutageMinutes) AS Total_Outage_Minutes
FROM energy
GROUP BY MeterID, Zone, ConsumerType
ORDER BY Fault_Days DESC, Total_Outage_Minutes DESC
LIMIT 10;

-- Q6. Zones with lowest efficiency (high usage + frequent outages)
SELECT Zone,
       ROUND(SUM(EnergyConsumed_kWh),2) AS Total_kWh,
       SUM(OutageMinutes) AS Total_Outage_Minutes,
       ROUND(SUM(OutageMinutes)/COUNT(*),2) AS Avg_Outage_Min_per_Reading,
       ROUND(100.0*SUM(MeterStatus='Faulty')/COUNT(*),2) AS Faulty_Pct,
       ROUND(SUM(OutageMinutes)*1000.0/SUM(EnergyConsumed_kWh),3) AS Outage_Min_per_1000kWh
FROM energy
GROUP BY Zone
ORDER BY Total_Outage_Minutes DESC;

-- Q7. Peak usage: weekdays vs weekends
SELECT CASE WHEN DAYOFWEEK(Date) IN (1,7) THEN 'Weekend' ELSE 'Weekday' END AS Day_Type,
       ROUND(AVG(PeakUsage_kWh),3) AS Avg_Peak_kWh,
       ROUND(MAX(PeakUsage_kWh),2) AS Max_Peak_kWh,
       ROUND(AVG(EnergyConsumed_kWh),2) AS Avg_kWh
FROM energy
GROUP BY Day_Type;

-- Q7b. Peak usage by day of week
SELECT DAYNAME(Date) AS Day_Name,
       ROUND(AVG(PeakUsage_kWh),3) AS Avg_Peak_kWh
FROM energy
GROUP BY DAYOFWEEK(Date), DAYNAME(Date)
ORDER BY DAYOFWEEK(Date);

-- KPI summary
SELECT ROUND(SUM(EnergyConsumed_kWh),0) AS Total_Consumption_kWh,
       ROUND(AVG(PeakUsage_kWh),2) AS Avg_Peak_Usage_kWh,
       SUM(OutageMinutes) AS Total_Outage_Minutes,
       ROUND(SUM(EnergyConsumed_kWh*TariffRate),0) AS Total_Estimated_Cost
FROM energy;