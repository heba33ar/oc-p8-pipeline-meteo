# GreenCoop – Forecast 2.0 : pipeline ELT de données météorologiques

Projet 8 du parcours Data Engineer (OpenClassrooms) : *Construisez et testez une infrastructure de données*.

## Objectif

Ingérer les relevés de 6 stations météo (réseau InfoClimat et stations amateurs Weather Underground), les transformer en un schéma en étoile dans PostgreSQL et contrôler leur qualité, pour alimenter les modèles de prévision de la demande d'électricité des Data Scientists de GreenCoop.

## Stack technique

- **Docker / Docker Compose** : base PostgreSQL en local
- **Airbyte** (installé avec `abctl`) : ingestion des données brutes (approche ELT)
- **DBT Core + dbt-postgres** : transformations, tests de qualité, documentation
- **AWS** : RDS (PostgreSQL), EC2 (Airbyte), ECS (exécution planifiée de DBT), CloudWatch (logs et monitoring), Secrets Manager

## Organisation du dépôt

| Fichier / dossier | Rôle |
|---|---|
| `docker-compose.yml` | Base PostgreSQL locale (port 5433) |
| `.env.example` | Variables à copier dans `.env` (jamais commité) |
| `scripts/excel_vers_csv.py` | Convertit les 2 fichiers Excel Weather Underground en CSV en ajoutant le nom de l'onglet (= la date), valeurs inchangées |
| `data/csv/` | Les 2 CSV produits, lus par Airbyte via le lien GitHub |
| `Dockerfile` | Image Docker de DBT, la même en local et sur AWS |
| `greencoop_dbt/` | Projet DBT : `staging` (nettoyage par source), `intermediate` (assemblage), `marts` (schéma en étoile), `seeds` (les 2 stations Weather Underground) |
| `deploy/aws/` | Configuration de l'agent CloudWatch (envoi des logs Airbyte du serveur EC2) |

## Lancer le projet en local

1. Copier `.env.example` en `.env` et choisir un mot de passe
2. Démarrer PostgreSQL : `docker compose up -d` (port 5433)
3. Installer et lancer Airbyte : `brew tap airbytehq/tap && brew install abctl`, puis `abctl local install` (interface sur http://localhost:8000, identifiants avec `abctl local credentials`)
4. Installer DBT dans un environnement Python 3.11 :
   ```bash
   python3.11 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   ```
5. Convertir les fichiers Excel en CSV (le connecteur Airbyte perd le nom des onglets, qui porte la date) :
   ```bash
   pip install -r scripts/requirements.txt
   python scripts/excel_vers_csv.py
   ```
6. Lancer les transformations DBT (une fois les données chargées par Airbyte dans le schéma `raw`) :
   ```bash
   cd greencoop_dbt
   set -a; source ../.env; set +a
   dbt seed
   dbt run
   dbt test            # 13 tests de qualité
   dbt docs generate   # documentation et lineage
   dbt docs serve      # ouvre la documentation sur http://localhost:8080
   ```
7. Ou lancer DBT avec Docker (stations, transformations et tests) :
   ```bash
   docker build -t greencoop-dbt .
   docker run --rm --env-file .env -e POSTGRES_HOST=host.docker.internal -e POSTGRES_PORT=5433 greencoop-dbt
   ```

## Modèle de données

Schéma en étoile dans `analytics_marts` :

- `fct_weather_observations` : 1 ligne = 1 relevé d'une station à un moment donné (4 950 lignes)
- `dim_weather_stations` : 1 ligne = 1 station (6 lignes), reliée par `station_id`
- Index : `(station_id, observed_at)` unique et `(observed_at)` sur la table de faits, `(station_id)` unique sur les stations

## Tests de qualité

`dbt test` lance 13 tests après chaque transformation :

| Type | Nombre | Ce qui est vérifié |
|---|---|---|
| Unicité | 2 | pas de station ni de relevé en double |
| Valeurs non nulles | 6 | station, date, température, direction du vent... |
| Relation | 1 | chaque relevé a une station connue |
| Valeurs autorisées | 1 | réseau d'origine connu |
| Règles métier | 3 | température de -25 à 45 °C, humidité de 0 à 100 %, aucun relevé perdu |

Résultat du 22/12/2026, identique en local et sur AWS : 12 réussis, 1 avertissement, 0 erreur. L'avertissement signale 88 relevés sur 4 950 (1,8 %) sans direction du vent : ces cases sont déjà vides dans les fichiers d'origine.

Limite connue : les heures InfoClimat sont en UTC, celles de Weather Underground en heure locale (UTC+2 en octobre).

Versions testées : PostgreSQL 16, abctl v0.30.4, dbt-core 1.12.8, dbt-postgres 1.11.0, pandas 3.1.2, openpyxl 3.1.5.
