-- =====================================================================
-- P4 · SCRIPT 3b · MASQUAGE STATIQUE "MAISON" (variante SANS PostgreSQL Anonymizer)
-- =====================================================================
-- QUAND L'UTILISER ? Si l'extension Anonymizer refuse de masquer (erreur de droits ou de
-- configuration). Le sujet l'autorise : "PostgreSQL Anonymizer OU un script maison".
-- COMMENT ? SCRIPT_MASQUAGE=03b_masquage_recette_maison.sql PG=lab-pg-anon bash 02_generer_recette.sh
--
-- PRINCIPE : les faux noms/prénoms/villes sont choisis dans des listes fictives, à partir de
-- l'id de la ligne (pas de la vraie valeur) : impossible de remonter à l'original.
-- À ne lancer QUE sur la copie "boutique_recette" (le script 02 s'en assure).
-- =====================================================================
\set ON_ERROR_STOP on

CREATE EXTENSION IF NOT EXISTS pgcrypto;   -- pour crypt() et digest()

-- 1. Identité des clients : listes fictives. L'indice (id * N) % taille choisit un élément.
--    Les tableaux PostgreSQL commencent à 1, d'où le "1 +".
UPDATE ventes.clients SET
  prenom = (ARRAY['Alice','Hugo','Lea','Noah','Jade','Liam','Zoe','Adam','Mila','Ethan',
                  'Nina','Louis','Lina','Jules','Anna','Theo','Rose','Axel','Eva','Tom'])[1 + (id * 7) % 20],
  nom    = (ARRAY['Durand','Moreau','Simon','Laurent','Michel','Garcia','Roux','Fournier','Girard','Andre',
                  'Mercier','Blanc','Guerin','Boyer','Garnier','Chevalier','Francois','Perrin','Morin','Faure'])[1 + (id * 11) % 20],
  ville  = (ARRAY['Lyon','Nantes','Lille','Rennes','Dijon','Tours','Reims','Nancy','Brest','Amiens',
                  'Rouen','Limoges'])[1 + (id * 5) % 12];

-- 2. Email (unique grâce à l'id, domaine example.org réservé aux exemples) et téléphone inventé.
UPDATE ventes.clients
   SET email     = lower(prenom) || '.' || lower(nom) || id || '@example.org',
       telephone = '06' || lpad(((id::bigint * 7919 + 12345) % 100000000)::text, 8, '0');

-- 3. Date de naissance fictive (si la colonne existe), entre 1950 et 2005.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_schema='ventes' AND table_name='clients' AND column_name='date_naissance') THEN
    UPDATE ventes.clients SET date_naissance = DATE '1950-01-01' + ((id::bigint * 7919) % 20000)::int;
  END IF;
END $$;

-- 4. IBAN : valeurs fictives, valeur chiffrée supprimée (la clé de prod ne doit pas exister en recette).
UPDATE ventes.clients
   SET iban_affichage = 'FR76 **** **** ' || lpad((id % 10000)::text, 4, '0'),
       iban_chiffre   = NULL,
       iban_hmac      = encode(digest('anon-' || id::text, 'sha256'), 'hex');

-- 5. Paiements : faux titulaire (deux listes, autres multiplicateurs), carte de test 400000, expiration fictive.
UPDATE ventes.paiements
   SET titulaire     = (ARRAY['Alice','Hugo','Lea','Noah','Jade','Liam','Zoe','Adam','Mila','Ethan'])[1 + (id * 3) % 10]
                       || ' ' ||
                       (ARRAY['Durand','Moreau','Simon','Laurent','Michel','Garcia','Roux','Fournier'])[1 + (id * 5) % 8],
       pan_affichage = '400000******' || lpad((id % 10000)::text, 4, '0'),
       pan_chiffre   = NULL,
       expiration    = lpad(((id % 12) + 1)::text, 2, '0') || '/' || (28 + (id % 3))::text;

-- 6. Comptes : login anonymisé, mot de passe de recette unique, haché en bcrypt.
UPDATE ventes.utilisateurs
   SET login    = 'user_' || id,
       mdp      = crypt('Recette2026!', gen_salt('bf', 10)),
       mdp_algo = 'bf';

-- 7. Recalculer les statistiques (elles pourraient garder de vraies valeurs fréquentes).
ANALYZE;

\echo 'Masquage statique (variante maison) terminé sur la base de recette.'
