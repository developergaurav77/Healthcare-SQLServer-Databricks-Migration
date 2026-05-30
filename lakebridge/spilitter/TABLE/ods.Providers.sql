-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: TABLE; CHILD_NAME: ods.Providers;
create table ods.Providers
(
    ProviderID   int not null
        primary key,
    ProviderName varchar(100),
    Specialty    varchar(50),
    CreatedAt    datetime default getdate(),
    UpdatedDate  datetime2
)
go
