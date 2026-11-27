-- =====================================================================
-- P4 · SCRIPT 3 · MASQUAGE STATIQUE DE LA BASE DE RECETTE
-- =====================================================================
-- ATTENTION : ce script DÉTRUIT les vraies valeurs. Il ne doit tourner QUE sur la COPIE
-- "boutique_recette", JAMAIS sur "boutique". Le script 02 s'en occupe (il ne le lance que sur la copie).
--
-- MASQUAGE STATIQUE = on remplace définitivement les vraies valeurs par des valeurs
-- inventées. C'est irréversible (contrairement au masquage dynamique qui ne change que l'affichage).
--
-- STRATÉGIE : on utilise PostgreSQL Anonymizer pour les noms / emails / villes (il sait
-- fabriquer de faux noms réalistes), et du SQL "maison" pour le reste (téléphone, dates,
-- IBAN, cartes, mots de passe). Les valeurs inventées sont calculées à partir de l'id de la ligne,
-- PAS à partir de la vraie valeur : impossible de remonter à l'original.
-- =====================================================================
\set ON_ERROR_STOP on

-- ---------------------------------------------------------------------
-- 1. Préparer l'extension Anonymizer
-- ---------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS anon CASCADE;
SELECT anon.init();            -- charge le dictionnaire de faux noms, emails, villes...
SELECT anon.version();         -- le cours demande une version >= 3.3 (correctifs de sécurité)

-- ---------------------------------------------------------------------
-- 2. Dire à Anonymizer QUOI remplacer par QUOI (les "règles de masquage")
-- ---------------------------------------------------------------------
-- Une règle = un SECURITY LABEL sur une colonne. Les fonctions fake_* fabriquent de fausses valeurs.
SECURITY LABEL FOR anon ON COLUMN ventes.clients.nom
  IS 'MASKED WITH FUNCTION anon.fake_last_name()';
SECURITY LABEL FOR anon ON COLUMN ventes.clients.prenom
  IS 'MASKED WITH FUNCTION anon.fake_first_name()';
-- (L'email n'est PAS masqué ici : la colonne email est UNIQUE, et fake_email() pourrait produire
--  deux fois la même adresse et faire échouer le masquage. On le fait en 4a avec l'id, ce qui
--  garantit l'unicité.)
SECURITY LABEL FOR anon ON COLUMN ventes.clients.ville
  IS 'MASKED WITH FUNCTION anon.fake_city()';

-- Si une fonction fake_* n'existe pas dans ta version, liste celles disponibles avec :
--   \df anon.fake*

-- ---------------------------------------------------------------------
-- 3. APPLIQUER le masquage statique : les vraies valeurs sont écrasées pour de bon
-- ---------------------------------------------------------------------
SELECT anon.anonymize_table('ventes.clients');

-- ---------------------------------------------------------------------
-- 4. Masquer à la main ce qu'Anonymizer ne fait pas ici (script "maison")
-- ---------------------------------------------------------------------
-- 4a. Email et téléphone.
--     Email : construit sur les FAUX nom/prénom déjà masqués + l'id (unicité garantie) +
--     le domaine example.org, réservé aux exemples : l'adresse ne peut appartenir à personne.
--     Téléphone : numéro inventé à partir de l'id (06 + 8 chiffres dérivés).
UPDATE ventes.clients
   SET email     = regexp_replace(lower(prenom), '[^a-z]', '', 'g') || '.'
                   || regexp_replace(lower(nom), '[^a-z]', '', 'g') || id || '@example.org',
       telephone = '06' || lpad(((id::bigint * 7919 + 12345) % 100000000)::text, 8, '0');

-- 4b. Date de naissance (si la colonne existe : vérifie son nom avec \d ventes.clients).
--     On génère une date entre 1950 et 2005 à partir de l'id.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_schema='ventes' AND table_name='clients' AND column_name='date_naissance') THEN
    UPDATE ventes.clients
       SET date_naissance = DATE '1950-01-01' + ((id::bigint * 7919) % 20000)::int;
  END IF;
END $$;

-- 4c. IBAN : on ne garde que des valeurs fictives. Surtout, on SUPPRIME la valeur chiffrée :
--     la clé de chiffrement de production ne doit JAMAIS exister dans l'environnement de recette.
UPDATE ventes.clients
   SET iban_affichage = 'FR76 **** **** ' || lpad((id % 10000)::text, 4, '0'),
       iban_chiffre   = NULL,
       -- Empreinte factice (idée de la binôme) : SHA-256 d'un texte inventé "anon-<id>".
       -- Le schéma reste identique à la production, mais la valeur ne vient d'aucun vrai IBAN.
       iban_hmac      = encode(digest('anon-' || id::text, 'sha256'), 'hex');

-- 4d. Paiements : faux titulaire, faux affichage de carte (préfixe 400000, réservé aux tests),
--     et le PAN chiffré est supprimé pour la même raison que l'IBAN.
UPDATE ventes.paiements
   SET titulaire     = anon.fake_first_name() || ' ' || anon.fake_last_name(),
       pan_affichage = '400000******' || lpad((id % 10000)::text, 4, '0'),
       pan_chiffre   = NULL,
       -- La date d'expiration fait aussi partie des données de carte : on la remplace
       -- par une date fictive (mois 01 à 12, année 2028 à 2030) dérivée de l'id.
       expiration    = lpad(((id % 12) + 1)::text, 2, '0') || '/' || (28 + (id % 3))::text;

-- 4e. Comptes : login anonymisé et TOUS les mots de passe remplacés par un même mot de passe
--     de recette, haché en bcrypt. Les développeurs se connectent avec "Recette2026!".
UPDATE ventes.utilisateurs
   SET login    = 'user_' || id,
       mdp      = crypt('Recette2026!', gen_salt('bf', 10)),
       mdp_algo = 'bf';

-- ---------------------------------------------------------------------
-- 5. Nettoyer les statistiques
-- ---------------------------------------------------------------------
-- PostgreSQL garde des statistiques (pg_stats) qui peuvent contenir de VRAIES valeurs
-- fréquentes. ANALYZE les recalcule à partir des données masquées (cours, J4).
ANALYZE;

\echo 'Masquage statique terminé sur la base de recette.'
