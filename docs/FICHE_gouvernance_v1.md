Fiche de gouvernance — Modèle de risque de crédit v1
Modèle : régression logistique prédisant le défaut de paiement au prochain
mois d'un client de carte de crédit.
Auteur / responsable : Cedric Steve Tsakem.
Date : 30 décembre 2026. Version : 1.
Usage prévu
Aider à repérer les clients à risque de défaut pour une revue humaine.
Le modèle ne doit pas servir seul à refuser un crédit : au seuil de 0,5,
il laisse passer près de deux défauts sur trois et signale à tort environ
5 % des bons clients.
Données
« Default of Credit Card Clients », UCI Machine Learning Repository
(Yeh & Lien, 2009) : 30 000 clients, Taïwan, avril à septembre 2005.
Taux de défaut de base : 22,12 % (6 636 défauts).
Limites : données de 2005, un seul pays, cartes de crédit seulement,
aucune variable de revenu. Montants en dollars taïwanais de 2005,
sans conversion.
Qualité des données — constats
Le fichier .xls a un double en-tête : codes X1, X2… en ligne 1, vrais
  noms en ligne 2. Le nom de la cible contient des espaces dans le fichier
  de travail ; renommée en defaut de façon documentée.
Codes non documentés trouvés dans les données, comptés avant décision :
  EDUCATION 0, 5, 6 (468 clients) et MARRIAGE 0 (54 clients), regroupés
  dans « autre » ; PAY_0 à PAY_6 contiennent -2 et 0, conservés tels quels,
  interprétations (pas de consommation / crédit renouvelable) écrites
  comme hypothèses, pas comme faits.
Aucune ligne supprimée : 30 000 clients avant et après nettoyage.
Performance (test : 30 % des clients, jamais vus à l'entraînement)
AUC : 0,7707 — correcte, dans la norme pour ces données.
Au seuil de 0,5 : rappel 35,6 %, précision 68,0 %.
Calibration bonne : écarts de 1 à 3 points entre probabilité moyenne
  prédite et taux réel, sur les 10 déciles.
Signal dominant : le retard de paiement récent. À jour : 16,78 % de
  défaut ; retard d'1 mois : 33,95 % ; 2 mois : 69,14 %. Le modèle
  s'appuie surtout sur ce signal ; sa valeur ajoutée au-delà d'une règle
  simple sur le retard doit être questionnée.
La limite de crédit est aussi très prédictive (36,07 % de défaut sous
  50 000 contre 13,68 % à 300 000 et plus), mais c'est une décision passée
  de la banque : le modèle peut recopier son jugement passé.
Équité
Au seuil de 0,5, sur l'ensemble de test :
Sexe : les hommes sont signalés plus souvent que les femmes
  (13,81 % contre 10,14 %), avec un rappel plus élevé (39,50 % contre
  32,76 %) mais aussi plus de faux positifs (5,89 % contre 4,04 % des
  bons clients signalés à tort).
Âge : les 60 ans et plus ont le taux de signalement le plus élevé
  (17,07 %) et le plus de faux positifs (10,77 %), mais l'effectif de test
  est petit (82 clients) : résultat à confirmer sur plus de données.
Test décisif : sans SEX ni AGE, l'AUC reste à 0,7707. Retirer les
  variables sensibles ne coûte rien en performance.
Cote de risque du modèle
Moyenne. Performance correcte et calibration bonne, mais données anciennes
et d'un seul pays, signal dominant quasi mécanique (retard récent), et
variables sensibles sans valeur ajoutée mesurée.
Avis final
Approuvé sous conditions, pour un usage d'aide à la revue humaine
seulement :
Retirer SEX et AGE du modèle avant tout usage (aucune perte d'AUC).
Choisir le seuil selon le coût d'un défaut évité contre le coût d'un
   bon client refusé, pas par défaut à 0,5.
Ne pas utiliser sur des données récentes ou d'un autre pays sans
   revalidation complète.
Surveiller la calibration et les faux positifs par groupe à chaque
   réentraînement ; documenter tout regroupement de codes.
