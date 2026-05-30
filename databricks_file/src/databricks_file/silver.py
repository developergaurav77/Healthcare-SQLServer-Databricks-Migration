from delta.tables import DeltaTable
from pyspark.sql import functions as F


def load_patient():
  """
  Load patient data from bronze.Patients into silver.Patients.
  This function performs data cleansing and validation.
  """
  spark.
  patient_df = spark.readStream.table("bronze.Patients")
  patient_df = (patient_df.withColumn("Gender",
                                       F.when(F.upper(F.trim(F.col("Gender"))) == "M", "M")
                                       .when(F.upper(F.trim(F.col("Gender"))) == "F", "F").otherwise("U")))
  patient_df = (patient_df.withColumn("IsValid", 
                                      F.when(F.col("DOB") > F.current_timestamp(), F.lit(False)).otherwise(F.lit(True))))
  patient_df = (patient_df.withColumn("ValidationMessage",
                                       F.when(F.col("DOB") > F.current_timestamp(), F.lit("DOB cannot be future date"))
                                       .otherwise(F.lit(None))))
  
  patient_df = patient_df.withColumn("UpdatedDate", F.current_timestamp())

  
  # patient_df.write.format("delta").mode("merge").option("mergeSchema", "true").saveAsTable("silver.Patients")

  (patient_df.writeStream \
    .foreachBatch(lambda df, batch_id:
        DeltaTable.forName(spark, "silver.Patients").alias("tgt")
            .merge(df.alias("src"), "tgt.PatientID = src.PatientID")
            .whenMatchedUpdateAll()
            .whenNotMatchedInsertAll()
            .execute()
    ) \
    .option("checkpointLocation", "/Volumes/healthcare/silver/checkpoints/Patients") \
    .trigger(availableNow=True)   # ← process all pending then stop, like batch
    .start() \
    .awaitTermination())

  print("Loaded Patients")



def load_provider():
  """
  Load provider data from bronze.Providers into silver.Providers.
  This function performs data cleansing and validation.
  """
  provider_df = spark.readStream.table("bronze.Providers")
  provider_df = provider_df.withColumn("ProviderName", F.trim(F.col("Name")))
  provider_df = provider_df.withColumn("Specialty", F.trim(F.col("Specialty")))
  provider_df = provider_df.withColumn("UpdatedDate", F.current_timestamp())


  (provider_df.writeStream.foreachBatch(lambda df, batch_id:
        DeltaTable.forName(spark, "silver.Providers").alias("tgt")
            .merge(df.alias("src"), "tgt.ProviderID = src.ProviderID")
            .whenMatchedUpdateAll()
            .whenNotMatchedInsertAll()
            .execute()
    ) \
    .option("checkpointLocation", "/Volumes/healthcare/silver/checkpoints/Providers") \
    .trigger(availableNow=True)   # ← process all pending then stop, like batch
    .start() \
    .awaitTermination())


  print("Loaded Providers")

  if __name__ == "__main__":
    load_patient()
    load_provider()