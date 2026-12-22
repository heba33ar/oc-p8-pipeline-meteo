-- Nettoyage des releves de la station La Madeleine (Weather Underground)
-- 1 ligne = 1 releve (toutes les 5 minutes)

-- Etape 1 : on enleve les unites ("56.8 °F" devient 56.8)
-- [^0-9.-] = tout ce qui n'est pas un chiffre, un point ou un signe moins
with nombres as (

    select
        sheet_name,
        "Time" as heure,
        "Wind" as vent_texte,
        regexp_replace("Temperature", '[^0-9.-]', '', 'g')::numeric as temperature_f,
        regexp_replace("Dew_Point", '[^0-9.-]', '', 'g')::numeric as point_rosee_f,
        regexp_replace("Humidity", '[^0-9.-]', '', 'g')::numeric as humidite,
        regexp_replace("Speed", '[^0-9.-]', '', 'g')::numeric as vent_mph,
        regexp_replace("Gust", '[^0-9.-]', '', 'g')::numeric as rafale_mph,
        regexp_replace("Pressure", '[^0-9.-]', '', 'g')::numeric as pression_in,
        regexp_replace("Precip__Rate_", '[^0-9.-]', '', 'g')::numeric as pluie_taux_in,
        regexp_replace("Precip__Accum_", '[^0-9.-]', '', 'g')::numeric as pluie_cumul_in,
        regexp_replace("Solar", '[^0-9.-]', '', 'g')::numeric as solaire,
        "UV"::numeric as uv
    from {{ source('raw', 'wu_la_madeleine') }}

)

-- Etape 2 : on construit la date et on convertit dans les unites d'InfoClimat
select
    'ILAMAD25' as station_id,
    -- "011024" + "00:04:00" -> 2024-10-01 00:04:00 (heure locale de la station)
    to_timestamp(sheet_name || ' ' || heure, 'DDMMYY HH24:MI:SS')::timestamp as observed_at,
    round((temperature_f - 32) * 5 / 9, 1) as temperature_c,
    round((point_rosee_f - 32) * 5 / 9, 1) as dew_point_c,
    humidite as humidity_pct,
    round(vent_mph * 1.609344, 1) as wind_speed_kmh,
    round(rafale_mph * 1.609344, 1) as wind_gust_kmh,
    vent_texte as wind_direction_text,
    round(pression_in * 33.8639, 1) as pressure_hpa,
    round(pluie_taux_in * 25.4, 2) as precip_rate_mm_h,
    round(pluie_cumul_in * 25.4, 2) as precip_accum_mm,
    solaire as solar_w_m2,
    uv as uv_index
from nombres
