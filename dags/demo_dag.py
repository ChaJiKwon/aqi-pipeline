from airflow import DAG
from datetime import datetime
from airflow.operators.python import PythonOperator
from airflow.operators.bash_operator import BashOperator

from extract_api.extract_api import extract_and_load


def transform():
    print("all data is extracted, ready to transform")
    
    
with DAG(
    dag_id= 'extract_api',
    start_date=datetime(2025, 4, 27),
    schedule_interval=None,
    catchup=False
) as dag:
    extract_dag = PythonOperator(
        task_id= 'extracting',
        python_callable = extract_and_load
    )
    project_dir = "/opt/airflow/dbt/dbt_snowflake"
    profiles_dir = "/opt/airflow/dbt/dbt_snowflake/profiles"
    
    dbt_transform_snowflake = BashOperator(
        task_id ='dbt_snowflake_run',
        bash_command = (
            "export PATH=$PATH:/home/airflow/.local/bin && "
            f"dbt run --project-dir {project_dir} --profiles-dir {profiles_dir}"
        )
    ) 
    
    extract_dag >> dbt_transform_snowflake