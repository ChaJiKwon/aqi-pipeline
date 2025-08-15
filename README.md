# aqi-pipeline
ETL pipeline fetching weather data from API, saving as JSON, uploading to Amazon S3. Snowpipe auto-loads new files into Snowflake. dbt transforms data into a star schema warehouse. Apache Airflow orchestrates all tasks from extraction to transformation.
