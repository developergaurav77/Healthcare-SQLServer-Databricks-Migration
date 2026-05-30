-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: PROCEDURE; CHILD_NAME: ods.sp_LoadPatient;
CREATE   PROCEDURE ods.sp_LoadPatient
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
go
