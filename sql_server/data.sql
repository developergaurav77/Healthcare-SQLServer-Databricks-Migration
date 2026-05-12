INSERT INTO raw.Patients (FirstName,LastName,DOB,Gender) VALUES
('Alice','Smith','1980-05-12','F'),
('Bob','Jones','1975-11-23','M'),
('Carol','Lee','1990-07-01','F'),
('David','Wong','1982-01-17','M');

INSERT INTO raw.Providers (Name, Specialty) VALUES
('Health Clinic','General'),
('General Hospital','Surgery'),
('City Lab','Lab'),
('Dental Center','Dentistry');

INSERT INTO raw.Encounter (PatientID, ProviderID, EncounterDate, Dept) VALUES
(1,1,'2025-01-10','Cardiology'),
(2,2,'2025-01-12','Orthopedics'),
(3,1,'2025-02-05','Radiology'),
(4,3,'2025-02-20','Lab'),
(1,4,'2025-03-01','Dental');

INSERT INTO raw.Procedures (EncounterID, ProcCode, Description, ChargeAmount) VALUES
(6,'PROC001','ECG- Heartbeat',150.00),
(7,'PROC002','Knee Surgery',12000.00),
(8,'PROC003','MRI Scan',800.00),
(9,'PROC004','Blood Test',50.00),
(10,'PROC005','Teeth Cleaning',200.00);

INSERT INTO raw.Claim (EncounterID,ProcedureID,ClaimedAmt,PaidAmt,Status) VALUES
(6,1,200.00,200.00,'Paid'),
(7,2,13000.00,0.00,'Denied'),
(8,3,850.00,850.00,'Paid'),
(9,4,75.00,75.00,'Paid'),
(10,5,250.00,200.00,'Partial');
