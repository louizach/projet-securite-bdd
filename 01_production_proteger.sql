-- =====================================================================
-- P4 · SCRIPT 1 · PRODUCTION : PROTÉGER LES COLONNES SENSIBLES
-- =====================================================================
-- À QUOI ÇA SERT ?
--   La base "boutique" contient des données dangereuses en clair :
--     - IBAN lisible                      -> on le CHIFFRE
--     - numéro de carte (PAN) lisible     -> on le CHIFFRE + on garde un affichage masqué
--     - CVV stocké                        -> on le SUPPRIME (interdit par PCI DSS 3.3.1)
--     - mots de passe en MD5 (faibles)    -> on les HACHE avec bcrypt
--
-- COMMENT LE LANCER ? (depuis ton terminal, dans le dossier du projet)
--   docker exec -i -e PGPASSWORD='Labo_Pg_2026!' -u postgres lab-pg \
--       psql -d boutique < 01_production_proteger.sql
--   (remplace "lab-pg" par le conteneur où se trouve ta base, voir "docker ps")
--
-- SÉCURITÉ DU SCRIPT :
--   * Il peut être relancé sans casser : chaque étape vérifie si elle a déjà été faite.
--   * Si un contrôle échoue, l'étape s'annule toute seule (rien n'est supprimé).
-- =====================================================================

-- Si une commande échoue, on arrête tout (sinon psql continue et on ne voit rien).
\set ON_ERROR_STOP on

-- La clé de chiffrement. ATTENTION : valeur de LABO uniquement.
-- En vraie production, la clé est dans un coffre (Vault, KMS), JAMAIS dans un script.
\set cle 'Cle-Labo-P4-ne-pas-utiliser-en-prod'

-- On range la clé dans un "réglage de session" pour pouvoir la relire dans les blocs DO plus bas
-- (les variables psql comme :cle ne fonctionnent pas à l'intérieur d'un bloc DO).
SELECT set_config('p4.cle', :'cle', false);

-- 2e clé, DISTINCTE, pour l'empreinte HMAC de l'IBAN (idée reprise du script de la binôme).
-- Deux clés différentes : si l'une fuit, l'autre protège encore.
\set cle_hmac 'Cle-HMAC-IBAN-P4-labo-ne-pas-utiliser-en-prod'
SELECT set_config('p4.cle_hmac', :'cle_hmac', false);

-- ---------------------------------------------------------------------
-- ÉTAPE 0 : INVENTAIRE. On regarde ce qu'il y a avant de toucher.
-- ---------------------------------------------------------------------
-- Même requête qu'au Lab 1.3 : elle liste les colonnes dont le NOM ressemble à du sensible.
-- (Elle ne voit pas tout : une colonne "col3" pleine d'IBAN passerait inaperçue !)
\echo '=== ETAPE 0 : colonnes sensibles AVANT ==='
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'ventes'
  AND column_name ~* '(pan|cvv|iban|mdp|pass|naissance|email|tel|nom|adresse)'
ORDER BY table_name, column_name;

-- ---------------------------------------------------------------------
-- ÉTAPE 1 : activer pgcrypto (la boîte à outils de chiffrement de PostgreSQL)
-- ---------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------------------------------------------------------------------
-- ÉTAPE 2 : IBAN chiffré
-- ---------------------------------------------------------------------
-- Méthode "migration contrôlée" du cours (J4) :
--   1) ajouter de nouvelles colonnes   2) y copier la version chiffrée
--   3) VÉRIFIER qu'on sait tout redéchiffrer   4) seulement alors, supprimer le clair
\echo '=== ETAPE 2 : IBAN ==='
DO $$
DECLARE
  n_total int;   -- combien d'IBAN existent
  n_ok    int;   -- combien se redéchiffrent correctement
