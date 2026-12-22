-- Regle metier : la table finale a autant de releves que les donnees brutes
-- Le test echoue si la requete renvoie au moins une ligne (= si les 2 nombres sont differents)

with brut as (

    select
        (select count(*) from {{ source('raw', 'wu_ichtegem') }})
        + (select count(*) from {{ source('raw', 'wu_la_madeleine') }})
        + (select sum(jsonb_array_length(value))
           from {{ source('raw', 'infoclimat') }}
           cross join lateral jsonb_each(hourly)
           where key <> '_params') as nb_brut

),

final as (

    select count(*) as nb_final
    from {{ ref('fct_weather_observations') }}

)

select nb_brut, nb_final
from brut
cross join final
where nb_brut <> nb_final
