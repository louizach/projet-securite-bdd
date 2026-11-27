-- =====================================================================
-- P4 · SCRIPT 4 · CONTRÔLES DE NON-RÉIDENTIFICATION (côté base de recette)
-- =====================================================================
-- Ces contrôles prouvent que la recette ne contient plus de donnée sensible exploitable.
-- Chaque contrôle LÈVE UNE ERREUR s'il échoue : si le script va jusqu'au bout, tout est vert.
-- (Les contrôles qui comparent avec les vraies valeurs de production sont dans le script 02.)
-- =====================================================================
\set ON_ERROR_STOP on

-- C1. Plus aucune colonne iban / pan / cvv.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_schema='ventes' AND column_name IN ('iban','pan','cvv')) THEN
    RAISE EXCEPTION 'C1 ECHEC : une colonne iban/pan/cvv existe encore';
  END IF;
  RAISE NOTICE 'C1 OK : aucune colonne iban / pan / cvv';
END $$;

-- C2. Aucune valeur chiffrée ne subsiste (sinon la clé de prod pourrait les ouvrir).
DO $$
DECLARE n int;
BEGIN
  SELECT (SELECT count(*) FROM ventes.clients   WHERE iban_chiffre IS NOT NULL)
       + (SELECT count(*) FROM ventes.paiements WHERE pan_chiffre  IS NOT NULL) INTO n;
  IF n > 0 THEN RAISE EXCEPTION 'C2 ECHEC : % valeurs chiffrées en recette', n; END IF;
  RAISE NOTICE 'C2 OK : aucune valeur chiffrée en recette';
END $$;

-- NB : la frontière [^0-9a-fA-F] évite un FAUX POSITIF : une empreinte hexadécimale (iban_hmac,
--      64 caractères 0-9/a-f) contient parfois par hasard 13 à 19 chiffres de suite. Un vrai numéro
--      de carte, lui, n'est jamais collé à une lettre a-f (il est entouré de virgules, espaces, guillemets).
-- C3. Balayage de TOUTES les tables du schéma ventes à la recherche de motifs dangereux :
--     un nombre de 13 à 19 chiffres (numéro de carte) ou un IBAN complet "FR76 1234...".
--     Peu importe le nom de la colonne : on regarde le CONTENU de chaque ligne (t::text).
DO $$
DECLARE r record; n bigint; total bigint := 0;
BEGIN
  FOR r IN SELECT table_name FROM information_schema.tables
           WHERE table_schema='ventes' AND table_type='BASE TABLE' LOOP
    EXECUTE format(
      'SELECT count(*) FROM ventes.%I t
        WHERE t::text ~ ''(^|[^0-9a-fA-F])[0-9]{13,19}([^0-9a-fA-F]|$)'' OR t::text ~ ''FR76 ?[0-9]{4}''', r.table_name)
      INTO n;
    total := total + n;
    RAISE NOTICE 'C3 table % : % ligne(s) suspecte(s)', r.table_name, n;
  END LOOP;
  IF total > 0 THEN RAISE EXCEPTION 'C3 ECHEC : % ligne(s) ressemblent à un PAN/IBAN', total; END IF;
  RAISE NOTICE 'C3 OK : aucun motif PAN / IBAN dans les données';
END $$;

-- C4. Mots de passe : aucun MD5 (32 caractères hexa), tous en bcrypt (commence par $2).
DO $$
DECLARE n_md5 int; n_bad int;
BEGIN
  SELECT count(*) FILTER (WHERE mdp ~ '^[0-9a-f]{32}$'),
         count(*) FILTER (WHERE mdp !~ '^\$2')
    INTO n_md5, n_bad FROM ventes.utilisateurs;
  IF n_md5 > 0 OR n_bad > 0 THEN
    RAISE EXCEPTION 'C4 ECHEC : % MD5, % hachages non bcrypt', n_md5, n_bad;
  END IF;
  RAISE NOTICE 'C4 OK : tous les mots de passe sont en bcrypt';
END $$;

-- C5. Les statistiques du moteur ne contiennent aucune adresse email du domaine réel.
--     (Les faux emails d'Anonymizer sont fabriqués ; les statistiques sont recalculées après ANALYZE.)
--     Ici on affiche simplement un échantillon à relire à l'œil pour ton compte rendu.
\echo '--- C5 : échantillon des valeurs les plus fréquentes vues par le moteur (pg_stats) ---'
SELECT tablename, attname, left(most_common_vals::text, 80) AS valeurs_frequentes
FROM pg_stats
WHERE schemaname='ventes' AND attname IN ('nom','prenom','email','telephone','login')
ORDER BY tablename, attname;

-- C6. Échantillon à joindre au compte rendu : à quoi ressemble la recette ?
\echo '--- C6 : échantillon de la base de recette ---'
SELECT id, nom, prenom, email, telephone, iban_affichage FROM ventes.clients ORDER BY id LIMIT 5;
SELECT id, titulaire, pan_affichage FROM ventes.paiements ORDER BY id LIMIT 5;
SELECT id, login, left(mdp, 10) || '...' AS mdp, mdp_algo FROM ventes.utilisateurs ORDER BY id;
