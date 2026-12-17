
CREATE DATABASE  project_telco;
USE project_telco;


CREATE TABLE telco_raw (
  customerID VARCHAR(20), gender VARCHAR(10), SeniorCitizen VARCHAR(5),
  Partner VARCHAR(5), Dependents VARCHAR(5), tenure VARCHAR(10),
  PhoneService VARCHAR(5), MultipleLines VARCHAR(30), InternetService VARCHAR(30),
  OnlineSecurity VARCHAR(30), OnlineBackup VARCHAR(30), DeviceProtection VARCHAR(30),
  TechSupport VARCHAR(30), StreamingTV VARCHAR(30), StreamingMovies VARCHAR(30),
  Contract VARCHAR(30), PaperlessBilling VARCHAR(5), PaymentMethod VARCHAR(40),
  MonthlyCharges VARCHAR(15), TotalCharges VARCHAR(15), Churn VARCHAR(5)
);


SELECT COUNT(*) AS row_count FROM telco_raw;


DESCRIBE telco_raw;
SELECT * FROM telco_raw LIMIT 10;
SELECT MIN(tenure+0), MAX(tenure+0), AVG(tenure+0),
       MIN(MonthlyCharges+0), MAX(MonthlyCharges+0), AVG(MonthlyCharges+0) FROM telco_raw;
SELECT Contract, COUNT(*) FROM telco_raw GROUP BY Contract ORDER BY COUNT(*) DESC;
SELECT InternetService, COUNT(*) FROM telco_raw GROUP BY InternetService ORDER BY COUNT(*) DESC;
SELECT Churn, COUNT(*) FROM telco_raw GROUP BY Churn;


SET SQL_SAFE_UPDATES = 0;


SELECT COUNT(*) AS blank_total_before FROM telco_raw WHERE TRIM(TotalCharges) = '';

UPDATE telco_raw SET TotalCharges = '0' WHERE TRIM(TotalCharges) = '';
SELECT COUNT(*) AS blank_total_after FROM telco_raw WHERE TRIM(TotalCharges) = '';


SELECT customerID, COUNT(*) FROM telco_raw GROUP BY customerID HAVING COUNT(*) > 1;


UPDATE telco_raw SET
  customerID = TRIM(customerID), Contract = TRIM(Contract), PaymentMethod = TRIM(PaymentMethod),
  InternetService = TRIM(InternetService), Churn = TRIM(Churn);
SELECT OnlineSecurity, COUNT(*) FROM telco_raw GROUP BY OnlineSecurity;       
UPDATE telco_raw SET
  OnlineSecurity   = IF(OnlineSecurity   = 'No internet service', 'No', OnlineSecurity),
  OnlineBackup     = IF(OnlineBackup     = 'No internet service', 'No', OnlineBackup),
  DeviceProtection = IF(DeviceProtection = 'No internet service', 'No', DeviceProtection),
  TechSupport      = IF(TechSupport      = 'No internet service', 'No', TechSupport),
  StreamingTV      = IF(StreamingTV      = 'No internet service', 'No', StreamingTV),
  StreamingMovies  = IF(StreamingMovies  = 'No internet service', 'No', StreamingMovies),
  MultipleLines    = IF(MultipleLines    = 'No phone service',    'No', MultipleLines);
SELECT OnlineSecurity, COUNT(*) FROM telco_raw GROUP BY OnlineSecurity;       


ALTER TABLE telco_raw
  MODIFY SeniorCitizen INT, MODIFY tenure INT,
  MODIFY MonthlyCharges DECIMAL(8,2), MODIFY TotalCharges DECIMAL(10,2);
ALTER TABLE telco_raw ADD PRIMARY KEY (customerID);
DESCRIBE telco_raw;


SELECT COUNT(*) AS bad_rows FROM telco_raw
WHERE MonthlyCharges <= 0 OR TotalCharges < 0 OR tenure < 0 OR tenure > 120;

-- PHASE 4: TABLES & JOINS
DROP TABLE IF EXISTS services, billing, customers;

CREATE TABLE customers AS
SELECT customerID, gender, SeniorCitizen, Partner, Dependents FROM telco_raw;
ALTER TABLE customers ADD PRIMARY KEY (customerID);

CREATE TABLE billing AS
SELECT customerID, tenure, Contract, PaperlessBilling, PaymentMethod,
       MonthlyCharges, TotalCharges, Churn FROM telco_raw;
ALTER TABLE billing ADD PRIMARY KEY (customerID);
ALTER TABLE billing ADD FOREIGN KEY (customerID) REFERENCES customers(customerID);

CREATE TABLE services AS
SELECT customerID, PhoneService, MultipleLines, InternetService, OnlineSecurity, OnlineBackup,
       DeviceProtection, TechSupport, StreamingTV, StreamingMovies FROM telco_raw;
ALTER TABLE services ADD PRIMARY KEY (customerID);
ALTER TABLE services ADD FOREIGN KEY (customerID) REFERENCES customers(customerID);

SELECT 'customers' AS tbl, COUNT(*) FROM customers
UNION ALL SELECT 'billing', COUNT(*) FROM billing
UNION ALL SELECT 'services', COUNT(*) FROM services;

-- JOIN 1 (INNER): customers + billing
SELECT c.customerID, c.gender, b.tenure, b.Contract, b.MonthlyCharges, b.Churn
FROM customers c INNER JOIN billing b ON b.customerID = c.customerID LIMIT 20;

