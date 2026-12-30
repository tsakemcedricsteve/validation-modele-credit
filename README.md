# Validation d'un modèle de risque de crédit

Peut-on prédire le défaut de paiement d'un client de carte de crédit, et le modèle
est-il assez fiable et équitable pour être utilisé ? Ce projet vérifie le modèle
comme le ferait un analyste en gouvernance du risque de modèle : performance,
équité, limites et surveillance — pas seulement un bon score.

## Données

« Default of Credit Card Clients », UCI Machine Learning Repository
(Yeh & Lien, 2009) : 30 000 clients, Taïwan, avril à septembre 2005.
Cible : défaut sur le prochain paiement (1 = oui, 0 = non).

## Méthode prévue

1. **SQL** — cinq questions d'exploration sur les taux de défaut.
2. **Régression logistique (R)** — entraînement/test, AUC, rappel, calibration, seuil.
3. **Équité** — erreurs comparées selon le sexe et l'âge, avec et sans ces variables.
4. **Gouvernance** — fiche d'une à deux pages : usage prévu, cote de risque,
   biais, limites, surveillance, avis final.

## État

Projet en cours (décembre 2026 – janvier 2027). Résultats et recommandation
à venir, une fois les calculs faits et vérifiés.
