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
| `greencoop_dbt/` | Projet DBT (à venir) |
| `deploy/aws/` | Déploiement AWS (à venir) |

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
6. *(à compléter au fil du projet : DBT, tests, documentation)*

Versions testées : PostgreSQL 16, abctl v0.30.4, dbt-core 1.12.8, dbt-postgres 1.11.0, pandas 3.1.2, openpyxl 3.1.5.
