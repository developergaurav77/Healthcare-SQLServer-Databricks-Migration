CREATE   PROCEDURE ods.sp_LoadProvider
AS
BEGIN

    SET NOCOUNT ON;

    MERGE ods.Providers AS T

    USING (
        SELECT
            ProviderID,
            TRIM(Name) AS ProviderName,
            TRIM(Specialty) AS Specialty,
            CreatedAt
        FROM raw.Providers
    ) AS S
    ON T.ProviderID = S.ProviderID
    -------------------------------------------------
    -- UPDATE EXISTING RECORDS
    -------------------------------------------------

    WHEN MATCHED THEN
        UPDATE SET
            T.ProviderName = S.ProviderName,
            T.Specialty = S.Specialty,
            T.CreatedAt = S.CreatedAt,
            T.UpdatedDate = SYSUTCDATETIME()
    -------------------------------------------------
    -- INSERT NEW RECORDS
    -------------------------------------------------

    WHEN NOT MATCHED THEN
        INSERT (
            ProviderID,
            ProviderName,
            Specialty,
            CreatedAt
        )
        VALUES (
            S.ProviderID,
            S.ProviderName,
            S.Specialty,
            S.CreatedAt
        );

END;
go
