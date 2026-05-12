IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'HealthCare')
BEGIN
    CREATE DATABASE [HealthCare];
END
GO


CREATE SCHEMA [raw];
GO

CREATE TABLE raw.Patients (
PatientID INT IDENTITY(1,1) PRIMARY KEY,
FirstName VARCHAR(50),
LastName VARCHAR(50),
DOB DATE,
Gender VARCHAR(10),
CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE raw.Providers (
ProviderID INT IDENTITY(1,1) PRIMARY KEY,
Name VARCHAR(100),
Specialty VARCHAR(50),
CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP

);

CREATE TABLE raw.Encounter (
EncounterID INT IDENTITY(1,1) PRIMARY KEY,
PatientID INT NOT NULL,
ProviderID INT NOT NULL,
EncounterDate DATE,
Dept VARCHAR(50),
CONSTRAINT FK_Encounter_Patient FOREIGN KEY(PatientID) REFERENCES
raw.Patients(PatientID),
CONSTRAINT FK_Encounter_Provider FOREIGN KEY(ProviderID) REFERENCES
raw.Providers(ProviderID),
CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP

);

CREATE TABLE raw.Procedures (
ProcedureID INT IDENTITY(1,1) PRIMARY KEY,
EncounterID INT NOT NULL,
ProcCode VARCHAR(10),
Description VARCHAR(100),
ChargeAmount DECIMAL(10,2),
CONSTRAINT FK_Procedure_Encounter FOREIGN KEY(EncounterID) REFERENCES
raw.Encounter(EncounterID),
CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP

);

CREATE TABLE raw.Claim (
ClaimID INT IDENTITY(1,1) PRIMARY KEY,
EncounterID INT NOT NULL,
ProcedureID INT NOT NULL,
ClaimedAmt DECIMAL(10,2),
PaidAmt DECIMAL(10,2),
Status VARCHAR(20),
CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
CONSTRAINT FK_Claim_Encounter FOREIGN KEY(EncounterID) REFERENCES
raw.Encounter(EncounterID),
CONSTRAINT FK_Claim_Procedure FOREIGN KEY(ProcedureID) REFERENCES
raw.Procedures(ProcedureID)
);

-- ODS Layer
CREATE SCHEMA [ods];
GO
CREATE TABLE ods.Patients (
    PatientID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    DOB DATE,
    Gender CHAR(1),
    IsValid BIT,
    ValidationMessage VARCHAR(255),
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    UpdatedDate DATETIME2
);
GO

CREATE TABLE ods.Providers (
    ProviderID INT PRIMARY KEY,
    ProviderName VARCHAR(100),
    Specialty VARCHAR(50),
    CreatedAt DATETIME
        DEFAULT CURRENT_TIMESTAMP,
    UpdatedDate DATETIME2
);
GO



-- Report Layer
CREATE SCHEMA [dw];
GO

CREATE TABLE dw.dim_patient (
    PatientKey INT IDENTITY(1,1) PRIMARY KEY,

    PatientID INT,   -- business key

    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    DOB DATE,
    Gender CHAR(1),

    AgeGroup VARCHAR(20),

    EffectiveStartDate DATETIME2,
    EffectiveEndDate DATETIME2,

    IsCurrent BIT,

    CreatedDate DATETIME2 DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dw.dim_provider (
    ProviderKey INT IDENTITY(1,1) PRIMARY KEY,
    ProviderID INT,          -- business key

    ProviderName VARCHAR(100),
    Specialty VARCHAR(50),

    EffectiveStartDate DATETIME2,
    EffectiveEndDate DATETIME2,

    IsCurrent BIT,
    CreatedDate DATETIME2
        DEFAULT SYSUTCDATETIME()
);
GO