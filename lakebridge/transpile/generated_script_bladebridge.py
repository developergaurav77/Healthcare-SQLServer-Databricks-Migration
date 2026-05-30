USE CATALOG dev;
# Databricks notebook source
import os
from pyspark.sql import *
from pyspark.sql.functions import *
from datetime import datetime
from utils.genericUtilities import *
from utils.configs import *


# COMMAND ----------
# Variable_declaration_comment


# COMMAND ----------
query_1 = spark.sql(f"""
create database HealthCare collate SQL_Latin1_General_CP1_CI_AS
# grant connect on database : HealthCare to dbo
""")
num_count = query_1.first()
# COMMAND ----------
query_2 = spark.sql(f"""
create table ods.Patients
(
PatientID		 int not null
primary key,
FirstName		 STRING,
LastName		  STRING,
DOB			   date,
Gender			char,
IsValid		   bit,
ValidationMessage STRING,
CreatedAt		 datetime default CURRENT_DATE(),
UpdatedDate	   datetime2
)
""")
num_count = query_2.first()
# COMMAND ----------
query_3 = spark.sql(f"""
create table raw.Patients
(
PatientID int identity
primary key,
FirstName STRING,
LastName  STRING,
DOB	   date,
Gender	STRING,
CreatedAt datetime default CURRENT_DATE()
)
""")
num_count = query_3.first()
# COMMAND ----------
query_4 = spark.sql(f"""
create table ods.Providers
(
ProviderID   int not null
primary key,
ProviderName STRING,
Specialty	STRING,
CreatedAt	datetime default CURRENT_DATE(),
UpdatedDate  datetime2
)
""")
num_count = query_4.first()
# COMMAND ----------
query_5 = spark.sql(f"""
create table raw.Providers
(
ProviderID int identity
primary key,
Name	   STRING,
Specialty  STRING,
CreatedAt  datetime default CURRENT_DATE()
)
""")
num_count = query_5.first()
# COMMAND ----------
query_6 = spark.sql(f"""
create table raw.Encounter
(
EncounterID   int identity
primary key,
PatientID	 int not null
constraint FK_Encounter_Patient
references raw.Patients,
ProviderID	int not null
constraint FK_Encounter_Provider
references raw.Providers,
EncounterDate date,
Dept		  STRING,
CreatedAt	 datetime default CURRENT_DATE()
)
""")
num_count = query_6.first()
# COMMAND ----------
query_7 = spark.sql(f"""
create table raw.Procedures
(
ProcedureID  int identity
primary key,
EncounterID  int not null
constraint FK_Procedure_Encounter
references raw.Encounter,
ProcCode	 STRING,
Description  STRING,
ChargeAmount decimal(10, 2),
CreatedAt	datetime default CURRENT_DATE()
)
""")
num_count = query_7.first()
# COMMAND ----------
query_8 = spark.sql(f"""
create table raw.Claim
(
ClaimID	 int identity
primary key,
EncounterID int not null
constraint FK_Claim_Encounter
references raw.Encounter,
ProcedureID int not null
constraint FK_Claim_Procedure
references raw.Procedures,
ClaimedAmt  decimal(10, 2),
PaidAmt	 decimal(10, 2),
Status	  STRING,
CreatedAt   datetime default CURRENT_DATE()
)
""")
num_count = query_8.first()
# COMMAND ----------
query_9 = spark.sql(f"""
create table dw.dim_patient
(
PatientKey		 int identity
primary key,
PatientID		  int,
FirstName		  STRING,
LastName		   STRING,
DOB				date,
Gender			 char,
AgeGroup		   STRING,
EffectiveStartDate datetime2,
EffectiveEndDate   datetime2,
IsCurrent		  bit,
CreatedDate		datetime2 default sysutcdatetime()
)
""")
num_count = query_9.first()
# COMMAND ----------
query_10 = spark.sql(f"""
create table dw.dim_provider
(
ProviderKey		int identity
primary key,
ProviderID		 int,
ProviderName	   STRING,
Specialty		  STRING,
EffectiveStartDate datetime2,
EffectiveEndDate   datetime2,
IsCurrent		  bit,
CreatedDate		datetime2 default sysutcdatetime()
)
""")
num_count = query_10.first()
# COMMAND ----------
query_11 = spark.sql(f"""
MERGE INTO dw.dim_patient D_TGT
USING (
SELECT * 
FROM dw.dim_patient D INNER
INNER JOIN ods.Patients O ON D.PatientID = O.PatientID
)
ON D.IsCurrent = 1 AND ( D.FirstName <> O.FirstName OR D.LastName <> O.LastName OR D.DOB <> O.DOB OR D.Gender <> O.Gender )  ---------------------------------------------------
-- STEP 2: Insert new current rows
---------------------------------------------------
AND 
COALESCE(D.EffectiveEndDate:string,'__NULL__') = COALESCE(D_TGT.EffectiveEndDate:string,'__NULL__') AND 
COALESCE(D.IsCurrent:string,'__NULL__') = COALESCE(D_TGT.IsCurrent:string,'__NULL__') AND 
COALESCE(D.PatientID:string,'__NULL__') = COALESCE(D_TGT.PatientID:string,'__NULL__') AND 
COALESCE(D.FirstName:string,'__NULL__') = COALESCE(D_TGT.FirstName:string,'__NULL__') AND 
COALESCE(D.LastName:string,'__NULL__') = COALESCE(D_TGT.LastName:string,'__NULL__') AND 
COALESCE(D.DOB:string,'__NULL__') = COALESCE(D_TGT.DOB:string,'__NULL__') AND 
COALESCE(D.Gender:string,'__NULL__') = COALESCE(D_TGT.Gender:string,'__NULL__')
WHEN MATCHED THEN UPDATE SET
EffectiveEndDate = SYSUTCDATETIME ( ) ,
IsCurrent = 0
""")
num_count = query_11.first()
# COMMAND ----------
query_12 = spark.sql(f"""
INSERT INTO dw.dim_patient (
PatientID,
FirstName,
LastName,
DOB,
Gender,
AgeGroup,
EffectiveStartDate,
EffectiveEndDate,
IsCurrent
)
SELECT
O.PatientID,
O.FirstName,
O.LastName,
O.DOB,
O.Gender,
CASE
WHEN DATEDIFF(YEAR, O.DOB, CURRENT_DATE()) < 18
THEN 'Child'
WHEN DATEDIFF(YEAR, O.DOB, CURRENT_DATE()) BETWEEN 18 AND 64
THEN 'Adult'
ELSE 'Senior'

AS AgeGroup,
SYSUTCDATETIME(),
NULL,
1
FROM ods.Patients O
LEFT JOIN dw.dim_patient D
ON O.PatientID = D.PatientID
AND D.IsCurrent = 1
WHERE
D.PatientID IS NULL
OR (
D.FirstName <> O.FirstName
OR D.LastName  <> O.LastName
OR D.DOB	   <> O.DOB
OR D.Gender	<> O.Gender
)

""")
num_count = query_12.first()
# COMMAND ----------
query_13 = spark.sql(f"""
MERGE INTO dw.dim_provider D_TGT
USING (
SELECT * 
FROM dw.dim_provider D INNER
INNER JOIN ods.Providers O ON D.ProviderID = O.ProviderID
)
ON D.IsCurrent = 1 AND ( D.ProviderName <> O.ProviderName OR D.Specialty <> O.Specialty )  ---------------------------------------------------------
-- STEP 2: INSERT NEW CURRENT RECORDS
---------------------------------------------------------
AND 
COALESCE(D.EffectiveEndDate:string,'__NULL__') = COALESCE(D_TGT.EffectiveEndDate:string,'__NULL__') AND 
COALESCE(D.IsCurrent:string,'__NULL__') = COALESCE(D_TGT.IsCurrent:string,'__NULL__') AND 
COALESCE(D.ProviderID:string,'__NULL__') = COALESCE(D_TGT.ProviderID:string,'__NULL__') AND 
COALESCE(D.ProviderName:string,'__NULL__') = COALESCE(D_TGT.ProviderName:string,'__NULL__') AND 
COALESCE(D.Specialty:string,'__NULL__') = COALESCE(D_TGT.Specialty:string,'__NULL__')
WHEN MATCHED THEN UPDATE SET
EffectiveEndDate = SYSUTCDATETIME ( ) ,
IsCurrent = 0
""")
num_count = query_13.first()
# COMMAND ----------
query_14 = spark.sql(f"""
INSERT INTO dw.dim_provider (
ProviderID,
ProviderName,
Specialty,
EffectiveStartDate,
EffectiveEndDate,
IsCurrent
)
SELECT
O.ProviderID,
O.ProviderName,
O.Specialty,
SYSUTCDATETIME(),
NULL,
1
FROM ods.Providers O
LEFT JOIN dw.dim_provider D
ON O.ProviderID = D.ProviderID
AND D.IsCurrent = 1
WHERE
D.ProviderID IS NULL
OR (
D.ProviderName <> O.ProviderName
OR D.Specialty <> O.Specialty
)

""")
num_count = query_14.first()
# COMMAND ----------

