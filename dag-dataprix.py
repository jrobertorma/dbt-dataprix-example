# This code is for airflow
from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator

# Define paths for the dataprix dbt pipeline
DBT_PROJECT_DIR = ""
DBT_EXECUTABLE = ""
PROFILES_DIR = ""

default_args = {
    'owner': 'airflow',
    'depends_on_past': False,
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}

with DAG(
    dag_id='dbt_dataprix_pipeline',
    default_args=default_args,
    description='An Airflow DAG to orchestrate the dataprix dbt pipeline',
    schedule=timedelta(days=1),
    start_date=datetime(2026, 1, 1),
    catchup=False,
    tags=['dbt', 'dataprix', 'duckdb'],
) as dag:

    # 1. dbt deps - Install any required dbt packages
    dbt_deps = BashOperator(
        task_id='dbt_deps',
        bash_command=f'{DBT_EXECUTABLE} deps --project-dir {DBT_PROJECT_DIR}',
    )

    # 2. dbt seed - Load seed CSV files if applicable
    dbt_seed = BashOperator(
        task_id='dbt_seed',
        bash_command=f'{DBT_EXECUTABLE} seed --project-dir {DBT_PROJECT_DIR} --profiles-dir {PROFILES_DIR}',
    )

    # 3. dbt run - Execute dbt models transformation models
    dbt_run = BashOperator(
        task_id='dbt_run',
        bash_command=f'{DBT_EXECUTABLE} run --project-dir {DBT_PROJECT_DIR} --profiles-dir {PROFILES_DIR}',
    )

    # 4. dbt test - Execute tests against transformed models
    dbt_test = BashOperator(
        task_id='dbt_test',
        bash_command=f'{DBT_EXECUTABLE} test --project-dir {DBT_PROJECT_DIR} --profiles-dir {PROFILES_DIR}',
    )

    # Define task orchestration workflow sequence
    dbt_deps >> dbt_seed >> dbt_run >> dbt_test
