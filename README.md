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
| `greencoop_dbt/` | Projet DBT (à venir) |
| `deploy/aws/` | Déploiement AWS (à venir) |

## Lancer le projet en local

1. Copier `.env.example` en `.env` et choisir un mot de passe
2. Démarrer PostgreSQL : `docker compose up -d`
3. Installer et lancer Airbyte : `abctl local install`
4. *(à compléter au fil du projet : DBT, tests, documentation)*
