CREATE DATABASE IF NOT EXISTS lab04_db;

USE lab04_db;

-- Habilitar lectura recursiva
SET mapred.input.dir.recursive=true;
SET hive.mapred.supports.subdirectories=true;

CREATE EXTERNAL TABLE IF NOT EXISTS docs_individuales (
    line STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\n'
LOCATION '/user/hadoop/indice_invertido/input/';

-- Parámetros de optimización
SET hive.exec.reducers.max=10;
SET hive.tez.container.size=2048;
CREATE TABLE IF NOT EXISTS tokens_con_documento (
    palabra STRING,
    archivo_origen STRING
)
STORED AS ORC;

-- B. Procesar y poblar la tabla intermedia
INSERT INTO TABLE tokens_con_documento
SELECT 
    t.palabra,
    regexp_extract(INPUT__FILE__NAME, '.*/([^/]+)$', 1) AS archivo_origen
FROM 
    docs_individuales
LATERAL VIEW EXPLODE(SPLIT(LOWER(REGEXP_REPLACE(line, '[^a-zA-Z0-9\\s]', '')), '\\s+')) t AS palabra
WHERE 
    t.palabra != '';

SET hive.tez.container.size=4096;
SET hive.exec.reducers.max=10;

-- 2. Crear la tabla SIN el Order By global
CREATE TABLE IF NOT EXISTS indice_invertido
STORED AS ORC
AS
SELECT 
    palabra, 
    collect_set(archivo_origen) AS lista_documentos,
    size(collect_set(archivo_origen)) AS total_documentos
FROM 
    tokens_con_documento
GROUP BY 
    palabra;

SELECT * FROM indice_invertido LIMIT 10;
SELECT palabra 
FROM indice_invertido 
WHERE array_contains(lista_documentos, '02090.txt') 
LIMIT 20;


SELECT palabra, total_documentos, lista_documentos
FROM indice_invertido 
WHERE palabra = 'embassador';



USE lab04_db;

-- Exportar los datos directamente al bucket
INSERT OVERWRITE DIRECTORY 's3://lab04-cristhian-unsa/indice-invertido/resultados_hive/'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY '\t'
SELECT * FROM indice_invertido;

