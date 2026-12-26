# Installer et charger les packages nécessaires

install.packages("survival")
install.packages("ggfortify")

require(survival) # pour les fonctions Surv(), survfit(), survdiff(), coxph(), cox.zph()
require(ggplot2)  # pour les packages ggplot2
require(survminer) # pour les graphiques d'analyqse de survie
require(ggfortify) # pour le lien entre ggplot2 et les résultats de modèles statistiques

g <- read.csv("~/Downloads/Analyse_de_Survie_coursera.csv")

View(g) # Afficher les données

# Définir les variables
gender <- factor(g[,"gender"])
fu_time <- g[,"fu_time"]
death <-  g[,"death"]
age <- g[,"age"]
copd <- factor(g[,"copd"])
ethnicgroup <- factor(g[,"ethnicgroup"])
quintile <- factor(g[,"quintile"])
ihd <- factor(g[,'ihd'])
valvular <- factor(g[,'valvular_disease'])
pvd <- factor(g[,'pvd'])
stroke <- factor(g[,'stroke'])
pneumonia <- factor(g[,'pneumonia'])
renal <- factor(g[,'renal_disease'])
ca <- factor(g[,'cancer'])
mets <- factor(g[,'metastatic_cancer'])
mental_health <- factor(g[,'mental_health'])
ht <- factor(g[,"hypertension"])
cog_imp <- factor(ifelse(g$dementia == 1 | g$senile == 1, 1, 0)) # démence ou sénilité
los <- g[,"los"]               # durée de séjour
prior_dna <- g[,"prior_dnas"]  # rendez-vous manqués



# Tracer la courbe de Kaplan-Meier

# 1. Générer la courbe de survie
km_fit <- survfit(Surv(fu_time, death) ~ 1)

# 2b. Autre graphique avec ggplot2
autoplot(km_fit) + theme_bw() # theme_bw() est un « thème » prédéfini qui rend le graphique plus joli

# Afficher la probabilité de survie à certains temps après l'admission à l'hôpital
summary(km_fit, times = c(1:7,30,60,90*(1:10)))


# Tracer une courbe de Kaplan-Meier selon le sexe

# 1. Générer la courbe de survie
km_gender_fit <- survfit(Surv(fu_time, death) ~ gender)

# 2. Tracer la courbe
plot(km_gender_fit)

# 2b. Même graphique avec des couleurs et une légende
plot(km_gender_fit, col = c("blue", "red"),
     xlab = "Jours", ylab = "Probabilité de survie")
legend("bottomleft", legend = c("Hommes", "Femmes"),
       col = c("blue", "red"), lty = 1)

# Effectuer le test du log-rank pour voir si la survie varie selon le sexe
survdiff(Surv(fu_time, death) ~ gender, rho = 0)

# Tester si la survie des plus de 65 ans diffère de celle des moins de 65 ans

# 1. Dichotomiser l'âge en variable catégorielle (binaire dans ce cas)
age_65plus <- ifelse(g[,'age']>=65, 1, 0)

# 2. Effectuer le test du log-rank
survdiff(Surv(fu_time, death) ~ age_65plus, rho = 0)


# Tracer la courbe de survie selon l'âge (plus ou moins de 65 ans)

# 1. Générer la courbe de survie
km_old_fit <- survfit(Surv(fu_time, death) ~ age_65plus)

# 2. Tracer la courbe
plot(km_old_fit)

# 2b. Autre graphique avec ggplot2
autoplot(km_old_fit) + theme_bw()


# Ajuster un modèle de Cox avec l'âge comme prédicteur (variable continue)

# 1. Générer le modèle
cox <- coxph(Surv(fu_time, death) ~ age, data = g)

# 2. Résumer le modèle
summary(cox)

# Ajuster un modèle de Cox avec le quintile comme prédicteur (variable catégorielle)
# Prendre le premier quintile comme groupe de référence
# Supprimer complètement le quintile zéro


# 1. Résumer la variable
table(quintile, exclude = NULL)

# 2. Vérifier les niveaux
levels(quintile)

# 3. Générer le modèle
cox <- coxph(Surv(fu_time, death) ~ quintile) # avertissement

# 4. Résumer le modèle
summary(cox)

# 5. Prendre le premier quintile comme groupe de référence
quintile <- relevel(quintile, ref = "1")

# 6. Régénérer et résumer le modèle
cox <- coxph(Surv(fu_time, death) ~ quintile) # avertissement
summary(cox) # toujours un problème pour quintile = 0

# 7. Examiner la variable quintile
table(quintile, g$death) # Seulement 4 observations pour quintile = 0, et aucun décès parmi elles

# 8. Supprimer les observations quintile = 0, car il n'y en a que 4
quintile_5groups <- quintile
quintile_5groups[quintile_5groups == 0] <- NA # mettre les zéros en valeurs manquantes
quintile_5groups <- factor(quintile_5groups) # supprime le niveau 0, car cette catégorie est vide

# 9. Régénérer le modèle et le résumer
cox <- coxph(Surv(fu_time, death) ~ quintile_5groups)
summary(cox) # le problème du quintile 0 est résolu


# Ajuster un modèle de Cox avec le groupe ethnique comme prédicteur (variable catégorielle)
# Inclure les valeurs manquantes comme une catégorie supplémentaire

# 1. Résumer la variable
table(ethnicgroup, exclude = NULL)

