#!/usr/bin/env bash
# =====================================================================
# P4 · SCRIPT 2 · GÉNÉRER LA BASE DE RECETTE (à lancer chaque semaine)
# =====================================================================
# C'EST QUOI UN FICHIER .sh ?
#   Une liste de commandes de terminal écrites dans un fichier, exécutées l'une après l'autre.
#   Ici, au lieu de taper 15 commandes à la main chaque semaine, on lance UNE seule commande :
#       bash 02_generer_recette.sh
#
# CE QUE FAIT CE SCRIPT :
#   1. Note l'empreinte (hachage) des vraies valeurs de production
#   2. Fait une COPIE de la base "boutique" -> "boutique_recette"
#   3. Lance le masquage (03_masquage_recette.sql) sur la copie uniquement
#   4. Lance les contrôles SQL (04_controles_recette.sql)
#   5. Compare les empreintes : aucune valeur réelle ne doit subsister
#   6. Exporte la recette dans un fichier .sql livrable aux développeurs
#   7. Cherche les vraies valeurs dans cet export (preuve finale), puis les efface
#
# PROGRAMMER CHAQUE SEMAINE (exemple, tous les lundis à 3 h du matin) avec cron :
#   0 3 * * 1  cd /chemin/vers/P4_projet_RGPD && bash 02_generer_recette.sh >> sorties/cron.log 2>&1
# =====================================================================

# Mode "strict" : le script s'arrête à la première erreur, sur une variable oubliée
# ou dans un tuyau (|) qui échoue. Sans ça, un script continue après une erreur.
set -euo pipefail

# ---------- RÉGLAGES : adapte ces 4 lignes à TON environnement ----------
PG="${PG:-lab-pg}"                         # nom du conteneur Docker (voir "docker ps")
PGPW="${PGPW:-Labo_Pg_2026!}"              # mot de passe de postgres (valeur du labo)
DBPROD="boutique"                          # la vraie base
DBREC="boutique_recette"                   # la copie anonymisée
# ------------------------------------------------------------------------

DOSSIER="$(cd "$(dirname "$0")" && pwd)"   # dossier où se trouve ce script
SORTIES="$DOSSIER/sorties"                 # on y range preuves et export
TMP="$(mktemp -d)"                         # dossier temporaire pour les vraies valeurs
mkdir -p "$SORTIES"

# Petite fonction : exécuter du SQL dans le conteneur, sur une base donnée.
#   -At = sortie brute, sans décor (pratique pour comparer des listes)
sql() { docker exec -i -e PGPASSWORD="$PGPW" -u postgres "$PG" psql -v ON_ERROR_STOP=1 -At -d "$1"; }
# Même chose mais avec la sortie jolie, pour les preuves.
sqlj() { docker exec -i -e PGPASSWORD="$PGPW" -u postgres "$PG" psql -v ON_ERROR_STOP=1 -d "$1"; }

# À la fin (même en cas d'erreur), on efface les fichiers qui contiennent de vraies valeurs.
nettoyer() { rm -rf "$TMP"; }
trap nettoyer EXIT

echo "=== 1/7 Empreintes des vraies valeurs de production ==="
# On calcule le SHA-256 de chaque valeur sensible : on peut comparer deux listes
# d'empreintes sans jamais recopier les vraies valeurs dans un rapport.
HASH="encode(sha256(convert_to(lower(%s),'UTF8')),'hex')"
echo "SELECT $(printf "$HASH" "email")              FROM ventes.clients WHERE email IS NOT NULL;"      | sql "$DBPROD" | sort > "$TMP/reel_email.sha"
echo "SELECT $(printf "$HASH" "telephone")          FROM ventes.clients WHERE telephone IS NOT NULL;"  | sql "$DBPROD" | sort > "$TMP/reel_tel.sha"
echo "SELECT $(printf "$HASH" "nom || ' ' || prenom") FROM ventes.clients;"                            | sql "$DBPROD" | sort > "$TMP/reel_nomprenom.sha"
echo "SELECT $(printf "$HASH" "login")              FROM ventes.utilisateurs;"                         | sql "$DBPROD" | sort > "$TMP/reel_login.sha"
# Empreintes HMAC des vrais IBAN (déjà des empreintes : pas de vrai IBAN manipulé).
echo "SELECT iban_hmac FROM ventes.clients WHERE iban_hmac IS NOT NULL;" | sql "$DBPROD" | sort > "$TMP/reel_iban.sha"
# Les vraies valeurs brutes (emails + téléphones) pour la recherche finale dans l'export.
echo "SELECT email FROM ventes.clients WHERE email IS NOT NULL UNION SELECT telephone FROM ventes.clients WHERE telephone IS NOT NULL;" \
  | sql "$DBPROD" > "$TMP/reel_brut.txt"
NB_PROD=$(echo "SELECT count(*) FROM ventes.clients;" | sql "$DBPROD")

