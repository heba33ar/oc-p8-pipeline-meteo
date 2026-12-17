"""
Conversion des fichiers Excel Weather Underground en CSV.

Pourquoi ce script ?
Chaque fichier Excel contient un onglet par jour (011024 = 01/10/2024) et la
colonne "Time" ne contient que l'heure. Le connecteur File d'Airbyte lit tous
les onglets dans une seule table et perd le nom de l'onglet : la date est perdue
(teste le 17/12/2026 : 1 899 lignes, chaque heure presente 7 fois).

Ce que fait le script : il copie chaque onglet tel quel et ajoute une colonne
"sheet_name" avec le nom de l'onglet. Aucune valeur n'est modifiee (les unites
restent en texte, ex. "56.8 °F") : toutes les transformations sont faites
ensuite dans DBT. Les lignes entierement vides sont ignorees (Airbyte les
ignorait deja).

Utilisation : python scripts/excel_vers_csv.py
"""

import os

import pandas as pd

URL_BASE = "https://s3.eu-west-1.amazonaws.com/course.oc-static.com/projects/922_Data+Engineer/922_P8/"

# Fichier Excel source (sur le S3 d'OpenClassrooms) -> nom du CSV produit
FICHIERS = {
    "Weather+Underground+-+Ichtegem%2C+BE.xlsx": "wu_ichtegem.csv",
    "Weather+Underground+-+La+Madeleine%2C+FR.xlsx": "wu_la_madeleine.csv",
}

DOSSIER_SORTIE = "data/csv"


def convertir(url, chemin_csv):
    # sheet_name=None : on lit TOUS les onglets (un dictionnaire {nom_onglet: tableau})
    # dtype=str : on garde tout en texte, comme dans le fichier d'origine
    onglets = pd.read_excel(url, sheet_name=None, dtype=str)

    tableaux = []
    for nom_onglet, df in onglets.items():
        # On enleve les lignes completement vides (1 par onglet, juste sous l'en-tete)
        df = df.dropna(how="all")
        # La seule information ajoutee : le nom de l'onglet, qui porte la date
        df["sheet_name"] = nom_onglet
        print(f"  onglet {nom_onglet} : {len(df)} lignes")
        tableaux.append(df)

    resultat = pd.concat(tableaux, ignore_index=True)
    resultat.to_csv(chemin_csv, index=False, encoding="utf-8")
    print(f"  -> {chemin_csv} : {len(resultat)} lignes, {len(resultat.columns)} colonnes")
    return resultat


if __name__ == "__main__":
    os.makedirs(DOSSIER_SORTIE, exist_ok=True)
    for fichier, nom_csv in FICHIERS.items():
        print(f"Conversion de {fichier}")
        convertir(URL_BASE + fichier, os.path.join(DOSSIER_SORTIE, nom_csv))
