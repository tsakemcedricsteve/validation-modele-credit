-- Questions d'exploration SQL
-- Exploration SQL — Validation d'un modèle de risque de crédit
-- Données : « Default of Credit Card Clients », UCI Machine Learning Repository
-- (Yeh & Lien, 2009) : 30 000 clients, Taïwan, avril à septembre 2005.
-- Cible : "default payment next month" (1 = défaut le mois suivant, 0 = non).
-- Note : dans le fichier de travail, le nom de la colonne cible contient des
-- espaces (et non des points comme dans la documentation UCI), d'où les
-- guillemets doubles et les CAST. La moyenne d'une colonne 0/1 donne
-- directement le taux de défaut.

-- Q1. Taux de défaut global ?
-- Résultat : 30 000 clients, 6 636 défauts, taux de base de 22,12 %.
SELECT COUNT(*) AS n_clients,
       SUM(CAST("default payment next month" AS INTEGER)) AS n_defauts,
       ROUND(100.0 * AVG(CAST("default payment next month" AS REAL)), 2) AS taux_defaut_pct
FROM clients;

-- Q2. Selon le niveau d'études et le statut matrimonial ?
-- Résultat : le taux monte quand le niveau d'études baisse (études supérieures
-- 19,23 %, université 23,73 %, secondaire 25,16 %) ; les mariés font un peu
-- plus défaut que les célibataires à niveau égal. Constat de gouvernance :
-- EDUCATION contient les codes non documentés 0, 5 et 6, MARRIAGE le code 0 ;
-- comptés et conservés, pas supprimés. HAVING ne garde que les groupes
-- d'au moins 100 clients (10 lignes sur 23).
SELECT EDUCATION, MARRIAGE, COUNT(*) AS n,
       ROUND(100.0 * AVG(CAST("default payment next month" AS REAL)), 2) AS taux_defaut_pct
FROM clients
GROUP BY EDUCATION, MARRIAGE
HAVING COUNT(*) >= 100
ORDER BY EDUCATION, MARRIAGE;

-- Q3. Par tranche d'âge ?
-- Résultat : les 30-39 ans ont le taux le plus bas (20,25 %) ; le taux remonte
-- avec l'âge jusqu'à 28,32 % chez les 60 ans et plus (petit effectif : 339).
-- À vérifier dans l'analyse d'équité : l'âge ne doit pas pénaliser sans
-- justification.
SELECT CASE WHEN AGE < 30 THEN 'moins de 30'
            WHEN AGE < 40 THEN '30-39'
            WHEN AGE < 50 THEN '40-49'
            WHEN AGE < 60 THEN '50-59'
            ELSE '60 et plus' END AS tranche_age,
       COUNT(*) AS n,
       ROUND(100.0 * AVG(CAST("default payment next month" AS REAL)), 2) AS taux_defaut_pct
FROM clients
GROUP BY tranche_age
ORDER BY MIN(AGE);

-- Q4. Les limites de crédit basses font-elles plus souvent défaut ?
-- Résultat : oui, fortement — 36,07 % pour les limites de moins de 50 000
-- contre 13,68 % pour 300 000 et plus (dollars taïwanais de 2005, sans
-- conversion). Réserve : la limite est une décision passée de la banque ;
-- le modèle peut apprendre à recopier son jugement passé.
SELECT CASE WHEN LIMIT_BAL < 50000  THEN 'moins de 50 000'
            WHEN LIMIT_BAL < 100000 THEN '50 000-99 999'
            WHEN LIMIT_BAL < 200000 THEN '100 000-199 999'
            WHEN LIMIT_BAL < 300000 THEN '200 000-299 999'
            ELSE '300 000 et plus' END AS tranche_limite,
       COUNT(*) AS n,
       ROUND(100.0 * AVG(CAST("default payment next month" AS REAL)), 2) AS taux_defaut_pct
FROM clients
GROUP BY tranche_limite
ORDER BY MIN(LIMIT_BAL);

-- Q5. Selon le retard de paiement de septembre 2005 (PAY_0) ?
-- Résultat : signal le plus fort. À jour (-1) : 16,78 % ; retard d'1 mois :
-- 33,95 % ; retard de 2 mois : 69,14 % ; 3 mois : 75,78 %. Le seuil d'alerte
-- est entre 1 et 2 mois. Les codes non documentés -2 (13,23 %) et 0
-- (12,81 %) sont plus bas que les clients à jour : interprétations
-- (pas de consommation / crédit renouvelable) à écrire comme hypothèses.
SELECT PAY_0, COUNT(*) AS n,
       ROUND(100.0 * AVG(CAST("default payment next month" AS REAL)), 2) AS taux_defaut_pct
FROM clients
GROUP BY PAY_0
ORDER BY PAY_0;

-- Bonus WHERE : taux de défaut des femmes seulement (SEX = 2).
-- Résultat : 18 112 femmes, 3 763 défauts, 20,78 % (hommes : environ 24,2 %).
-- Écart à examiner dans l'analyse d'équité.
SELECT COUNT(*) AS n_clients,
       SUM(CAST("default payment next month" AS INTEGER)) AS n_defauts,
       ROUND(100.0 * AVG(CAST("default payment next month" AS REAL)), 2) AS taux_defaut_pct
FROM clients
WHERE SEX = 2;
