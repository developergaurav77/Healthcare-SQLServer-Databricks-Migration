#!/bin/bash

# set username 
# cd /Users/username/.databricks/labs/lakebridge/lib/lakebridge-0.12.2
# project_path=/Users/username/Desktop/T_Projects/projects
# transpiler-config-path=/Users/username/.databricks/labs/remorph-transpilers/bladebridge/lib/


cd ${Databricks_lakebridge_path}

# Transpile the SQL Server scripts to Databricks format

databricks labs lakebridge transpile --source-dialect mssql \
--input-source $project_path/Healthcare-SQLServer-Databricks-Migration/lakebridge/scripts/ \
--output-folder $project_path/Healthcare-SQLServer-Databricks-Migration/lakebridge/transpile/ \
--transpiler-config-path ${transpiler_config_path}/config.yml \
--overrides-file $project_path/Healthcare-SQLServer-Databricks-Migration/lakebridge/transpile/config_data_stored_procedure_ddl.json \
--error-file-path $project_path/Healthcare-SQLServer-Databricks-Migration/lakebridge/transpile/errors.log \
--skip-validation true \
--profile dev-free-edition