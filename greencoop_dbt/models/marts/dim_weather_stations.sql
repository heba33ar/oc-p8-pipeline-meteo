-- Table de dimension : toutes les stations meteo
-- 1 ligne = 1 station (cle : station_id)

-- Index unique : une station ne peut pas apparaitre 2 fois
{{ config(
    indexes=[{'columns': ['station_id'], 'unique': True}]
) }}

select
    station_id,
    station_name,
    'InfoClimat' as source,
    null as city,        -- non fourni par InfoClimat
    latitude,
    longitude,
    elevation_m,
    null as hardware,    -- non fourni par InfoClimat
    null as software     -- non fourni par InfoClimat
from {{ ref('stg_infoclimat_stations') }}

union all

select
    station_id,
    station_name,
    'Weather Underground' as source,
    city,
    latitude,
    longitude,
    elevation_m,
    hardware,
    software
from {{ ref('stations_weather_underground') }}
