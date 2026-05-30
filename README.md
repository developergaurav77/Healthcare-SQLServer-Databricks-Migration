# Healthcare-SQLServer-Databricks-Migration
Healthcare SQLServer to Databricks Migration project using Lakebridge, Connect and Spark Declarative Pipelines 

Set-up source database
- Execute source.sql, data.sql and stored_procedures.sql scripts to create source azure sql database and tables

Steps:
1. Generate the ddl scipts of database (HeathCare). generated_scripted.sql(/lakebridge/scripts/)
2. Run the analyzer/analyzer.sh script to generate analyzer report.
3. Run transpile/transpile_switch.sh script to convert sql-server scripts to databricks notebook

4. databricks labs lakebridge configure-reconcile
5. create catalog remorph;

