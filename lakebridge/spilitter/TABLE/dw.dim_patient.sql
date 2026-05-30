-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: TABLE; CHILD_NAME: dw.dim_patient;
create table dw.dim_patient
(
    PatientKey         int identity
        primary key,
    PatientID          int,
    FirstName          varchar(50),
    LastName           varchar(50),
    DOB                date,
    Gender             char,
    AgeGroup           varchar(20),
    EffectiveStartDate datetime2,
    EffectiveEndDate   datetime2,
    IsCurrent          bit,
    CreatedDate        datetime2 default sysutcdatetime()
)
go
