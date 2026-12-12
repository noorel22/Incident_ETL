# SQL scripts: Projet BI 02 (incident management)

Run these in SSMS (open each file, press F5), in this order:

1. 1_OLTP.sql              creates and fills Incidents_OLTP
2. 2_Incidents_ODS.sql     creates Incidents_ODS (empty tables). WARNING: drops the database if it exists
3. 3_ETL_Log_Setup.sql     creates the etl log tables
4. 4_ETL_Log_Simple.sql    creates the log commands used by SSIS

Then open the SSIS project (Incident_ETL) and run the packages.

Each package starts with:  EXEC etl.usp_Auto_Start 'Package_Name'
and ends with:             EXEC etl.usp_Auto_End
