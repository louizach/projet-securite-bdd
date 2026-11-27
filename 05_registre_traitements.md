# Registre des traitements (extrait simplifié) — Boutique en ligne

*Document inspiré de l'article 30 du RGPD, version simplifiée pour le projet P4.*
*Les durées de conservation sont **indicatives** (fixées pour le projet) : à confirmer avec le DPO ou le référentiel CNIL avant tout usage réel.*

**Responsable du traitement** : la boutique (à compléter avec le nom de la société)
**Dernière mise à jour** : 27/11/2026

## Le registre

| N° | Traitement | Tables | Finalité | Base légale (art. 6) | Données traitées | Durée de conservation | Mesures techniques (art. 25 et 32) |
|---|---|---|---|---|---|---|---|
| T1 | Gestion de la clientèle | `ventes.clients` | Gérer les comptes clients, livrer et facturer les commandes | Exécution du contrat (6.1.b) | Nom, prénom, email, téléphone, ville, région, date de naissance, `iban_chiffre`, `iban_affichage`, `iban_hmac` | Durée de la relation commerciale, puis archivage intermédiaire de 3 ans après le dernier achat | IBAN chiffré AES-256 (pgcrypto) ; affichage masqué ; empreinte HMAC pour la recherche sans déchiffrement ; accès par rôles |
| T2 | Paiement par carte | `ventes.paiements` | Encaisser les commandes | Exécution du contrat (6.1.b) | Titulaire, `pan_chiffre`, `pan_affichage` (6+4), date d'expiration | PAN : le temps nécessaire à la preuve en cas de litige (13 mois, à valider) ; **CVV jamais conservé** | PAN chiffré AES-256 ; CVV et PAN clair supprimés (PCI DSS 3.3.1, 3.4.1, 3.5.1) |
| T3 | Comptes d'accès | `ventes.utilisateurs` | Authentifier les utilisateurs du back-office | Intérêt légitime (6.1.f) : sécurité des accès | Identifiant, `mdp` haché, `mdp_algo`, rôle | Durée de l'habilitation, suppression à la révocation du compte | bcrypt coût 12, migration vers Argon2id à la prochaine connexion |
| T4 | Facturation et comptabilité | `ventes.commandes` | Établir les factures, respecter les obligations comptables | Obligation légale (6.1.c) | Référence commande, client, région, montant, statut | 10 ans (obligations comptables et commerciales) | Droits par colonne, sauvegardes chiffrées |
| T5 | Base de recette pour les développeurs | `boutique_recette` (copie) | Tester l'application sans donnée personnelle réelle | Minimisation et protection dès la conception (art. 5.1.c et 25) | Données fictives uniquement | Régénérée chaque semaine ; anciens exports supprimés après 30 jours | Masquage statique, aucune clé de production, contrôles de non-réidentification (empreintes SHA-256, scans PAN/IBAN) |

## Points à défendre à l'oral

1. **Minimisation (art. 5.1.c)** : le CVV n'est pas conservé du tout, le PAN n'est lisible nulle part.
2. **Protection dès la conception (art. 25)** : la recette est fabriquée sans valeur réelle, au lieu d'être une copie de la production.
3. **Sécurité (art. 32)** : chiffrement des colonnes sensibles, hachage des mots de passe, tests de non-réidentification rejouables.
4. **Anonymisation ou pseudonymisation ?** Les valeurs de la recette sont calculées à partir de l'identifiant de ligne, sans table de correspondance avec les vraies valeurs. Si c'est irréversible, la recette sort du champ du RGPD ; sinon elle reste pseudonymisée (art. 4.5).
5. **Limites connues** : les anciennes sauvegardes et les journaux WAL de la production contiennent encore des valeurs en clair d'avant la migration ; les clés du labo sont dans les scripts (en réel : coffre de clés).
