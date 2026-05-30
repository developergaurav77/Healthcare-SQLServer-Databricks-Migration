-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: TABLE; CHILD_NAME: raw.Providers;
create table raw.Providers
(
    ProviderID int identity
        primary key,
    Name       varchar(100),
    Specialty  varchar(50),
    CreatedAt  datetime default getdate()
)
go
