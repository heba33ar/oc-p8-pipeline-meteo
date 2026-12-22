-- Regle metier : l'humidite est un pourcentage, donc entre 0 et 100
-- Le test echoue si la requete renvoie au moins une ligne

select *
from {{ ref('fct_weather_observations') }}
where humidity_pct < 0 or humidity_pct > 100
