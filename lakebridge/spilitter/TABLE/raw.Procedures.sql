-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: TABLE; CHILD_NAME: raw.Procedures;
create table raw.Procedures
(
    ProcedureID  int identity
        primary key,
    EncounterID  int not null
        constraint FK_Procedure_Encounter
            references raw.Encounter,
    ProcCode     varchar(10),
    Description  varchar(100),
    ChargeAmount decimal(10, 2),
    CreatedAt    datetime default getdate()
)
go