# 2. Générer et résumer le modèle
cox <- coxph(Surv(fu_time, death) ~ ethnicgroup)
summary(cox)

# 3. Ajouter une autre catégorie (8)
levels(ethnicgroup) <- c(levels(ethnicgroup),"8")

# 4. Redéfinir les NA comme un autre groupe, le 8
ethnicgroup[is.na(ethnicgroup)] <- "8"

# 5. Régénérer et résumer le modèle
cox <- coxph(Surv(fu_time, death) ~ ethnicgroup)
summary(cox)

# Examiner nos variables afin d'ajuster au mieux un modèle de Cox à plusieurs prédicteurs
# Vérifier les valeurs manquantes
# Ajuster un modèle de Cox multiple

# 1. Résumer l'âge
summary(g$age) # aucune valeur manquante
hist(g$age)
summary(cox)


# Examiner si les hypothèses du modèle de Cox sont violées
# Tester l'hypothèse des risques proportionnels (avec le sexe comme prédicteur)

# 1. Ajuster le modèle
m1 <- coxph(Surv(fu_time, death) ~ gender)

# 2. Appliquer le test au modèle
temp <- cox.zph(m1)

# 3. Afficher les résultats
print(temp)

# 4. Tracer les courbes
plot(temp)
# 4b. Autre graphique avec ggplot
ggcoxzph(temp)

# Générer d'autres graphiques de diagnostic pour le modèle de Cox à risques proportionnels

# 1. Définir le modèle
m2 <- coxph(Surv(fu_time, death) ~ age)

# Générer les graphiques de diagnostic

# 2. Tracer les variations estimées des coefficients de régression quand on supprime chaque patient
ggcoxdiagnostics(m2, type = "dfbeta",
                 linear.predictions = FALSE, ggtheme = theme_bw())

# 3. Tracer les résidus de déviance
ggcoxdiagnostics(m2, type = "deviance",
                 linear.predictions = FALSE, ggtheme = theme_bw())

# Afficher les patients mal prédits
r <- residuals(m2, type = "deviance")
g[abs(r) > 2.5, c("id", "age", "fu_time", "death")]

# 4. Tracer les résidus de martingale (quelle forme de l'âge est la plus linéaire ?)
fit <- coxph(Surv(fu_time, death) ~ age + log(age) + sqrt(age))
ggcoxfunctional(fit, data = g) # remarque : il faut préciser le tableau de données d'origine


# Tester l'hypothèse de proportionnalité
# Tester si l'effet du sexe change avec le temps

# 1. Générer le modèle avec une interaction entre le sexe et log(temps + 1)
#    (+ 1 car certains patients ont un suivi de 0 jour)
fit_tt <- coxph(Surv(fu_time, death) ~ gender + tt(gender),
                tt = function(x, t, ...) (x == "2") * log(t + 1))

# 2. Résumer : si p > 0,05 pour tt(gender), pas de preuve que l'effet change
summary(fit_tt)


# CHOISIR LES PRÉDICTEURS DU MODÈLE DE COX : TROIS MÉTHODES

# Méthode 1 : connaissance a priori

mod_priori <- coxph(Surv(fu_time, death) ~ age + gender + ihd + valvular +
                      copd + renal + mets + cog_imp)
summary(mod_priori)

# Méthode 2 : modèle complet

mod1 <- coxph(Surv(fu_time, death) ~ age + gender + ethnicgroup + ihd +
                valvular + pvd + stroke + copd + pneumonia + ht + renal +
                ca + mets + mental_health + cog_imp + los + prior_dna)
summary(mod1)

# Méthode 3 : élimination à rebours
# À chaque étape, on retire la variable qui a la plus grande p-valeur,
# jusqu'à ce que toutes les p-valeurs soient inférieures ou égales à 0,05
mod2 <- mod1
repeat {
  tests <- drop1(mod2, test = "Chisq")[-1, ]   # un test global par variable
  p <- tests[["Pr(>Chi)"]]
  if (max(p) <= 0.05) break
  a_retirer <- rownames(tests)[which.max(p)]
  cat("Retrait de", a_retirer, ": p =", round(max(p), 3), "\n")
  mod2 <- update(mod2, as.formula(paste(". ~ . -", a_retirer)))
}
summary(mod2)


# Comparer les trois modèles

# 1. AIC : le plus petit est le meilleur
AIC(mod_priori, mod1, mod2)

# 2. Concordance : 0,5 = hasard, 1 = parfait
summary(mod_priori)$concordance
summary(mod1)$concordance
summary(mod2)$concordance


# Vérifier le modèle final

# 1. Tester l'hypothèse de proportionnalité sur les prédicteurs retenus
test_final <- cox.zph(mod2)
print(test_final) # ihd ne respecte pas l'hypothèse (p < 0,05)

# 2. Tracer la courbe de ihd
plot(test_final, var = "ihd")
abline(h = coef(mod2)["ihd1"], col = "blue") # effet constant estimé par le modèle

# 3. Stratifier sur ihd : on tient compte de ihd sans supposer un effet constant
#    (le modèle ne donne alors plus de hazard ratio pour ihd)
mod3 <- update(mod2, . ~ . - ihd + strata(ihd))
summary(mod3)
cox.zph(mod3)


# Tableau final : hazard ratios et intervalles de confiance à 95 %
round(cbind(HR = exp(coef(mod2)), exp(confint(mod2)),
            p = summary(mod2)$coefficients[, "Pr(>|z|)"]), 3)
