CREATE DATABASE IF NOT EXISTS lab04_db;
USE lab04_db;

CREATE TABLE IF NOT EXISTS palabras_intermedias (
    palabra STRING
) 
STORED AS ORC;

CREATE EXTERNAL TABLE IF NOT EXISTS libros_raw (
    line STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\n'
LOCATION '/user/hadoop/wordcount/input/';

-- procesar y separacion de palabras
SET hive.exec.reducers.max=10;
SET hive.tez.container.size=2048;

INSERT INTO TABLE palabras_intermedias
SELECT
    t.palabra
FROM
    libros_raw
LATERAL VIEW EXPLODE(SPLIT(LOWER(REGEXP_REPLACE(line, '[^a-zA-Z0-9\\s]', '')), '\\s+')) t AS palabra
WHERE
    t.palabra != '';

-- tabla de resultados
CREATE TABLE IF NOT EXISTS resultado_wordcount (
    palabra STRING,
    total BIGINT
)
STORED AS ORC;

-- ejercucion del group by y el conteo de la tabla intermedia 
-- Forzar el uso de los 10 reductores para optimizar las 5 máquinas
SET hive.exec.reducers.max=10;

INSERT INTO TABLE resultado_wordcount
SELECT
    palabra,
    COUNT(1) AS total
FROM
    palabras_intermedias
GROUP BY
    palabra
ORDER BY
    total DESC;


