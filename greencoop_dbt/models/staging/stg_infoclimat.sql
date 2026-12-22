-- Releves des 4 stations InfoClimat
-- Au depart : 1 seule ligne qui contient tout le JSON. A la fin : 1 ligne = 1 releve

-- Etape 1 : une ligne par station ("00052" -> sa liste de releves)
with stations as (

    select
        s.key as station_id,
        s.value as liste_releves
    from {{ source('raw', 'infoclimat') }}
    cross join lateral jsonb_each(hourly) as s
    where s.key <> '_params'   -- _params est la liste des mesures, pas une station

),

-- Etape 2 : une ligne par releve
releves as (

    select
        station_id,
        jsonb_array_elements(liste_releves) as releve
    from stations

)

-- Etape 3 : une colonne par mesure (les unites sont deja bonnes)
-- nullif(x, '') : un texte vide devient NULL, sinon la conversion en nombre echoue
select
    station_id,
    (releve ->> 'dh_utc')::timestamp as observed_at,   -- heure UTC
    nullif(releve ->> 'temperature', '')::numeric as temperature_c,
    nullif(releve ->> 'point_de_rosee', '')::numeric as dew_point_c,
    nullif(releve ->> 'humidite', '')::numeric as humidity_pct,
    nullif(releve ->> 'vent_moyen', '')::numeric as wind_speed_kmh,
    nullif(releve ->> 'vent_rafales', '')::numeric as wind_gust_kmh,
    nullif(releve ->> 'vent_direction', '')::numeric as wind_direction_deg,
    nullif(releve ->> 'pression', '')::numeric as pressure_hpa,
    nullif(releve ->> 'pluie_1h', '')::numeric as precip_1h_mm,
    nullif(releve ->> 'pluie_3h', '')::numeric as precip_3h_mm,
    nullif(releve ->> 'visibilite', '')::numeric as visibility_m,
    nullif(releve ->> 'nebulosite', '')::numeric as cloud_cover_octas,
    nullif(releve ->> 'neige_au_sol', '')::numeric as snow_depth_cm,
    nullif(releve ->> 'temps_omm', '')::numeric as weather_code_wmo
from releves
