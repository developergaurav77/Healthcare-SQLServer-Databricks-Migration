from delta.tables import DeltaTable
from pyspark.sql import functions as F


def load_dim_patient():
  

  """
  Load data into gold.dim_patient using SCD Type 2 logic with MERGE INTO.
  
  Logic:
  1. Expire existing current records if patient attributes changed
  2. Insert new records for:
      - new patients
      - changed patients
  """

  # Step 1: Expire changed current records
  expire_query = """
  MERGE INTO gold.dim_patient AS target
  USING (
      SELECT 
          s.PatientID,
          s.FirstName,
          s.LastName,
          s.DOB,
          s.Gender
      FROM silver.Patients s
      INNER JOIN gold.dim_patient t
          ON s.PatientID = t.PatientID
      WHERE t.IsCurrent = true
        AND (
              s.FirstName <> t.FirstName
            OR s.LastName  <> t.LastName
            OR s.DOB       <> t.DOB
            OR s.Gender    <> t.Gender
        )
  ) AS source
  ON target.PatientID = source.PatientID
      AND target.IsCurrent = true

  WHEN MATCHED THEN
    UPDATE SET
      target.EffectiveEndDate = current_timestamp(),
      target.IsCurrent = false
  """

  spark.sql(expire_query)

  # Insert new patient records
  insert_query = """
INSERT INTO gold.dim_patient (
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
    s.PatientID,
    s.FirstName,
    s.LastName,
    s.DOB,
    s.Gender,

    CASE
        WHEN timestampdiff(YEAR, s.DOB, current_date()) < 18 THEN 'Child'
        WHEN timestampdiff(YEAR, s.DOB, current_date()) BETWEEN 18 AND 64 THEN 'Adult'
        ELSE 'Senior'
    END,

    current_timestamp(),
    NULL,
    true

FROM silver.Patients s

LEFT JOIN gold.dim_patient t
    ON s.PatientID = t.PatientID
   AND t.IsCurrent = true

WHERE
    t.PatientID IS NULL
    OR NOT (
        s.FirstName <=> t.FirstName
        AND s.LastName  <=> t.LastName
        AND s.DOB       <=> t.DOB
        AND s.Gender    <=> t.Gender
    )
  """
  spark.sql(insert_query)

  print("Loaded dim_patient")



def load_dim_provider():

    merge_query = """
    MERGE INTO gold.dim_provider AS target
    USING (

        SELECT
            s.ProviderID,
            s.ProviderName,
            s.Specialty
        FROM silver.Providers s

        LEFT JOIN gold.dim_provider t
            ON s.ProviderID = t.ProviderID
           AND t.IsCurrent = true
        WHERE
            t.ProviderID IS NULL
            OR NOT (
                s.ProviderName <=> t.ProviderName
                AND s.Specialty   <=> t.Specialty
            )

    ) AS source

    ON  target.ProviderID = source.ProviderID
    AND target.IsCurrent = true

    WHEN MATCHED THEN
        UPDATE SET
            target.EffectiveEndDate = current_timestamp(),
            target.IsCurrent = false

    WHEN NOT MATCHED THEN
        INSERT (
            ProviderID,
            ProviderName,
            Specialty,
            EffectiveStartDate,
            EffectiveEndDate,
            IsCurrent
        )
        VALUES (
            source.ProviderID,
            source.ProviderName,
            source.Specialty,
            current_timestamp(),
            NULL,
            true
        )
    """

    spark.sql(merge_query)

    print("Loaded gold.dim_provider (SCD Type 2)")
  
if __name__ == "__main__":
    load_dim_patient()
    load_dim_provider()