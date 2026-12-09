# Plan d'execution business

*Genere le 08/12/2026 par le Consultant IA a partir de : TP2&3_CreditDuMaroc.xlsx*

**Verdict : ⚠️ GO CONDITIONNEL** | **Score : 68/100** | **Confiance : moyenne**

> L'analyse des données de crédit immobilier du Crédit du Maroc révèle un marché solvable mais sous-optimisé, ouvrant la voie à une fintech de courtage digital et de re-scoring de prêts refusés.

---

## 1. Verdict et justification
Le verdict est GO_CONDITIONNEL. Les données fournies (252 lignes, 10 colonnes) proviennent clairement d'un jeu de données bancaire réel du Crédit du Maroc, centré sur des demandes de crédit (probablement immobilier ou gros prêts conso au vu des montants moyens de 772 300 MAD). Le taux d'acceptation est de 52% (132/252), ce qui laisse un volume massif de 45% de refus (114 dossiers) représentant des clients potentiellement solvables mais rejetés par les critères bancaires stricts ou les erreurs de saisie (présence de doublons et de valeurs aberrantes comme 40 enfants ou un apport de -50 000 MAD). Le potentiel business réside dans la monétisation de ces dossiers refusés et l'optimisation du parcours d'octroi. Cependant, la confiance est moyenne car l'échantillon est restreint (n=252) et nécessite un nettoyage data rigoureux avant toute industrialisation.

## 2. Ce que representent les donnees et ce qu'elles revelent (insights chiffres)
Les données représentent un échantillon de demandes de crédit bancaire au Maroc réparties sur 5 agences principales (Casablanca 27%, Rabat 21%, Fès 19%, Marrakech 17%, Béni Mellal 11%). 
Insights clés extraits :
- Solvabilité et Demande : Le montant moyen demandé (`mt_pret`) est de 772 300 MAD, fortement corrélé au revenu mensuel (`rev_m`, moyenne de 11 820 MAD) avec un $R^2 = 0.782$ ($p < 2.95e-81$). La capacité d'emprunt est donc calculée de manière linéaire stricte par les banques traditionnelles.
- Segments clés : Les "Professions intermédiaires" (22%), les "Cadres" (17%) et les "Employés" (17%) forment le cœur de la demande. Les cadres affichent un revenu moyen de 21 750 MAD.
- Anomalies de marché : Le taux de refus atteint 45% (114 cas). Fait intéressant, les dossiers refusés ont parfois des revenus moyens plus élevés ($12 520 MAD$) que les dossiers accordés ($11 070 MAD$), suggérant des relets liés à un taux d'endettement mal calculé, un apport insuffisant (moyenne globale de l'apport : 135 000 MAD, avec une corrélation modérée de $r = 0.34$ avec le montant du prêt) ou un profil jugé atypique (ex: artisans/commerçants).
- Qualité : Présence de 4 doublons, de 10.4% de valeurs manquantes ou aberrantes (`nb_enf` max à 40, `apport` à -50 000 MAD), nécessitant un pipeline de data cleaning automatisé.

## 3. Opportunites business identifiees (tableau classe : idee, appui dans les donnees, potentiel, difficulte)
| Idée Business | Appui dans les Données | Potentiel | Difficulté |
| :--- | :--- | :--- | :--- |
| 1. Plateforme de courtage et re-scoring pour dossiers refusés | 45% de refus (114 dossiers), dont certains avec des revenus élevés (moy. 12 520 MAD). | Élevé | Moyenne |
| 2. SaaS de scoring alternatif pour banques et sociétés de crédit | 10.4% de valeurs manquantes et incohérences dans les critères traditionnels (CSP, apport, nb_enf). | Très Élevé | Élevée |
| 3. Agence de conseil en montage financier pour CSP intermédiaires et commerçants | Forte concentration sur les Professions Intermédiaires (22%) et Artisans/Commerçants (16%) avec des apports variables. | Moyen | Faible |

## 4. Business recommande : marche, clientele cible et proposition de valeur
- **Business choisi** : Une plateforme digitale de courtage en crédit et de re-structuration de dossiers (Fintech "AltCredit Maroc").
- **Marché visé** : Le marché du crédit aux particuliers au Maroc, en ciblant spécifiquement les classes moyennes et les indépendants (artisans, commerçants) pénalisés par le scoring rigide des banques traditionnelles.
- **Clientèle cible** : Les emprunteurs potentiels dont le dossier a été refusé à tort ou qui nécessitent un réajustement de leur apport / plan de financement (profils type Professions Intermédiaires et Cadres moyens gagnant entre 7 000 et 15 000 MAD).
- **Proposition de valeur** : "Transformez votre refus bancaire en accord de prêt." Analyse algorithmique instantanée du dossier, nettoyage des anomalies, restructuration de l'apport et redirection vers des partenaires bancaires plus souples ou des solutions de co-financement.

## 5. Modele economique et hypotheses financieres (tableau : couts, prix, marge, point mort, tresorerie)
Modèle basé sur une commission de succès prélevée auprès de l'emprunteur (ou de la banque partenaire) en cas de décaissement effectif du prêt.

| Scénario | Coûts initiaux (Setup) | Prix / Commission | Marge brute | Point mort (clients/mois) | Trésorerie initiale min. |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Minimal** | 50 000 MAD | 1% du montant du prêt (~7 500 MAD) | 80% | 7 dossiers / mois | 100 000 MAD |
| **Modéré** | 150 000 MAD | 1.5% du montant du prêt (~11 500 MAD)| 85% | 5 dossiers / mois | 300 000 MAD |
| **Ambitieux**| 400 000 MAD | 2% + abonnement SaaS B2B | 90% | 12 dossiers / mois| 800 000 MAD |

