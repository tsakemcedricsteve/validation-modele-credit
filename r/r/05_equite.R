# Analyse d'équité — erreurs du modèle selon le sexe et l'âge
# Validation d'un modèle de risque de crédit (UCI, Yeh & Lien, 2009).
# Question de gouvernance : le modèle refuse-t-il plus souvent certains
# groupes, et ses erreurs sont-elles réparties équitablement ?
# Mesures par groupe, au seuil de 0,5 :
# - taux de signalement : part des clients prédits en défaut
# - rappel : parmi les vrais défauts, part attrapée
# - faux positifs : parmi les bons clients, part signalée à tort
#   (des bons clients qu'on refuserait sans raison)

test <- readRDS("test_predictions_v1.rds")

mesures <- function(d) {
  c(n = nrow(d),
    taux_defaut_reel = round(100 * mean(d$defaut), 2),
    taux_signalement = round(100 * mean(d$pred), 2),
    rappel = round(100 * sum(d$pred == 1 & d$defaut == 1) / sum(d$defaut == 1), 2),
    faux_positifs = round(100 * sum(d$pred == 1 & d$defaut == 0) / sum(d$defaut == 0), 2))
}

# --- Selon le sexe (1 = homme, 2 = femme) ---
rbind(hommes = mesures(test[test$SEX == 1, ]),
      femmes = mesures(test[test$SEX == 2, ]))

# --- Selon la tranche d'âge ---
test$tranche_age <- cut(test$AGE,
                        breaks = c(0, 30, 40, 50, 60, Inf),
                        labels = c("moins de 30", "30-39", "40-49",
                                   "50-59", "60 et plus"),
                        right = FALSE)
do.call(rbind, lapply(split(test, test$tranche_age), mesures))

# --- Modèle sans SEX ni AGE : l'AUC baisse-t-elle beaucoup ? ---
# Si la performance tient sans les variables sensibles, la gouvernance
# recommande de les retirer. À comparer avec l'AUC de 0,7707 du modèle complet.
library(pROC)
clients <- readRDS("clients_propres.rds")
for (v in c("SEX", "EDUCATION", "MARRIAGE",
            paste0("PAY_", c(0, 2, 3, 4, 5, 6)))) {
  clients[[v]] <- factor(clients[[v]])
}
set.seed(20261230)
idx <- sample(nrow(clients), size = 0.7 * nrow(clients))
train <- clients[idx, ]; test2 <- clients[-idx, ]

formule_sans <- defaut ~ LIMIT_BAL + EDUCATION + MARRIAGE +
  PAY_0 + PAY_2 + PAY_3 + PAY_4 + PAY_5 + PAY_6 +
  BILL_AMT1 + BILL_AMT2 + BILL_AMT3 + BILL_AMT4 + BILL_AMT5 + BILL_AMT6 +
  PAY_AMT1 + PAY_AMT2 + PAY_AMT3 + PAY_AMT4 + PAY_AMT5 + PAY_AMT6
modele_sans <- glm(formule_sans, data = train, family = binomial)
test2$prob <- predict(modele_sans, newdata = test2, type = "response")
auc(roc(test2$defaut, test2$prob, quiet = TRUE))
