#!/bin/bash

# cd /Users/username/.databricks/labs/lakebridge/lib/lakebridge-0.12.2
# project_path=/Users/username/Desktop/T_Projects/projects

cd ${Databricks_lakebridge_path}

# Analyze the source SQL Server database and generate a report
databricks labs lakebridge analyze \
  --source-directory $project_path/Healthcare-SQLServer-Databricks-Migration/lakebridge/scripts/ \
  --report-file $project_path/Healthcare-SQLServer-Databricks-Migration/lakebridge/analyzer/health_care_analyzer.xlsx \
  --profile dev-free-edition