BEGIN
  -- Garde-fou : si la colonne "iban" n'existe plus, l'étape a déjà été faite.
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_schema='ventes' AND table_name='clients' AND column_name='iban') THEN

    -- iban_chiffre : l'IBAN chiffré (type bytea = suite d'octets)
    -- iban_affichage : version masquée pour l'écran, ex. "FR76 **** **** 0031"
    ALTER TABLE ventes.clients
      ADD COLUMN IF NOT EXISTS iban_chiffre   bytea,
      ADD COLUMN IF NOT EXISTS iban_affichage text,
      -- iban_hmac : empreinte à clé de l'IBAN. Elle permet de CHERCHER un client par IBAN
      -- (égalité) sans jamais déchiffrer, et sert de preuve de non-réidentification.
      ADD COLUMN IF NOT EXISTS iban_hmac      text;

    UPDATE ventes.clients
       SET iban_chiffre   = pgp_sym_encrypt(iban, current_setting('p4.cle'), 'cipher-algo=aes256'),
           iban_affichage = left(iban, 4) || ' **** **** ' || right(iban, 4),
           iban_hmac      = encode(hmac(iban, current_setting('p4.cle_hmac'), 'sha256'), 'hex')
     WHERE iban IS NOT NULL;

    -- CONTRÔLE : on redéchiffre tout et on compare avec le clair d'origine.
    SELECT count(*) FILTER (WHERE iban IS NOT NULL),
           count(*) FILTER (WHERE iban IS NOT NULL
                            AND pgp_sym_decrypt(iban_chiffre, current_setting('p4.cle')) = iban)
      INTO n_total, n_ok
      FROM ventes.clients;

    -- Si les deux chiffres diffèrent, on lève une erreur : PostgreSQL annule TOUT le bloc.
    IF n_total <> n_ok THEN
      RAISE EXCEPTION 'IBAN : % chiffrés sur %, on ne supprime rien', n_ok, n_total;
    END IF;

    ALTER TABLE ventes.clients DROP COLUMN iban;   -- le clair disparaît
    RAISE NOTICE 'IBAN : % valeurs chiffrées et vérifiées, colonne claire supprimée', n_ok;
  ELSE
    RAISE NOTICE 'IBAN : déjà traité, rien à faire';
  END IF;
END $$;

-- Index pour que la recherche par empreinte reste rapide.
CREATE INDEX IF NOT EXISTS clients_iban_hmac_idx ON ventes.clients (iban_hmac);

-- ---------------------------------------------------------------------
-- ÉTAPE 3 : numéro de carte (PAN) chiffré + CVV supprimé
-- ---------------------------------------------------------------------
-- PCI DSS 3.5.1 : le PAN doit être illisible là où il est stocké.
-- PCI DSS 3.4.1 : affichage masqué, au maximum 6 premiers + 4 derniers chiffres.
-- PCI DSS 3.3.1 : le CVV ne doit JAMAIS être conservé après l'autorisation.
-- (Alternative citée par le sujet : la tokenisation, c'est-à-dire remplacer le PAN par un jeton
--  sans valeur ; ici on a choisi le chiffrement, plus simple à montrer au labo.)
\echo '=== ETAPE 3 : PAN et CVV ==='
DO $$
DECLARE
  n_total int;
  n_ok    int;
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_schema='ventes' AND table_name='paiements' AND column_name='pan') THEN

    ALTER TABLE ventes.paiements
      ADD COLUMN IF NOT EXISTS pan_chiffre   bytea,
      ADD COLUMN IF NOT EXISTS pan_affichage text;

    UPDATE ventes.paiements
       SET pan_chiffre   = pgp_sym_encrypt(pan, current_setting('p4.cle'), 'cipher-algo=aes256'),
           -- 6 premiers + étoiles + 4 derniers : 4970000829348951 -> 497000******8951
           pan_affichage = left(pan, 6) || repeat('*', length(pan) - 10) || right(pan, 4);

    SELECT count(*),
           count(*) FILTER (WHERE pgp_sym_decrypt(pan_chiffre, current_setting('p4.cle')) = pan)
      INTO n_total, n_ok
      FROM ventes.paiements;

    IF n_total <> n_ok THEN
      RAISE EXCEPTION 'PAN : % chiffrés sur %, on ne supprime rien', n_ok, n_total;
    END IF;

    ALTER TABLE ventes.paiements DROP COLUMN pan;
    ALTER TABLE ventes.paiements DROP COLUMN IF EXISTS cvv;   -- le CVV n'est plus stocké, point.
    RAISE NOTICE 'PAN : % valeurs chiffrées, PAN clair et CVV supprimés', n_ok;
  ELSE
    RAISE NOTICE 'PAN : déjà traité, rien à faire';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- ÉTAPE 4 : mots de passe hachés avec bcrypt
