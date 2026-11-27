# P4 — Chaîne de données conforme RGPD

Projet du module *Sécurité des bases de données* (Master MSI). Il protège les colonnes sensibles de la base `boutique`, génère une copie de recette sans aucune valeur réelle, prouve cette absence et documente les traitements.

> Environnement : labo Docker du cours (conteneur `lab-pg-anon`, PostgreSQL + PostgreSQL Anonymizer 3.3.2 + pgcrypto 1.4). **Toutes les clés et mots de passe de ce dépôt sont des valeurs de labo.** Ne jamais les réutiliser en production. Aucune donnée réelle n'est versionnée.

## Contenu

| Fichier | Rôle |
|---|---|
| `01_production_proteger.sql` | Chiffre IBAN et PAN (AES-256), ajoute l'empreinte HMAC de l'IBAN, supprime le CVV, hache les mots de passe (bcrypt), affiche 5 preuves |
| `02_generer_recette.sh` | Chaîne complète en 7 étapes : empreintes, copie, masquage, contrôles, comparaison, export, recherche dans l'export |
| `03b_masquage_recette_maison.sql` | Masquage statique « maison » de la copie (variante retenue) |
| `03_masquage_recette.sql` | Variante avec PostgreSQL Anonymizer (l'application du masquage a été refusée dans notre environnement, voir le rapport §5.4) |
| `04_controles_recette.sql` | Contrôles C1 à C6 sur la recette ; une erreur est levée en cas d'échec |
| `05_registre_traitements.md` | Extrait du registre des traitements (RGPD art. 30) |
| `06_JUSTIFICATION_FUSION.md` | Comparaison de deux jeux de scripts et justification des choix |
| `sorties/` | Preuves produites par les scripts (contrôles, empreintes, export de la recette) |

## Prérequis

- Docker Desktop lancé, et le labo démarré (`docker compose up -d --build` dans le dossier du kit).
- Un terminal `bash` (WSL ou Git Bash sous Windows).
- La base `boutique` présente dans le conteneur `lab-pg-anon`.

## Exécution (dans cet ordre)

**1. Protéger la production** (une seule fois ; le script vérifie chaque étape et peut être relancé sans dommage) :

```bash
docker exec -i -u postgres lab-pg-anon psql -d boutique < 01_production_proteger.sql
```

⚠️ Ce script supprime des colonnes en clair. Faites d'abord une sauvegarde de secours **hors du dépôt** :
`docker exec -u postgres lab-pg-anon pg_dump -d boutique > ../secours_P4_PRIVE/secours_avant_P4.sql`

**2. Générer la recette et les preuves** (rejouable à volonté) :

```bash
SCRIPT_MASQUAGE=03b_masquage_recette_maison.sql PG=lab-pg-anon bash 02_generer_recette.sh
```

Il se termine par `TERMINÉ`. Il s'arrête avec `ECHEC` si une valeur réelle subsiste.

| Variable | Rôle | Défaut |
|---|---|---|
| `PG` | Nom du conteneur | `lab-pg` |
| `PGPW` | Mot de passe de `postgres` | valeur du labo |
| `SCRIPT_MASQUAGE` | Script de masquage utilisé | `03_masquage_recette.sql` |
| `KEEP_DAYS` | Rétention des exports (jours) | `30` |

Les preuves sont écrites dans `sorties/` : `preuve_controles_sql.txt`, `preuve_empreintes.txt`, `preuve_export.txt`, et l'export `boutique_recette_AAAA-MM-JJ.sql`.

## Planification hebdomadaire (proposition)

Depuis la machine hôte, par exemple avec `cron` (le conteneur n'a pas toujours de `crontab`) :

```
0 3 * * 1  cd /chemin/vers/P4_projet_RGPD && PG=lab-pg-anon SCRIPT_MASQUAGE=03b_masquage_recette_maison.sql bash 02_generer_recette.sh >> sorties/cron.log 2>&1
```

Sous Windows : une tâche hebdomadaire du Planificateur de tâches qui lance la même commande via WSL.

## Limites principales

Production et recette sont dans la même instance ; les clés sont dans les scripts (labo) ; les identifiants (`id`) sont conservés, donc la recette est *fortement pseudonymisée* plutôt qu'anonyme ; les anciennes sauvegardes de la production contiennent encore les anciennes valeurs. Détail complet dans le rapport (§9).
