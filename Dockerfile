# Dockerfile

FROM apache/airflow:2.8.1-python3.10

USER airflow

# Đảm bảo PATH chứa ~/.local/bin nếu dbt không nằm ở /usr/local/bin
ENV PATH="${PATH}:/home/airflow/.local/bin"

# Cài đúng phiên bản dbt-core và dbt-postgres
RUN pip install --no-cache-dir dbt-core==1.9.4 dbt-postgres==1.9.0

USER airflow
