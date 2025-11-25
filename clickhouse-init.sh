
echo "Waiting for ClickHouse server to be fully operational..."
until clickhouse-client --query "SELECT 1" > /dev/null 2>&1
do
    echo "ClickHouse server not ready yet, waiting..."
    sleep 2
done
echo "ClickHouse server is ready!"


echo "Creating the air_quality_data table..."
clickhouse-client --query "
CREATE TABLE IF NOT EXISTS air_quality_data (
    \`timestamp\` DateTime64(6),
    \`country\` LowCardinality(String),
    \`city\` LowCardinality(String),
    \`latitude\` Float64,
    \`longitude\` Float64,
    \`pm25\` Float32,
    \`pm10\` Float32,
    \`no2\` Float32,
    \`so2\` Float32,
    \`o3\` Float32,
    \`co\` Float32,
    \`aqi\` UInt16,
    \`temperature\` Float32,
    \`humidity\` Float32,
    \`wind_speed\` Float32
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(timestamp)
ORDER BY (country, city, timestamp);"

DATA_FILE="/data_to_load/aqi_data.csv"
if clickhouse-client --query "SELECT count() FROM air_quality_data" | grep -q "0" ; then
    echo "Table is empty. Loading data from ${DATA_FILE}..."
   
    cat ${DATA_FILE} | clickhouse-client --query "INSERT INTO air_quality_data FORMAT CSVWithNames"
    echo "Data load complete!"
else
    echo "Table already contains data. Skipping load."
fi


exec clickhouse-server --config-file=/etc/clickhouse-server/config.xml