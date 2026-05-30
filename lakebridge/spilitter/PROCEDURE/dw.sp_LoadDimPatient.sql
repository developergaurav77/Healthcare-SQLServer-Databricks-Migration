-- SPLITTER_COMMENT: PARENT_TYPE: PACKAGE; PARENT_NAME: ; CHILD_TYPE: PROCEDURE; CHILD_NAME: dw.sp_LoadDimPatient;
CREATE   PROCEDURE dw.sp_LoadDimPatient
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
go
