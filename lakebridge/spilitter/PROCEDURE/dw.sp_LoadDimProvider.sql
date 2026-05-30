-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: PROCEDURE; CHILD_NAME: dw.sp_LoadDimProvider;
CREATE   PROCEDURE dw.sp_LoadDimProvider
AS
BEGIN

    SET NOCOUNT ON;

    ---------------------------------------------------------
    -- STEP 1: EXPIRE OLD RECORDS
    ---------------------------------------------------------

    UPDATE D
    SET
        D.EffectiveEndDate = SYSUTCDATETIME(),
        D.IsCurrent = 0

    FROM dw.dim_provider D

    INNER JOIN ods.Providers O
        ON D.ProviderID = O.ProviderID

    WHERE D.IsCurrent = 1

    AND (
           D.ProviderName <> O.ProviderName
        OR D.Specialty <> O.Specialty
    );


    ---------------------------------------------------------
    -- STEP 2: INSERT NEW CURRENT RECORDS
    ---------------------------------------------------------

    INSERT INTO dw.dim_provider (

        ProviderID,
        ProviderName,
        Specialty,

        EffectiveStartDate,
        EffectiveEndDate,

        IsCurrent
    )

    SELECT

        O.ProviderID,
        O.ProviderName,
        O.Specialty,

        SYSUTCDATETIME(),
        NULL,
        1

    FROM ods.Providers O

    LEFT JOIN dw.dim_provider D
        ON O.ProviderID = D.ProviderID
       AND D.IsCurrent = 1

    WHERE

           D.ProviderID IS NULL

        OR (
               D.ProviderName <> O.ProviderName
            OR D.Specialty <> O.Specialty
        );

END;
go
