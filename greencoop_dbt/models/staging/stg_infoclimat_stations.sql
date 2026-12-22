-- Les 4 stations InfoClimat (colonne "stations" du JSON)
-- 1 ligne = 1 station

-- Etape 1 : une ligne par station
with stations as (

    select jsonb_array_elements(stations) as station
    from {{ source('raw', 'infoclimat') }}

)

-- Etape 2 : une colonne par information
select
    station ->> 'id' as station_id,
    station ->> 'name' as station_name,
    (station ->> 'latitude')::numeric as latitude,
    (station ->> 'longitude')::numeric as longitude,
    (station ->> 'elevation')::integer as elevation_m
from stations