spark.sql(f"""MERGE ods.Patients AS T
USING (
SELECT
PatientID,
TRIM(FirstName) AS FirstName,
TRIM(LastName)  AS LastName,
DOB,
CASE
WHEN UPPER(TRIM(Gender)) IN ('M','MALE')
THEN 'M'
WHEN UPPER(TRIM(Gender)) IN ('F','FEMALE')
THEN 'F'
ELSE 'U'

AS Gender,
CASE
WHEN DOB > CURRENT_DATE()
THEN 0
ELSE 1

AS IsValid,
CASE
WHEN DOB > CURRENT_DATE()
THEN 'DOB cannot be future date'
ELSE NULL

AS ValidationMessage
FROM raw.Patients
) AS S
ON T.PatientID = S.PatientID
WHEN MATCHED THEN UPDATE SET
T.FirstName = S.FirstName,
T.LastName  = S.LastName,
T.DOB	   = S.DOB,
T.Gender	= S.Gender,
T.IsValid   = S.IsValid,
T.ValidationMessage = S.ValidationMessage,
T.CreatedAt = T.CreatedAt,
T.UpdatedDate = SYSUTCDATETIME()
WHEN NOT MATCHED THEN
INSERT (
PatientID,
FirstName,
LastName,
DOB,
Gender,
IsValid,
ValidationMessage
)
VALUES (
S.PatientID,
S.FirstName,
S.LastName,
S.DOB,
S.Gender,
S.IsValid,
S.ValidationMessage
)
""")

spark.sql(f"""MERGE ods.Providers AS T
USING (
SELECT
ProviderID,
TRIM(Name) AS ProviderName,
TRIM(Specialty) AS Specialty,
CreatedAt
FROM raw.Providers
) AS S
ON T.ProviderID = S.ProviderID
"""-------------------------------------------------
"""
"""-- UPDATE EXISTING RECORDS
"""
"""-------------------------------------------------
"""
WHEN MATCHED THEN UPDATE SET
T.ProviderName = S.ProviderName,
T.Specialty = S.Specialty,
T.CreatedAt = S.CreatedAt,
T.UpdatedDate = SYSUTCDATETIME()
"""-------------------------------------------------
"""
"""-- INSERT NEW RECORDS
"""
"""-------------------------------------------------
"""
WHEN NOT MATCHED THEN
INSERT (
ProviderID,
ProviderName,
Specialty,
CreatedAt
)
VALUES (
S.ProviderID,
S.ProviderName,
S.Specialty,
S.CreatedAt
)
""")