*Hypothèses : Panier moyen de prêt de 770 000 MAD. Coût d'acquisition client (CAC) estimé à 1 500 MAD via canal digital.*

## 6. Plan d'execution des 90 premiers jours (semaine par semaine)
- **Semaine 1-2** : Finalisation du nettoyage du jeu de données, modélisation des règles de refus (pourquoi 45% sont refusés ?).
- **Semaine 3-4** : Dépôt de la marque, création de la structure juridique au Maroc (SARL) et signature des premiers partenariats avec des courtiers locaux ou agents bancaires indépendants.
- **Semaine 5-6** : Développement d'un MVP (Minimum Viable Product) : un formulaire web simple de pré-qualification (Revenu, Apport, Nombre d'enfants, CSP, Agence).
- **Semaine 7-8** : Lancement des campagnes publicitaires ciblées (Meta/Google Ads) sur Casablanca et Rabat pour capter les demandeurs de crédit.
- **Semaine 9-10** : Traitement des 50 premiers leads, test manuel du re-scoring et soumission aux banques partenaires.
- **Semaine 11-12** : Analyse des premiers taux de conversion, premiers chiffre d'affaires encaissés, ajustement de l'algorithme de matching.

## 7. Feuille de route a 12 mois (jalons trimestriels)
- **Q1** : Validation du Product-Market Fit, traitement de 100 dossiers, 10 décaissements réussis.
- **Q2** : Automatisation du pipeline de données (intégration API pour nettoyer les anomalies type doublons et valeurs aberrantes), élargissement géographique à Fès et Marrakech.
- **Q3** : Signature de partenariats officiels avec 3 banques de second rang ou sociétés de financement au Maroc.
- **Q4** : Levée de fonds seed (ou autofinancement par le cash-flow) pour lancer l'offre B2B de scoring automatisé pour les agences bancaires.

## 8. Marketing et acquisition de clients
- **Canal principal** : Acquisition digitale (Meta Ads, Google Ads sur les mots-clés "crédit refusé", "prêt immobilier Maroc", "courtier crédit Casablanca").
- **Canal secondaire** : Partenariats prescripteurs (notaires, promoteurs immobiliers confrontés à des acheteurs dont le crédit est bloqué).
- **Contenu** : Lead magnets éducatifs ("Guide pour inverser un refus de crédit bancaire", "Calculateur de capacité d'emprunt réel").

## 9. Operations, ressources et equipe
- **Équipe fondatrice (Jour 1)** : 1 CEO (Stratégie & Partenariats bancaires), 1 CTO/Data Analyst (Gestion de la plateforme et des données).
- **Ressources externes** : Un conseiller juridique/bancaire compliance, un agence growth marketing (freelance).
- **Stack technique** : Typeform / FlutterFlow pour le front-end, Python (Pandas/Scikit-Learn) pour le traitement des données et du scoring.

## 10. Risques et plans de mitigation (tableau : risque, probabilite, impact, mitigation)
| Risque | Probabilité | Impact | Mitigation |
| :--- | :--- | :--- | :--- |
| Refus des banques partenaires de collaborer | Élevée | Critique | Démarrer en tant que simple apporteur d'affaires indépendant avant d'officialiser. |
| Non-conformité réglementaire (Loi sur la protection des données au Maroc - CNDP) | Moyenne | Élevée | Anonymisation stricte des données et consentement explicite (Opt-in) des utilisateurs. |
| Coût d'acquisition client (CAC) trop élevé | Moyenne | Élevée | Optimiser le SEO organique sur les mots-clés de crédit et miser sur la recommandation. |

## 11. Indicateurs cles (KPIs) et seuils d'alerte
- **KPIs principaux** : Nombre de leads générés par mois, Taux de transformation lead -> dossier éligible, Taux de décaissement final, CA mensuel.
- **Seuils d'alerte** : 
  - CAC > 3 000 MAD (Alerte rouge, arrêter les campagnes payantes).
  - Taux de décaissement < 5% des leads (Alerte, mauvaise qualification des dossiers amont).

## 12. Test rapide avant d'investir (validation en 7 a 14 jours) et prochaines etapes
- **Test (Landing Page MVP)** : Créer une page web simple en 48h proposant une "Analyse gratuite de votre dossier de crédit refusé". Lancer un budget publicitaire de 1 500 MAD sur Casablanca et Rabat.
- **Critère de succès** : Obtenir au moins 30 soumissions de formulaires qualifiés (avec revenus, montants demandés et motifs de refus) en 7 jours. Si l'objectif est atteint, le marché confirme l'appétence pour la solution.
- **Prochaines étapes** : Nettoyer le jeu de données initial, rédiger le cahier des charges du formulaire de qualification et lancer la campagne test.

## Annexe : hypotheses et limites des données
- **Hypothèses** : Les montants en devises sont en Dirhams Marocains (MAD), cohérents avec les salaires et montants immobiliers constatés. Les valeurs extrêmes (apport de 2 840 000 MAD, 40 enfants) sont considérées comme des erreurs de saisie à exclure des modèles prédictifs.
- **Limites** : Échantillon limité à 252 lignes, absence de la dimension temporelle précise (variables de date stockées sous format numérique Excel brut, moyenne autour de 45660 soit courant 2024). Données anonymisées ne permettant pas de recontacter directement les profils sources.

---
*Avis genere par IA a partir d'un resume statistique de vos donnees. Il ne remplace pas une etude de marche reelle ni un conseil juridique ou financier professionnel.*

