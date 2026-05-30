-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: TABLE; CHILD_NAME: raw.Claim;
create table raw.Claim
(
    ClaimID     int identity
        primary key,
    EncounterID int not null
        constraint FK_Claim_Encounter
            references raw.Encounter,
    ProcedureID int not null
        constraint FK_Claim_Procedure
            references raw.Procedures,
    ClaimedAmt  decimal(10, 2),
    PaidAmt     decimal(10, 2),
    Status      varchar(20),
    CreatedAt   datetime default getdate()
)
go
