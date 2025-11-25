
FROM apache/superset:latest


USER root

RUN pip install clickhouse-connect --target /app/.venv/lib/python3.10/site-packages


USER superset