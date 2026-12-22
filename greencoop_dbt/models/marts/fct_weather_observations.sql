-- Table de faits : tous les releves meteo des 6 stations
-- 1 ligne = 1 releve d'une station a un moment donne
-- station_id fait le lien avec dim_weather_stations

-- Index 1 (station + date) : jointure avec les stations, et filtre sur une station
--   unique : une station ne peut pas avoir 2 releves au meme moment
-- Index 2 (date) : filtre ou moyenne sur une periode, toutes stations confondues
{{ config(
    indexes=[
        {'columns': ['station_id', 'observed_at'], 'unique': True},
        {'columns': ['observed_at']}
    ]
) }}

select
    -- identifiant unique du releve, ex. "07015_2024-10-05 00:00:00"
    station_id || '_' || observed_at as observation_id,
    *
from {{ ref('int_weather_observations') }}