-- JOIN 2 (LEFT): customers without a services record (expect 0 rows)
SELECT c.customerID FROM customers c
LEFT JOIN services s ON s.customerID = c.customerID
WHERE s.customerID IS NULL;

-- JOIN 3 (3 tables + GROUP BY): churn by internet type and contract
SELECT s.InternetService, b.Contract, COUNT(*) AS customers,
       ROUND(100 * AVG(b.Churn = 'Yes'), 1) AS churn_pct
FROM customers c
JOIN billing b  ON b.customerID = c.customerID
JOIN services s ON s.customerID = c.customerID
GROUP BY s.InternetService, b.Contract ORDER BY churn_pct DESC;

-- PHASE 5: USER-DEFINED FUNCTIONS
DELIMITER $$

DROP FUNCTION IF EXISTS fn_tenure_group$$
CREATE FUNCTION fn_tenure_group(p_tenure INT) RETURNS VARCHAR(20) DETERMINISTIC
BEGIN
  RETURN CASE WHEN p_tenure <= 12 THEN 'New (0-1 yr)'
              WHEN p_tenure <= 48 THEN 'Regular (1-4 yrs)'
              ELSE 'Loyal (4+ yrs)' END;
END$$

DROP FUNCTION IF EXISTS fn_churn_risk$$
CREATE FUNCTION fn_churn_risk(p_contract VARCHAR(30), p_tenure INT) RETURNS VARCHAR(10) DETERMINISTIC
BEGIN
  RETURN CASE WHEN p_contract = 'Month-to-month' AND p_tenure <= 12 THEN 'High'
              WHEN p_contract = 'Month-to-month' THEN 'Medium'
              ELSE 'Low' END;
END$$

DELIMITER ;

-- Test
SELECT tenure, fn_tenure_group(tenure), Contract, fn_churn_risk(Contract, tenure) FROM billing LIMIT 10;

-- Use inside analysis
SELECT fn_churn_risk(Contract, tenure) AS risk, COUNT(*) AS customers,
       ROUND(100 * AVG(Churn = 'Yes'), 1) AS churn_pct
FROM billing GROUP BY risk ORDER BY churn_pct DESC;

-- PHASE 6: STORED PROCEDURES
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_churn_by_contract$$
CREATE PROCEDURE sp_churn_by_contract(IN p_contract VARCHAR(30))
BEGIN
  SELECT Contract, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
         ROUND(100 * AVG(Churn = 'Yes'), 1) AS churn_pct, ROUND(AVG(MonthlyCharges), 2) AS avg_monthly
  FROM billing WHERE Contract = p_contract GROUP BY Contract;
END$$

-- Multi-step: summary first, then the 5 highest-paying customers of that internet type
DROP PROCEDURE IF EXISTS sp_internet_report$$
CREATE PROCEDURE sp_internet_report(IN p_internet VARCHAR(30))
BEGIN
  SELECT s.InternetService, COUNT(*) AS customers,
         ROUND(100 * AVG(b.Churn = 'Yes'), 1) AS churn_pct
  FROM services s JOIN billing b ON b.customerID = s.customerID
  WHERE s.InternetService = p_internet GROUP BY s.InternetService;

  SELECT b.customerID, b.tenure, fn_tenure_group(b.tenure) AS tenure_group, b.MonthlyCharges, b.Churn
  FROM services s JOIN billing b ON b.customerID = s.customerID
  WHERE s.InternetService = p_internet ORDER BY b.MonthlyCharges DESC LIMIT 5;
END$$

DELIMITER ;

CALL sp_churn_by_contract('Month-to-month');
CALL sp_churn_by_contract('Two year');
CALL sp_internet_report('Fiber optic');
CALL sp_internet_report('DSL');

-- PHASE 7: ANALYSIS QUESTIONS
-- Q1. What is the overall churn rate?
SELECT COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(100 * AVG(Churn = 'Yes'), 1) AS churn_pct FROM billing;

-- Q2. Which contract type has the highest churn?
SELECT Contract, COUNT(*) AS customers, ROUND(100 * AVG(Churn = 'Yes'), 1) AS churn_pct
FROM billing GROUP BY Contract ORDER BY churn_pct DESC;

-- Q3. Which tenure group churns most? (UDF)
SELECT fn_tenure_group(tenure) AS tenure_group, COUNT(*) AS customers,
       ROUND(100 * AVG(Churn = 'Yes'), 1) AS churn_pct
FROM billing GROUP BY tenure_group ORDER BY churn_pct DESC;

-- Q4. Does internet type affect churn and spend? (JOIN)
SELECT s.InternetService, COUNT(*) AS customers, ROUND(AVG(b.MonthlyCharges), 2) AS avg_monthly,
       ROUND(100 * AVG(b.Churn = 'Yes'), 1) AS churn_pct
FROM services s JOIN billing b ON b.customerID = s.customerID
GROUP BY s.InternetService ORDER BY churn_pct DESC;

-- Q5. Which payment method has the highest churn?
SELECT PaymentMethod, COUNT(*) AS customers, ROUND(100 * AVG(Churn = 'Yes'), 1) AS churn_pct
FROM billing GROUP BY PaymentMethod ORDER BY churn_pct DESC;
