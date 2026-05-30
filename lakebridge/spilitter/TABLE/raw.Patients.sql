-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: TABLE; CHILD_NAME: raw.Patients;
create table raw.Patients
(
    PatientID int identity
        primary key,
    FirstName varchar(50),
    LastName  varchar(50),
    DOB       date,
    Gender    varchar(10),
    CreatedAt datetime default getdate()
)
go
