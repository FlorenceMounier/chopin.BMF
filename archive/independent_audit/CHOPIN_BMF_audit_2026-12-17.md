# CHOPIN — Audit de migration de chopin.BMF
**17 décembre 2026 — Étape 1, diagnostic avant modification**

## Périmètre et limites
Archives fournies : chopin.data(7).zip (0.1.0, HEAD main 83efb1fb3ad1a3d01444009eb272106cf11613ec) et chopin.BMF(8).zip (0.1.1, HEAD main 48002705450e643266d9c5bcbc6d4ab76321a93f). Les SHA sont les HEAD des archives, non une attestation de publication distante. Les résultats BMF fournis identifient le commit BMF 6549da2d34eb1637d17eca842fe54862407f08eb et l'ancien chopin.data 0.0.1, f3565a31c9820819489cc2b51a119854f7f502e5. Le checksum SHA-256 du fichier Gogina correspond au manifeste fourni.

Audit statique de DESCRIPTION/NAMESPACE, scripts, documentation, manuscrits, CI et résultats CSV. Contrôle numérique indépendant avec Python/pandas des CSV archivés, pas de réexécution R (R indisponible). Les RDS/RDA, MLE gamma/lognormal, masses Btrait et rendu Word ne sont pas validés. Aucun fichier source ni résultat des deux packages n'a été modifié. Les résultats ci-dessous sont un diagnostic, non des résultats de publication.

## 1. Architecture et contrat cible
Le package BMF comporte 29 jeux dérivés documentés, 15 scripts (4 332 lignes dans data-raw/) et aucune fonction exportée. La refonte du package data supprime soles_contam, benthos_contam et sed_contam au profit de contaminant_concentrations (7 744 lignes) et de trois tables d'échantillons. Le nouveau contrat est :
- clé échantillon : matrix + sample_TAG + sample_type ;
- clé analytique : clé échantillon + compound ;
- jointure compound = contam_info$chemical, si enrichissement nécessaire ;
- source_sheet, source_row, reported_value, concentration, censored, estimated, loq, loq_source, unit préservés.
La clé analytique est unique dans le CSV. Le champ concentration est NA pour les censurés et manquants ; ne jamais filtrer sur concentration seule. Les 3 types de tissus G2 ne sont pas 3 individus. Les concentrations positives estimées restent positives et ne sont pas imputées. Les LOQ biologiques HBCDD censurées sont déjà individualisées dans la table canonique ; pas de reconstruction depuis les valeurs positives ou depuis les anciennes colonnes. Utiliser convert_conc_long et substitute_censored pour les opérations compatibles ; ne pas faire pivoter en large.

## 2. Contrôles numériques
Périmètre historique : 10 pools G0 automne (mêmes identifiants que le contrôle historique), 50 pools benthiques, 16 taxons, 52 analytes biologiques (19 PCB, 3 HBCDD, 30 PFAS). 3 120 lignes, 330 manquantes, 2 790 disponibles, 1 132 censurées, 6 positives estimées. Toutes les mesures disponibles PCB/HBCDD de ce périmètre ont un pourcentage lipidique exploitable.

| Matrice | Famille | Lignes | Manquants | Censurés | Estimés |
|---|---|---:|---:|---:|---:|
| Benthos | PCB | 950 | 114 | 0 | 0 |
| Benthos | HBCDD | 150 | 66 | 17 | 0 |
| Benthos | PFAS | 1500 | 150 | 892 | 2 |
| Sole | PCB | 190 | 0 | 0 | 1 |
| Sole | HBCDD | 30 | 0 | 19 | 0 |
| Sole | PFAS | 300 | 0 | 204 | 3 |

Règle précédente : exclure PCB/PFAS à >=80 % censurés dans au moins un compartiment, conserver les HBCDD en exploratoire si présents dans les deux. 19 PCB, 3 HBCDD et 10 PFAS conservés ; la liste et les taux de censure des 32 retenus correspondent au CSV censor_labels historique. 20 PFAS exclus. Ne pas confondre panel et analytes retenus : le manuscrit indique actuellement 29 PFAS alors que le panel biologique canonique en comprend 30.

Recalcul indépendant LB, MB, UB avec les poids alimentaires figés du CSV BMF, moyenne par espèce puis par phylum, normalisation lipidique PCB/HBCDD et sèche PFAS : 288 lignes appariées, 255 inchangées (tolérance relative 1e-8, absolue 1e-12), 33 différentes (9 HBCDD, 24 PFAS, 0 PCB). Aucun changement de disponibilité du ratio. Une traversée de 1 : PFTeDA, scénario LOQ, pondération égale, 1.010694 -> 0.996342. Différence absolue maximale de BMF ~0.204. Les changements sont compatibles avec une mise à jour des concentrations/LOQ ; leur attribution ligne à ligne doit être confirmée à l'étape suivante. Ne pas prendre les anciens résultats comme vérité à reproduire aveuglément. Le diagnostic reproductible et CSV détaillés sont fournis séparément.

