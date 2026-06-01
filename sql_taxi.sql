CREATE DATABASE IF NOT EXISTS nyctaxi;
USE nyctaxi;

DROP TABLE IF EXISTS taxi_raw;

CREATE EXTERNAL TABLE IF NOT EXISTS taxi_raw (
    VendorID INT,
    tpep_pickup_datetime BIGINT,   
    tpep_dropoff_datetime BIGINT,  
    passenger_count DOUBLE,
    trip_distance DOUBLE,
    RatecodeID DOUBLE,
    store_and_fwd_flag STRING,
    PULocationID INT,
    DOLocationID INT,
    payment_type BIGINT,
    fare_amount DOUBLE,
    extra DOUBLE,
    mta_tax DOUBLE,
    tip_amount DOUBLE,
    tolls_amount DOUBLE,
    improvement_surcharge DOUBLE,
    total_amount DOUBLE,
    congestion_surcharge DOUBLE,
    Airport_fee DOUBLE
)
STORED AS PARQUET
LOCATION '/user/hadoop/taxi_data/raw';

SET hive.strict.timestamp.conversion = false;

INSERT OVERWRITE TABLE taxi_partitioned PARTITION(pickup_date)
SELECT
    VendorID,
    CAST(tpep_pickup_datetime / 1000000 AS TIMESTAMP) AS tpep_pickup_datetime,
    CAST(tpep_dropoff_datetime / 1000000 AS TIMESTAMP) AS tpep_dropoff_datetime,
    passenger_count,
    trip_distance,
    payment_type,
    total_amount,
    TO_DATE(CAST(tpep_pickup_datetime / 1000000 AS TIMESTAMP)) AS pickup_date
FROM taxi_raw
WHERE tpep_pickup_datetime IS NOT NULL
  AND CAST(tpep_pickup_datetime / 1000000 AS TIMESTAMP) >= '2019-01-01'
  AND CAST(tpep_pickup_datetime / 1000000 AS TIMESTAMP) <= '2023-12-31';


SELECT 
    COUNT(*) AS total_viajes, 
    AVG(trip_distance) AS distancia_promedio 
FROM taxi_partitioned;

  SELECT
    HOUR(tpep_pickup_datetime) AS hora_del_dia,
    COUNT(*) AS cantidad_viajes
FROM taxi_partitioned
GROUP BY HOUR(tpep_pickup_datetime)
ORDER BY cantidad_viajes DESC
LIMIT 5;

SELECT 
    tpep_pickup_datetime, 
    trip_distance, 
    total_amount
FROM taxi_partitioned
ORDER BY total_amount DESC
LIMIT 10;

SELECT 
    pickup_date,
    COUNT(*) AS viajes_diarios,
    SUM(total_amount) AS recaudacion_diaria
FROM taxi_partitioned
WHERE pickup_date BETWEEN '2020-04-01' AND '2020-04-30'
GROUP BY pickup_date
ORDER BY pickup_date;


