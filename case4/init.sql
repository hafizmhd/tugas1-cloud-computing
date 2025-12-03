CREATE DATABASE IF NOT EXISTS tugas1_db;
USE tugas1_db;

CREATE TABLE IF NOT EXISTS weather_hourly (
    time DATETIME PRIMARY KEY,
    temperature_2m DECIMAL(4,1),
    weather_code SMALLINT,
    precipitation_probability TINYINT,
    is_day TINYINT
);