Contrôle digestif indépendant : G0 août–décembre avec N_tract >0, jointure taxonomy, sans Chordata et taxon dans >=3 poissons : sans eligible_prey, 393 lignes, 126 poissons, 27 taxons, dont 83 Nematoda ; avec eligible_prey, 347 lignes, 124 poissons, 26 taxons. Comptages 790 Annelida, 484 Arthropoda, 231 Mollusca, 4 Cnidaria, correspondant aux proportions numériques historiques (1509 total). Ne pas compter les parasites, déchets, observations ambiguës/non éligibles comme proies. Il faut revalider les masses et les pondérations biomasse, pas seulement la composition numérique.

## 3. Cartographie des scripts
| Élément | Diagnostic | Priorité |
|---|---|---|
| 00_CHOPIN_config.R | Saison, export ; spring autorisé mais 02 bloque hors automne. Centraliser âge, saison, sélection, distributions, pondérations et facteurs siphon ; préserver valeurs historiques lors de la migration. | Haute |
| 00_CHOPIN_preflight.R | Anciens objets absents et SHA source épinglé ancien ; vérifier schéma, clés, cardinalités, domaine des flags, LOQ, unités, normalisation et source exacte ; prévoir installation locale vérifiable. | Bloquante |
| 00_RUN_ALL_FROM_SCRATCH.R | Séquence et environnements isolés utiles ; éviter la publication partielle de résultats lors d'un échec et rendre la reconstruction indépendante des sorties historiques. | Haute |
| 01_CHOPIN_contamination_gamma.R | Reconstruction de suffixes wide, flag, LOQ PCB=0, données censurées traitées comme concentration finie. Réécrire sur table longue, garder les états et tracer la disponibilité avant/après conversion. Préserver la sélection et séparer estimation et observation. | Bloquante |
| 02_CHOPIN_diet.R | soles_contam supprimé ; mass_tot_gww désormais NA pour les 16 pools G0. Utiliser mass_mean_ind_gww pour masse individuelle, SD biométrique correspondante, n_fish et masse totale uniquement selon finalité. Appliquer eligible_prey et joindre la taxonomie figée avec audit. | Bloquante |
| 03_CHOPIN_BMF_gamma.R | Dépend des résultats de 01/02 ; classification via species plutôt que compartment ; trois agrégations, clés comprenant unité mais pas les nouveaux identifiants en amont. Extraire un moteur unique, conserver couvertures et ratios non estimables. | Haute |
| 03b_CHOPIN_zero_safe_sensitivity.R | Bonne distinction zéro vs ratio non estimable ; tester grille complète, contrastes bornés et tous-zéros. | Moyenne |
| 04_CHOPIN_gamma_vs_lognormal.R | Duplique calc_bmfs de 03 ; réutiliser même fonction et mêmes enregistrements, tracer repli et comparer références. | Haute |
| 05_CHOPIN_sample_inventory_supplementary.R | Détecte les composés via suffixes de colonnes et groupe par sample_TAG ; remplacer par inventaire long, clé complète et filtre de régime partagé. Distinguer plan analytique, enregistrement disponible et retenu. | Bloquante |
| 06_CHOPIN_BMF_mass_quantiles.R | Calcul BMF parallèle ; conserver Q25/médiane/Q75 comme scénarios déterministes, vérifier même univers taxonomique et égalité au scénario médian. | Haute |
| 07_CHOPIN_leave_one_prey_out.R | Moteur parallèle ; réutiliser agrégation commune, distinguer retrait dernier taxon du phylum et perte de couverture. | Haute |
| 08_CHOPIN_prey_season_sensitivity.R | benthos_contam supprimé ; clé et saison canonique ; éviter les divisions par zéro ou poids manquants, distinguer sensibilité sans refit. | Bloquante |
| 09_CHOPIN_HBCDD_isomer_bounds.R | Duplique fit_censored_group de 01 et moteur BMF ; exige concentration finie pour censurés. Revoir contrat, conserver LOQ individualisée et distinguer bornes analytiques et IC. | Haute |
| 10_CHOPIN_postrun_provenance.R | Anciens objets, clé partielle, contrôle surtout saisons et timestamps ; tester égalité des clés et valeurs, hashes, filtres et origine de chaque export. | Bloquante |
| 11_CHOPIN_reproductibility_manifest.R | Bonne base SHA/contextes Git/R ; intégrer données réellement chargées, configuration complète, version Btrait, tests, sorties et état d'exécution. | Haute |
| R/data.R, man/, data/ | Documentation de jeux produits ; mettre à jour le contrat et régénérer seulement après validation des fonctions. | Haute |
| Article.Rmd, Article_SI.Rmd, README.Rmd | Ancienne version/noms, wording whole-body trompeur, panel PFAS ; ajuster méthodes, tableaux/sensibilités, puis rendre contre exacts objets régénérés. | Haute |
| DESCRIPTION, NAMESPACE, CI | Ancien RemoteSha, pas de testthat ni renv.lock dans BMF, CICD R CMD check ne reconstruit pas les scripts exclus du tarball. Distinguer runtime, développement et reproduction complète. | Haute |

