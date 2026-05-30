-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: TABLE; CHILD_NAME: raw.Encounter;
create table raw.Encounter
(
    EncounterID   int identity
        primary key,
    PatientID     int not null
        constraint FK_Encounter_Patient
            references raw.Patients,
    ProviderID    int not null
        constraint FK_Encounter_Provider
            references raw.Providers,
    EncounterDate date,
    Dept          varchar(50),
    CreatedAt     datetime default getdate()
)
go
