-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: TABLE; CHILD_NAME: dw.dim_provider;
create table dw.dim_provider
(
    ProviderKey        int identity
        primary key,
    ProviderID         int,
    ProviderName       varchar(100),
    Specialty          varchar(50),
    EffectiveStartDate datetime2,
    EffectiveEndDate   datetime2,
    IsCurrent          bit,
    CreatedDate        datetime2 default sysutcdatetime()
)
go

