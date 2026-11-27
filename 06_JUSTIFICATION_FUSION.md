# Comparaison et fusion des scripts — justification de chaque décision

Deux jeux de scripts existaient : la version **A** (dossier `P4_projet_RGPD`) et la version **B** (5 scripts `.sh` de la binôme, conçus pour s'exécuter *dans* les conteneurs). Ce document sert aussi de base à la partie « justification » du rapport.

## 1. Anomalies relevées dans la version B (avant toute exécution)

| # | Script | Constat | Gravité |
|---|---|---|---|
| B1 | 01, 02, 03 | La fonction `pg_local()` exige 2 arguments, mais 8 appels lui passent le SQL par `<<SQL`. Avec `set -u`, le script s'arrête sur « `$2: unbound variable` ». **Reproduit en test** : les corps SQL principaux ne s'exécuteraient jamais. | Bloquante |
| B2 | 01 | `ALTER SYSTEM …; SELECT pg_reload_conf();` envoyé en un seul `-c` : `ALTER SYSTEM` refuse de s'exécuter dans une commande multiple (à confirmer sur le labo). | Bloquante probable |
| B3 | 01, 02 | Le `pg_hba.conf` est réécrit, avec seulement `host boutique … +r_humains`. Les appels suivants se connectent en **`postgres` sur `boutique` en TCP** : ils seraient refusés. Le script s'enferme dehors. | Élevée |
| B4 | 01, 02, 05 | Hors sujet P4 : RBAC, RLS, SCRAM, `pg_hba`, TLS, MariaDB sont les labs J2/J4/J5 d'autres projets. Ils modifient fortement la base (suppression de rôles, `DROP USER root`) sans lien avec le cahier des charges. | Risque / hors périmètre |
| B5 | 03 | Masquage incomplet : `date_naissance`, `ville`, `expiration` et `login` restent **réels** dans la recette. Cela contredit « aucune valeur réelle ne subsiste ». | Élevée |
| B6 | 03 | La clé (`passphrase.txt`) est stockée à côté de la sauvegarde chiffrée : le cours dit qu'une clé à côté des données ne protège rien. | Moyenne |
| B7 | 03 | Preuve limitée : seuls email et téléphone sont comparés ; boucles d'une requête par ligne (400 appels). | Moyenne |
| B8 | 04 | Si `crontab` est absent du conteneur, le test affiche **PASS** alors que rien n'est planifié (faux positif). Le script 03 doit aussi être copié à la main dans le conteneur. | Moyenne |
| B9 | 03, 04 | La recette est produite dans le conteneur, sans livraison au développeur (pas de `docker cp`). | Faible |

## 2. Décision

**On exécute la version A (3 scripts + contrôles) enrichie de 4 idées de la version B. On n'exécute pas les scripts B 01, 02, 03 et 05 pour le P4.**

| Élément | Décision | Justification (risque / exigence) |
|---|---|---|
| Colonne `iban_hmac` (B02) | **Repris** dans A (01 et 03) | Permet de rechercher par IBAN sans déchiffrer (minimisation de l'accès aux clés) ; sert de preuve : on compare les empreintes réelles et celles de la recette. |
| `iban_hmac` factice = SHA-256 de `anon-<id>` (B03) | **Repris** (03) | Garde le même schéma que la production sans dériver d'un vrai IBAN. |
| Rétention des anciens exports (B04) | **Repris** (02, `KEEP_DAYS`, 30 jours) | Évite d'accumuler des fichiers ; cohérent avec la durée du registre. |
| Colonne « Mesures techniques » du registre et mention art. 25/32 (B02) | **Repris** (05) | Relie chaque mesure à l'exigence RGPD, ce que demande le barème (4 points). |
| Style PASS/FAIL des tests (B01 à B05) | **Principe conservé** : contrôles qui lèvent une erreur (04) et comparaisons à 0 (02) | Le barème accepte « test automatisé » comme preuve. |
| Masquage de `date_naissance`, `ville`, `expiration`, `login` | **Conservé dans A, absent de B** | Corrige B5 : aucune valeur réelle ne doit subsister. |
| Exécution depuis l'hôte (`docker exec`) | **Conservé dans A** | Évite B1, B8, B9 : pas de copie manuelle, la recette arrive sur l'ordinateur. |
| Contrôle de l'export (grep des vraies valeurs, scan PAN/IBAN) | **Conservé dans A** | Prouve que le **fichier livré** est propre, pas seulement la base. |
| Sauvegarde chiffrée GPG + SHA-256 (B03) | **Non retenu pour P4** | Hors cahier des charges ; passphrase à côté du fichier (B6). À citer dans le rapport comme amélioration possible. |
| TLS, pg_hba, RBAC, RLS, MariaDB (B01, B02 partie TLS, B05) | **Non exécuté** | Hors périmètre P4 et risque de verrouillage (B3). Ces scripts peuvent servir à un autre projet, après correction de B1 et B2. |
| Planification hebdomadaire (B04) | **Reprise comme idée**, via `cron` ou le Planificateur de tâches Windows sur la machine hôte | Le sujet demande une copie « générée automatiquement chaque semaine » ; planifier depuis l'hôte évite le piège du `crontab` absent. |

## 3. Pour planifier chaque semaine (à décrire dans le rapport)

- **Linux/WSL** : `0 3 * * 1 cd /chemin/P4_projet_RGPD && PG=lab-pg-anon bash 02_generer_recette.sh >> sorties/cron.log 2>&1`
- **Windows** : Planificateur de tâches, action `wsl.exe` (ou `bash.exe`) avec la même commande, déclencheur « hebdomadaire ».

## 4. Limites à écrire dans le rapport

- Production et recette sont dans la **même instance** PostgreSQL du labo ; en réel, ce seraient deux serveurs.
- Les clés de chiffrement sont dans les scripts (valeurs de labo) ; en réel, elles sont dans un coffre de clés.
- Les anciennes sauvegardes et WAL de la production contiennent encore les anciennes valeurs en clair.
- Les scripts ont été relus et testés pour la syntaxe, mais pas exécutés sur la base réelle avant ce document.

## 5. Corrections après le premier essai réel

| Date | Constat | Cause | Correction |
|---|---|---|---|
| 27/11/2026 | Le contrôle C3 s'arrête avec « 2 lignes ressemblent à un PAN/IBAN » sur `clients`. | Faux positif : la règle « 13 à 19 chiffres de suite » se déclenchait sur l'empreinte hexadécimale `iban_hmac` (64 caractères mêlant chiffres et lettres a-f). | La frontière du motif est devenue `[^0-9a-fA-F]` (04 et 02) : un vrai numéro de carte n'est jamais collé à une lettre hexadécimale. À vérifier par la requête de diagnostic avant de relancer. |
| 27/11/2026 | Anonymizer refuse d'appliquer `anon.anonymize_table`. | À préciser (message d'erreur tronqué). | Variante `03b_masquage_recette_maison.sql`, autorisée par le sujet. |
