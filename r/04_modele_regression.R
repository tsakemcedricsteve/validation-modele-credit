# Premier modèle — régression logistique
# Validation d'un modèle de risque de crédit (UCI, Yeh & Lien, 2009).
# Principe : on entraîne sur 70 % des clients, on évalue sur les 30 % restants,
# jamais vus par le modèle. On juge avec l'AUC, le rappel et la calibration,
# pas avec l'exactitude seule (les défauts sont minoritaires : 22,12 %).

# install.packages("pROC")  # si pas déjà fait
library(pROC)

clients <- readRDS("clients_propres.rds")

# Variables catégorielles en facteurs (codes, pas des quantités)
for (v in c("SEX", "EDUCATION", "MARRIAGE",
            paste0("PAY_", c(0, 2, 3, 4, 5, 6)))) {
  clients[[v]] <- factor(clients[[v]])
}

# Séparation entraînement / test, reproductible
set.seed(20261230)
idx <- sample(nrow(clients), size = 0.7 * nrow(clients))
train <- clients[idx, ]
test  <- clients[-idx, ]
mean(train$defaut); mean(test$defaut)  # les deux près de 22,12 %

# Modèle : toutes les variables sauf l'identifiant
formule <- defaut ~ LIMIT_BAL + SEX + EDUCATION + MARRIAGE + AGE +
  PAY_0 + PAY_2 + PAY_3 + PAY_4 + PAY_5 + PAY_6 +
  BILL_AMT1 + BILL_AMT2 + BILL_AMT3 + BILL_AMT4 + BILL_AMT5 + BILL_AMT6 +
  PAY_AMT1 + PAY_AMT2 + PAY_AMT3 + PAY_AMT4 + PAY_AMT5 + PAY_AMT6
modele <- glm(formule, data = train, family = binomial)
summary(modele)

# Prédictions sur le test (probabilités de défaut)
test$prob <- predict(modele, newdata = test, type = "response")

# AUC : capacité à classer un client en défaut devant un bon client
roc_test <- roc(test$defaut, test$prob, quiet = TRUE)
auc(roc_test)

# Seuil de décision à 0,5 : matrice de confusion et rappel
test$pred <- ifelse(test$prob >= 0.5, 1, 0)
table(Predit = test$pred, Reel = test$defaut)
rappel <- sum(test$pred == 1 & test$defaut == 1) / sum(test$defaut == 1)
precision <- sum(test$pred == 1 & test$defaut == 1) / sum(test$pred == 1)
rappel; precision

# Calibration : par décile de probabilité prédite, taux réel observé
test$decile <- cut(test$prob,
                   breaks = quantile(test$prob, probs = seq(0, 1, 0.1)),
                   include.lowest = TRUE)
aggregate(cbind(prob_moy = test$prob, taux_reel = test$defaut),
          by = list(decile = test$decile), FUN = mean)

saveRDS(modele, "modele_regression_v1.rds")
saveRDS(test, "test_predictions_v1.rds")
