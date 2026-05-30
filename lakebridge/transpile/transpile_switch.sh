#!/bin/bash

# set username 
# cd /Users/username/.databricks/labs/lakebridge/lib/lakebridge-0.12.2
# project_path=/Users/username/Desktop/T_Projects/projects
# transpiler-config-path=/Users/username/.databricks/labs/remorph-transpilers/bladebridge/lib/


cd ${Databricks_lakebridge_path}

# Transpile the SQL Server scripts to Databricks format

# databricks labs lakebridge llm-transpile \  
# --input-source $project_path/Healthcare-SQLServer-Databricks-Migration/lakebridge/scripts/ \
# --output-ws-folder /Workspace/Users/gauravthagunna64@gmail.com/lakebridge \
# --source-dialect mssql \  
# --accept-terms=true \

# --profile dev-free-edition --debug

databricks labs lakebridge llm-transpile \
 --input-source $project_path/Healthcare-SQLServer-Databricks-Migration/lakebridge/scripts/ \
 --output-ws-folder /Workspace/Users/gauravthagunna64@gmail.com/lakebridge/ \
 --source-dialect mssql   \
 --accept-terms=true --profile dev-free-edition --debug