## 4. Décisions scientifiques à séparer de la migration technique
1. Périmètre : préserver G0 automne vs benthos spring+autumn. G1/G2 restent dans data, pas d'ajout automatique aux BMF. Une extension ontogénétique serait une analyse distincte.
2. Préparation et référence : G0/G1 homogénat éviscéré avec foie, concentration rapportée à la masse avant dissection; contenu digestif exclu. G2 foie/gonades/rest : masses et bases tissulaires. Pas d'agrégation G2 non pondérée, ni d'application d'un facteur de correction ad hoc aux G0. Des conversions de masse ne changent pas la base biologique.
3. Censure : maintien LB/MB/UB, gamma référence et lognormal sensibilité ; positives estimées conservées avec audit séparé, manquants exclus du likelihood mais dénombrés. Confirmer l'hypothèse que les observations analysables sont représentatives. Le MLE doit recevoir les LOQ après la même conversion que les concentrations. Tester limite et convergence, petit effectif, groupes totalement censurés, repli LOQ/2. Les ratios avec dénominateur nul sont non estimables, pas zéro ; un numérateur nul avec dénominateur positif donne zéro.
4. Biomasse : masse de référence mg AFDW/individu, choisir la plus faible médiane si deux sources, match hiérarchique, facteur siphon 3,75 %. Conserver initialement mais documenter et vérifier chaque hypothèse, y compris couverture des masses inconnues et ration alimentaire sans masse. La masse G0 individuelle et les masses de proies sont des objets conceptuellement distincts.
5. Le ratio de moyennes par phylum pondéré en AFDW est un indicateur opérationnel. La combinaison de poids AFDW avec concentrations normalisées lipides ou DW n'est pas la concentration physique d'un repas. Un autre estimand dose/reconstitution physique demanderait des fractions de masses pertinentes par taxon et tissu ; ne pas convertir AFDW en DW/WW sans relation documentée. Vérifier pondération égale de phyla, espèce égale au sein d'un phylum, renormalisation et couverture par composé.
6. Isotopes : aucun calcul isotopique effectif dans le pipeline BMF actuel. Ne pas introduire silencieusement les isotopes comme covariable ou preuve de transfert. Données disponibles : CAPES 100 benthos et 174 soles, CHOPIN 8 benthos, 1 sole, 24 sédiments. Harmonisation des longueurs déjà effectuée. CHOPIN extraction lipidique et homogénat éviscéré vs CAPES muscle dorsal et normalisation C:N du delta13C déjà appliquée. Si ajout de contexte trophique, séparer protocole, source, saison, site, matrice et âge ; aucun second ajustement du delta13C. Les signatures sédiment dupliquées entre tables ne sont pas des réplicats indépendants.
7. Le BMF de terrain est un ratio opérationnel, pas une preuve à lui seul de biomagnification. Les pools chimiques, individus du régime et prélèvements de proies ne sont pas nécessairement contemporains/appariés. Les analyses de sensibilité ne sont pas des intervalles de confiance.

## 5. Architecture proposée
Conserver les scripts, outputs RDS/CSV documentés et manuscrits comme couche d'orchestration. Extraire les transformations testables sous R/ : validate_source_data, prepare_bmf_chemistry, select_compounds, fit_censored_group, build_censoring_scenarios, prepare_diet_observations, match_reference_masses, calculate_diet_weights, calc_bmfs et helpers provenance. Noms provisoires, pas de promesse d'API publique avant stabilisation. La source data reste propriétaire du format canonique : BMF ne doit pas recoder sa préparation ou recréer des objets wide. Préparer un schéma analytique BMF distinct, préserver traçabilité et identifiants. Les fonctions doivent retourner des objets (résultats + diagnostics), pas écrire de fichiers ni charger des packages à leur insu. Les scripts font I/O et visualisation.

## 6. Plan et critères de passage
- Étape 2 (prochaine) : figer baseline et configuration, brancher nouveau contrat, tests sur clés, états, conversions, inventaire et cohortes ; contrôle ligne à ligne des différences LOQ/concentrations et concordance des composés. Récupérer ou vérifier SHA officiel selon release.
- Étape 3 : factoriser calcul et MLE, garantir égalité des cas de référence 03/04/06/09 ; contrôler extrêmes et couverture ; gestion cohérente des non-estimables.
- Étape 4 : valider les résultats dans R (gamma/lognormal compris), réexaminer hypothèses et sensibilités ; faire un bilan des changements avant révision du manuscrit.
- Étape 5 : simplifier/documenter, découpler calcul et export, éliminer duplications, source unique des paramètres.
- Étape 6 : testthat (fixtures minimales et régression), README.Rmd, DESCRIPTION (imports des fonctions réellement utilisées, suggests pour scripts et publication), NAMESPACE, environnement R reproductible et CI avec reconstruction explicite.
- Étape 7 : exécuter sur checkout propre, sans résultats préexistants, validation des objets, comparaison des sorties, R CMD check, installation fraîche, rendu README et Article/SI, vérification des figures/tableaux/références, provenance et archivage. Ne pas déclarer la migration validée avant ces étapes.
