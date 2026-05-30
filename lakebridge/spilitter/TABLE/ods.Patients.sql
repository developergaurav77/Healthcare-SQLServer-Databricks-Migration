-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: TABLE; CHILD_NAME: ods.Patients;
create table ods.Patients
(
    PatientID         int not null
        primary key,
    FirstName         varchar(50),
    LastName          varchar(50),
    DOB               date,
    Gender            char,
    IsValid           bit,
    ValidationMessage varchar(255),
    CreatedAt         datetime default getdate(),
    UpdatedDate       datetime2
)
go
