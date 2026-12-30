# Nettoyage — Validation d'un modèle de risque de crédit
# Données : « Default of Credit Card Clients », UCI (Yeh & Lien, 2009).
# Règles décidées après l'exploration SQL du 30 décembre 2026 :
# - Cible renommée en « defaut » (nom d'origine dans le fichier de travail :
#   "default payment next month", avec des espaces).
# - EDUCATION : codes non documentés 0, 5, 6 regroupés dans 4 = autre
#   (468 clients, 1,6 % ; taux très bas, groupes trop petits pour le modèle).
# - MARRIAGE : code non documenté 0 regroupé dans 3 = autre (54 clients).
# - PAY_0 à PAY_6 : retards de 3 mois et plus regroupés dans 3
#   (effectifs trop petits au-delà) ; -2 et 0 conservés tels quels,
#   interprétations écrites comme hypothèses dans la fiche de gouvernance.
# Aucune ligne supprimée : 30 000 clients avant et après.

library(readxl)

clients <- read_excel("credit_uci.xlsx", skip = 1)
dim(clients)  # 30000 x 25

# Renommage documenté de la cible
names(clients)[names(clients) == "default payment next month"] <- "defaut"
clients$defaut <- as.integer(clients$defaut)

# Regroupements documentés
clients$EDUCATION[clients$EDUCATION %in% c(0, 5, 6)] <- 4
clients$MARRIAGE[clients$MARRIAGE == 0] <- 3
for (v in paste0("PAY_", c(0, 2, 3, 4, 5, 6))) {
  clients[[v]][clients[[v]] > 3] <- 3
}

# Contrôles après nettoyage
table(clients$EDUCATION)  # seulement 1, 2, 3, 4
table(clients$MARRIAGE)   # seulement 1, 2, 3
table(clients$PAY_0)      # -2, -1, 0, 1, 2, 3
table(clients$defaut)     # 23364 zéros, 6636 uns
dim(clients)              # toujours 30000 x 25

saveRDS(clients, "clients_propres.rds")
