-- Assemblage des releves des 3 sources avec les memes colonnes
-- 1 ligne = 1 releve d'une station a un moment donne
-- NULL = la source ne donne pas cette mesure

-- Etape 1 : les 2 stations Weather Underground ont deja les memes colonnes
with weather_underground as (

    select * from {{ ref('stg_wu_ichtegem') }}
    union all
    select * from {{ ref('stg_wu_la_madeleine') }}

)

-- Etape 2 : on empile InfoClimat et Weather Underground
select
    station_id,
    observed_at,   -- attention : heure UTC pour InfoClimat, heure locale pour Weather Underground
    temperature_c,
    dew_point_c,
    humidity_pct,
    pressure_hpa,
    wind_speed_kmh,
    wind_gust_kmh,
    wind_direction_deg,
    precip_1h_mm,
    precip_3h_mm,
    null as precip_rate_mm_h,
    null as precip_accum_mm,
    visibility_m,
    cloud_cover_octas,
    snow_depth_cm,
    weather_code_wmo,
    null as solar_w_m2,
    null as uv_index
from {{ ref('stg_infoclimat') }}

union all

select
    station_id,
    observed_at,
    temperature_c,
    dew_point_c,
    humidity_pct,
    pressure_hpa,
    wind_speed_kmh,
    wind_gust_kmh,
    -- direction en texte -> degres, comme InfoClimat (16 directions, 360 / 16 = 22.5 degres entre chaque)
    case wind_direction_text
        when 'North' then 0
        when 'NNE' then 22.5
        when 'NE' then 45
        when 'ENE' then 67.5
        when 'East' then 90
        when 'ESE' then 112.5
        when 'SE' then 135
        when 'SSE' then 157.5
        when 'South' then 180
        when 'SSW' then 202.5
        when 'SW' then 225
        when 'WSW' then 247.5
        when 'West' then 270
        when 'WNW' then 292.5
        when 'NW' then 315
        when 'NNW' then 337.5
    end as wind_direction_deg,
    null as precip_1h_mm,
    null as precip_3h_mm,
    precip_rate_mm_h,
    precip_accum_mm,
    null as visibility_m,
    null as cloud_cover_octas,
    null as snow_depth_cm,
    null as weather_code_wmo,
    solar_w_m2,
    uv_index
from weather_underground
