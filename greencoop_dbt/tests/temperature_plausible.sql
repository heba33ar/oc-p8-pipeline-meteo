-- Regle metier : dans la region, la temperature reste entre -25 et 45 degres
-- Le test echoue si la requete renvoie au moins une ligne

select *
from {{ ref('fct_weather_observations') }}
where temperature_c < -25 or temperature_c > 45
