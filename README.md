Validation d'un modèle de risque de crédit
Peut-on prédire le défaut de paiement d'un client de carte de crédit, et le
modèle est-il assez fiable et équitable pour être utilisé ? Ce projet vérifie
le modèle comme le ferait un analyste en gouvernance du risque de modèle :
performance, équité, limites et surveillance — pas seulement un bon score.
Données
« Default of Credit Card Clients », UCI Machine Learning Repository
(Yeh & Lien, 2009) : 30 000 clients, Taïwan, avril à septembre 2005.
Cible : défaut sur le prochain paiement (1 = oui, 0 = non).
Taux de défaut de base : 22,12 % (6 636 défauts).
Montants en dollars taïwanais de 2005, sans conversion.
Ce que l'exploration SQL a montré
Le retard récent domine tout. À jour en septembre 2005 : 16,78 % de
   défaut. Retard d'1 mois : 33,95 % — le taux double dès qu'un paiement est
   raté. Retard de 2 mois : 69,14 %.
La limite de crédit compte énormément : 36,07 % de défaut pour les
   limites de moins de 50 000, contre 13,68 % à 300 000 et plus. Réserve :
   la limite est une décision passée de la banque ; le modèle peut recopier
   son jugement passé.
Les mariés font plus défaut que les célibataires, à tous les niveaux
   d'études. Le taux monte quand le niveau d'études baisse.
L'âge : taux le plus bas chez les 30-39 ans (20,25 %), en hausse
   ensuite jusqu'à 28,32 % chez les 60 ans et plus.
Codes non documentés : EDUCATION contient 0, 5 et 6, MARRIAGE
   contient 0, alors que la documentation UCI ne les décrit pas. Comptés
   d'abord, regroupés ensuite avec des règles écrites — jamais supprimés
   en silence.
Requêtes : sql/01_questions_exploration.sql. Graphiques : docs/.
Modèle
Régression logistique (R), entraînée sur 70 % des clients, évaluée sur les
30 % restants, jamais vus à l'entraînement.
AUC : 0,7707 — correcte, dans la norme pour ces données.
Au seuil de 0,5 : rappel 35,6 %, précision 68,0 %. Le modèle laisse
  passer près de deux défauts sur trois ; baisser le seuil attraperait plus
  de défauts mais refuserait plus de bons clients. Le bon seuil dépend du
  coût d'un défaut évité contre le coût d'un bon client refusé.
Calibration bonne : écarts de 1 à 3 points entre probabilité moyenne
  prédite et taux réel, sur les 10 déciles.
Scripts : r/02_nettoyage.R, r/03_graphiques.R, r/04_modele_regression.R.
Équité
Au seuil de 0,5, les hommes sont signalés plus souvent que les femmes
(13,81 % contre 10,14 %), avec plus de faux positifs (5,89 % contre 4,04 %
des bons clients signalés à tort). Les 60 ans et plus ont le plus de faux
positifs (10,77 %), sur un petit effectif de test (82 clients).
Test décisif : sans SEX ni AGE, l'AUC reste à 0,7707. Retirer les
variables sensibles ne coûte rien en performance. Recommandation : les
retirer avant tout usage.
Script : r/05_equite.R.
Gouvernance
Fiche complète : docs/FICHE_gouvernance.md.
Avis : approuvé sous conditions, pour une aide à la revue humaine
seulement — retirer SEX et AGE, choisir le seuil selon les coûts, ne pas
utiliser sur des données récentes ou d'un autre pays sans revalidation,
surveiller calibration et faux positifs par groupe.
Limites
Données de 2005, un seul pays, cartes de crédit seulement, aucune variable
de revenu. Le signal dominant est quasi mécanique (retard récent) : la
valeur ajoutée du modèle au-delà d'une règle simple sur le retard doit être
questionnée. Ce projet démontre une démarche de validation, pas un modèle
prêt pour la production.
État
Première version complète (30 décembre 2026). Suite prévue : tableau de bord
Power BI, deuxième modèle de comparaison, registre de modèles reliant les
projets du portfolio.