-- ---------------------------------------------------------------------
-- Aujourd'hui : MD5 sans sel (32 caractères hexa), cassable en quelques secondes.
-- Problème : on ne connaît pas les mots de passe en clair, donc on ne peut pas les re-hacher.
-- Astuce du cours (J4) : on "enveloppe" l'ancien hachage dans du bcrypt : bcrypt(md5(mdp)).
--   -> protégé tout de suite, sans forcer personne à changer son mot de passe.
--   -> à la prochaine connexion réussie, l'application recalculera un vrai Argon2id.
-- La colonne mdp_algo mémorise quelle méthode a été utilisée.
\echo '=== ETAPE 4 : mots de passe ==='
ALTER TABLE ventes.utilisateurs
  ADD COLUMN IF NOT EXISTS mdp_algo text NOT NULL DEFAULT 'md5';

UPDATE ventes.utilisateurs
   SET mdp      = crypt(mdp, gen_salt('bf', 12)),   -- 'bf' = bcrypt, 12 = coût (plus c'est haut, plus c'est lent)
       mdp_algo = 'bf(md5)'
 WHERE mdp_algo = 'md5'
   AND mdp ~ '^[0-9a-f]{32}$';                      -- on ne touche que ce qui ressemble à du MD5

-- Pour vérifier un mot de passe ensuite (c'est ce que fera l'application) :
--   SELECT login FROM ventes.utilisateurs
--    WHERE login = 'admin' AND mdp = crypt(md5('admin'), mdp);

-- ---------------------------------------------------------------------
-- ÉTAPE 5 : effacer les vieux octets
-- ---------------------------------------------------------------------
-- DROP COLUMN ne réécrit pas le fichier de la table : les anciens octets en clair traînent
-- encore sur le disque. VACUUM FULL réécrit la table proprement.
-- (Il reste aussi les anciennes SAUVEGARDES et les WAL : à traiter par rotation, voir le guide.)
\echo '=== ETAPE 5 : VACUUM FULL ==='
VACUUM FULL ventes.clients;
VACUUM FULL ventes.paiements;
VACUUM FULL ventes.utilisateurs;

-- ---------------------------------------------------------------------
-- ÉTAPE 6 : PREUVES (à copier dans ton compte rendu !)
-- ---------------------------------------------------------------------
\echo '=== PREUVE 1 : plus aucune colonne iban / pan / cvv (attendu : 0 ligne) ==='
SELECT table_name, column_name
FROM information_schema.columns
WHERE table_schema='ventes' AND column_name IN ('iban','pan','cvv');

\echo '=== PREUVE 2 : paiements, affichage masqué + valeur chiffrée ==='
SELECT id, titulaire, pan_affichage, left(encode(pan_chiffre,'hex'), 12) || '...' AS pan_chiffre
FROM ventes.paiements ORDER BY id LIMIT 3;

\echo '=== PREUVE 3 : clients, IBAN masqué + chiffré ==='
SELECT id, nom, iban_affichage, left(encode(iban_chiffre,'hex'), 12) || '...' AS iban_chiffre,
       left(iban_hmac, 12) || '...' AS iban_hmac
FROM ventes.clients ORDER BY id LIMIT 3;

\echo '=== PREUVE 4 : mots de passe en bcrypt (attendu : début "$2a$12$") ==='
SELECT login, left(mdp, 10) || '...' AS mdp, mdp_algo FROM ventes.utilisateurs ORDER BY id;

\echo '=== PREUVE 5 : mauvaise clé = refus (attendu : ERREUR "Wrong key or corrupt data") ==='
\set ON_ERROR_STOP off
SELECT pgp_sym_decrypt(pan_chiffre, 'mauvaise-cle') FROM ventes.paiements LIMIT 1;
\set ON_ERROR_STOP on
