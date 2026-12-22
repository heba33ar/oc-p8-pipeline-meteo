# Image Docker de DBT : la meme en local et sur AWS (ECS)
FROM python:3.11-slim

WORKDIR /app

# Memes versions de DBT que dans l'environnement local
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Le projet DBT. Aucun mot de passe ici : il sera donne au lancement
COPY greencoop_dbt/ .

# Commande lancee au demarrage : stations, transformations, puis tests
CMD ["sh", "-c", "dbt seed && dbt run && dbt test"]
