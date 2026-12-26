# analyse-survie-insuffisance-cardiaque
Projet réalisé en R à partir du cours d'analyse de survie de Coursera.

## Objectif
Décrire la survie après une hospitalisation et identifier les facteurs associés au décès.

## Données
1000 patients (données simulées), dont 492 décès. Le fichier de données n'est pas inclus : il provient du cours.

## Méthodes
- Courbes de Kaplan-Meier et test du log-rank
- Modèles de Cox et élimination à rebours
- Vérification des risques proportionnels et analyse des résidus

## Résultats
- Médiane de survie : 749 jours (IC à 95 % : 687 à 793)
- Modèle final : 7 prédicteurs, AIC = 5718,6, concordance = 0,70

| Variable | HR | IC à 95 % |
|---|---|---|
| Cancer métastatique | 11,34 | 5,55 - 23,17 |
| Pneumonie | 1,41 | 1,08 - 1,84 |
| Cardiopathie ischémique | 1,20 | 1,00 - 1,45 |
| Rendez-vous manqués (par RDV) | 1,12 | 1,04 - 1,21 |
| Âge (par an) | 1,06 | 1,05 - 1,08 |
| Durée de séjour (par jour) | 1,01 | 1,01 - 1,02 |
| Femmes (par rapport aux hommes) | 0,78 | 0,65 - 0,94 |

## Limites
- Risques non proportionnels pour la cardiopathie ischémique
- Seulement 9 patients avec un cancer métastatique
- Modèle non validé sur d'autres données

## Conclusion
L'âge et le cancer métastatique sont les facteurs les plus nettement associés au décès. La pneumonie, la cardiopathie ischémique, les rendez-vous manqués et la durée de séjour sont aussi associés à un risque plus élevé.

À âge et autres facteurs égaux, les femmes ont un risque de décès plus faible que les hommes. Cette différence n'apparaît pas avec le test du log-rank, car les femmes sont plus âgées dans cet échantillon : cela montre l'intérêt d'un modèle multivarié.

Le modèle final est simple (7 prédicteurs) et a une discrimination correcte (concordance = 0,70). Il devrait être validé sur d'autres données avant toute utilisation.


## Outils
R : survival, ggplot2, survminer, ggfortify

## Auteur
Mamadou Hafi Souaré, Master 2 Mathématiques Statistiques Appliquées et Santé, Université de Lille