echo "=== 2/7 Copie de la base de production ==="
# Une copie conforme. Attention : PostgreSQL refuse de copier une base si quelqu'un y est connecté.
docker exec -e PGPASSWORD="$PGPW" -u postgres "$PG" dropdb --if-exists "$DBREC"
docker exec -e PGPASSWORD="$PGPW" -u postgres "$PG" createdb -T "$DBPROD" "$DBREC"

echo "=== 3/7 Masquage statique (uniquement sur la copie !) ==="
# Par défaut : Anonymizer (03). Variante sans Anonymizer :
#   SCRIPT_MASQUAGE=03b_masquage_recette_maison.sql PG=lab-pg-anon bash 02_generer_recette.sh
sqlj "$DBREC" < "$DOSSIER/${SCRIPT_MASQUAGE:-03_masquage_recette.sql}"

echo "=== 4/7 Contrôles SQL ==="
sqlj "$DBREC" < "$DOSSIER/04_controles_recette.sql" 2>&1 | tee "$SORTIES/preuve_controles_sql.txt"

echo "=== 5/7 Comparaison des empreintes (attendu : 0 partout) ==="
# Même calcul côté recette.
echo "SELECT $(printf "$HASH" "email")              FROM ventes.clients WHERE email IS NOT NULL;"      | sql "$DBREC" | sort > "$TMP/rec_email.sha"
echo "SELECT $(printf "$HASH" "telephone")          FROM ventes.clients WHERE telephone IS NOT NULL;"  | sql "$DBREC" | sort > "$TMP/rec_tel.sha"
echo "SELECT $(printf "$HASH" "nom || ' ' || prenom") FROM ventes.clients;"                            | sql "$DBREC" | sort > "$TMP/rec_nomprenom.sha"
echo "SELECT $(printf "$HASH" "login")              FROM ventes.utilisateurs;"                         | sql "$DBREC" | sort > "$TMP/rec_login.sha"
echo "SELECT iban_hmac FROM ventes.clients WHERE iban_hmac IS NOT NULL;" | sql "$DBREC" | sort > "$TMP/rec_iban.sha"
NB_REC=$(echo "SELECT count(*) FROM ventes.clients;" | sql "$DBREC")

{
  echo "Preuve de non-réidentification - $(date '+%F %T')"
  # comm -12 affiche les lignes COMMUNES aux deux listes triées ; wc -l les compte.
  for t in email tel nomprenom login iban; do
    n=$(comm -12 "$TMP/reel_$t.sha" "$TMP/rec_$t.sha" | wc -l)
    echo "  valeurs '$t' identiques à la production : $n"
    [ "$n" -eq 0 ] || { echo "ECHEC : des valeurs réelles subsistent"; exit 1; }
  done
  echo "  nombre de clients : production=$NB_PROD  recette=$NB_REC  (volume réaliste conservé)"
} | tee "$SORTIES/preuve_empreintes.txt"

echo "=== 6/7 Export de la recette ==="
EXPORT="$SORTIES/boutique_recette_$(date +%F).sql"
# --no-security-labels et --exclude-extension=anon : l'export ne contient ni les règles de masquage
# ni l'extension (pg_dump version 17 ou plus, voir cours J4).
docker exec -e PGPASSWORD="$PGPW" -u postgres "$PG" pg_dump -d "$DBREC" \
    --no-security-labels --exclude-extension=anon > "$EXPORT"

echo "=== 7/7 Recherche des vraies valeurs dans l'export (attendu : 0) ==="
# grep -F -f : cherche dans l'export chaque ligne du fichier de vraies valeurs.
N=$( (grep -F -f "$TMP/reel_brut.txt" "$EXPORT" || true) | wc -l )
# Cherche aussi un numéro de carte ou un IBAN complet dans l'export.
# (frontière [^0-9a-fA-F] : on ignore les chiffres collés aux lettres a-f d'une empreinte hexadécimale)
C=$( (grep -E '(^|[^0-9a-fA-F])[0-9]{16}([^0-9a-fA-F]|$)|FR76 ?[0-9]{4}' "$EXPORT" || true) | wc -l )
{
  echo "Export : $EXPORT"
  echo "  vrais emails/téléphones retrouvés dans l'export : $N"
  echo "  motifs carte / IBAN complets retrouvés           : $C"
} | tee "$SORTIES/preuve_export.txt"
[ "$N" -eq 0 ] && [ "$C" -eq 0 ] || { echo "ECHEC : l'export n'est pas propre"; exit 1; }

# Rétention (idée de la binôme) : on supprime les anciens exports pour ne pas accumuler de données.
KEEP_DAYS="${KEEP_DAYS:-30}"
find "$SORTIES" -name 'boutique_recette_*.sql' -type f -mtime +"$KEEP_DAYS" -delete 2>/dev/null || true

echo
echo "TERMINÉ. Preuves dans : $SORTIES"
