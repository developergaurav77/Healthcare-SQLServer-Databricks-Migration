CREATE OR ALTER PROCEDURE ods.sp_LoadPatient
AS
BEGIN

    SET NOCOUNT ON;

    MERGE ods.Patients AS T
    USING (

        SELECT
            PatientID,

            TRIM(FirstName) AS FirstName,
            TRIM(LastName)  AS LastName,

            DOB,

            CASE
                WHEN UPPER(TRIM(Gender)) IN ('M','MALE')
                    THEN 'M'

                WHEN UPPER(TRIM(Gender)) IN ('F','FEMALE')
                    THEN 'F'

                ELSE 'U'
            END AS Gender,

            CASE
                WHEN DOB > GETDATE()
                    THEN 0
                ELSE 1
            END AS IsValid,

            CASE
                WHEN DOB > GETDATE()
                    THEN 'DOB cannot be future date'
                ELSE NULL
            END AS ValidationMessage


        FROM raw.Patients

    ) AS S

    ON T.PatientID = S.PatientID

    WHEN MATCHED THEN
        UPDATE SET

            T.FirstName = S.FirstName,
            T.LastName  = S.LastName,
            T.DOB       = S.DOB,
            T.Gender    = S.Gender,
            T.IsValid   = S.IsValid,
            T.ValidationMessage = S.ValidationMessage,
            T.CreatedAt = T.CreatedAt,
            T.UpdatedDate = SYSUTCDATETIME()

    WHEN NOT MATCHED THEN

        INSERT (
            PatientID,
            FirstName,
            LastName,
            DOB,
            Gender,
            IsValid,
            ValidationMessage
        )

        VALUES (
            S.PatientID,
            S.FirstName,
            S.LastName,
            S.DOB,
            S.Gender,
            S.IsValid,
            S.ValidationMessage
        );

END;
GO

EXEC ods.sp_LoadPatient;
GO

CREATE OR ALTER PROCEDURE dw.sp_LoadDimPatient
AS
BEGIN

    SET NOCOUNT ON;

    ---------------------------------------------------
    -- STEP 1: Expire old records
    ---------------------------------------------------

    UPDATE D
    SET
        D.EffectiveEndDate = SYSUTCDATETIME(),
        D.IsCurrent = 0

    FROM dw.dim_patient D
    INNER JOIN ods.Patients O
        ON D.PatientID = O.PatientID

    WHERE D.IsCurrent = 1

    AND (
           D.FirstName <> O.FirstName
        OR D.LastName  <> O.LastName
        OR D.DOB       <> O.DOB
        OR D.Gender    <> O.Gender
    );

    ---------------------------------------------------
    -- STEP 2: Insert new current rows
    ---------------------------------------------------

    INSERT INTO dw.dim_patient (
        PatientID,
        FirstName,
        LastName,
        DOB,
        Gender,
        AgeGroup,
        EffectiveStartDate,
        EffectiveEndDate,
        IsCurrent
    )

    SELECT
        O.PatientID,
        O.FirstName,
        O.LastName,
        O.DOB,
        O.Gender,

        CASE
            WHEN DATEDIFF(YEAR, O.DOB, GETDATE()) < 18
                THEN 'Child'

            WHEN DATEDIFF(YEAR, O.DOB, GETDATE()) BETWEEN 18 AND 64
                THEN 'Adult'

            ELSE 'Senior'
        END AS AgeGroup,

        SYSUTCDATETIME(),
        NULL,
        1

    FROM ods.Patients O

    LEFT JOIN dw.dim_patient D
        ON O.PatientID = D.PatientID
       AND D.IsCurrent = 1

    WHERE
           D.PatientID IS NULL

        OR (
               D.FirstName <> O.FirstName
            OR D.LastName  <> O.LastName
            OR D.DOB       <> O.DOB
            OR D.Gender    <> O.Gender
        );

END;
GO

EXEC dw.sp_LoadDimPatient;
GO


CREATE OR ALTER PROCEDURE ods.sp_LoadProvider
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
GO

EXEC ods.sp_LoadProvider;

CREATE OR ALTER PROCEDURE dw.sp_LoadDimProvider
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
GO

EXEC dw.sp_LoadDimProvider;
GO