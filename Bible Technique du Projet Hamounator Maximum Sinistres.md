# Bible Technique — Hamounator : Maximum Sinistres

Document de référence technique recensant l'architecture, les mécaniques validées, les contrats entre scripts et les règles de gameplay du projet **Hamounator : Maximum Sinistres** (Godot 4, développement cible mobile/tactile et clavier).

---

## 1. Concept & Boucle de Jeu

- **Genre :** Beat'em up arcade 2.5D en vue latérale avec profondeur sur la route (`Y`).
- **Objectif :** Détruire un maximum de véhicules et neutraliser les conducteurs en fuite dans un temps imparti (`DUREE_PARTIE = 120.0` secondes) pour maximiser le score et grimper dans les formules d'assurance (multiplicateurs).
- **États de partie (`MondeVillage.gd` -> `etat_partie`) :**
  1. `ATTENTE_START` : Écran d'accueil sur la scène, sélection de la difficulté (`facile`, `normal`, `difficile`), bouton `▶ START`.
  2. `GET_READY` : Décompte visuel (`GET READY ! — 3..2..1`) suivi de `🔥 FIGHT ! 🔥` avant l'activation des contrôles du joueur.
  3. `EN_COURS` : Phase active (spawns de véhicules, gestion du chrono, combos, bonus/malus).
  4. `EN_PAUSE` : Gel de la partie avec panneau `REPRENDRE` / `REDÉMARRER`.
  5. `TERMINE` : Fin du temps ou arrêt manuel (`⏹ STOP`), animation `victoire` du joueur, saisie du pseudo si qualifié dans le Top 5 local (`user://meilleurs_scores_sinistre.cfg`).

---

## 2. Architecture du Monde (`MondeVillage.gd`)

### Dimensions & Profondeur 2.5D
- **Dimensions du niveau :** `LEVEL_WIDTH = 8192.0`, `LEVEL_HEIGHT = 1024.0`.
- **Couloir de déplacement sur la route (`Y`) :** de `785.0` (haut de route / loin) à `995.0` (bas de route / proche).
- **Simulation de profondeur :**
  - Le tri d'affichage (`z_index`) est indexé sur `int(position_sol.y)` (avec bonus de `z_index` lorsque le joueur est sur un toit ou porte un véhicule).
  - Facteur d'échelle dynamique selon la position `Y` sur la route : de `0.84` (`Y = 785.0`) à `1.16` (`Y = 995.0`), combiné à l'échelle de base du joueur et aux effets temporaires (ex. mode Fury x2).
- **Caméra & Parallaxe :**
  - Suivi horizontal lissé (`camera_x`) centré autour de `position_sol.x - visible_width * 0.42`.
  - Calques `Parallax2D` : `Sky` (`0.05`), `Decor` (`0.30`), `Street` (`1.0`).

### Système de Score, Combos & Formules
- **Multiplicateur de combo :** Chaque véhicule détruit dans un délai `combo_delai = 8.0s` incrémente `multiplicateur` (jusqu'à `x10`), multiplié ensuite par les bonus temporaires (`_mult_bonus_cumulatif`), la difficulté et l'effet `extrat_corpo_timer` (x2).
- **Titres de Formules d'Assurance (selon le multiplicateur total actif) :**
  - `x1` : *Formule Simple Risque*
  - `x2` à `x3` : *Formule Tiers*
  - `x4` à `x5` : *Formule Risque Aggravé*
  - `x6` à `x10` : *Formule Tout Risques*
  - `x11` à `x50` : *Formule 'Tranquile'*
  - `x51` à `x100` : *Formule 'Peinnard'*
  - `> x100` : *Formule Pile Poil*

### Difficultés
- **`facile`** : Vitesse `x0.80`, spawns espacés (`x1.35`), max `4` véhicules, score `x0.85`, résistance `x0.75`.
- **`normal`** : Équilibré (`x1.0`), max `5` véhicules (`MAX_VEHICULES_SIMULTANES`).
- **`difficile`** : Vitesse `x1.30`, spawns rapides (`x0.72`), max `7` véhicules, score `x1.35`, résistance `x1.45`.

---

## 3. Personnage Joueur (`Joueur.gd` — Base de Référence)

### Constantes Physiques & Limites
- **Déplacement :** `VITESSE_MARCHE = 310.0`, `VITESSE_COURSE = 490.0` (seuil stick `> 0.72`).
- **Saut & Gravité :** `GRAVITE = 1480.0`, `FORCE_SAUT_MIN = -780.0`, `FORCE_SAUT = -1520.0`, `DUREE_MAINTIEN_SAUT_MAX = 0.28`, `VITESSE_SAUT_HORIZ = 540.0`, `VITESSE_DESCENTE_DOWN_PUNCH = 1150.0`.
- **Bornes terrain :** `X` dans `[80.0, 8112.0]`, `Y` dans `[785.0, 995.0]`.
- **Échelle visuelle de base :** `ECHELLE_VISUEL_BASE = 0.75` sur le nœud `Visuel`.

### Mécaniques de Combat, Saut & Interaction Véhicules
1. **Saut variable & Double saut :**
   - Appui court : impulsion minimale (`FORCE_SAUT_MIN`). Maintien prolongé jusqu'à `0.28s` : montée progressive vers `FORCE_SAUT`.
   - Un second appui en l'air déclenche un double saut (`_nb_sauts_air < 1`).
2. **Attaques & Coûts en Endurance (`COUT_ENDURANCE` / `DEGATS_ATTAQUES` / `PORTEE_ATTAQUES`) :**
   - `punch` : dégâts `25.0`, coût `12.0`, portée `165.0`.
   - `down_punch` : dégâts `26.0`, coût `16.0`, portée `360.0`. Déclenchée en l'air (`hauteur_z < -1.0`), provoque une descente rapide (`VITESSE_DESCENTE_DOWN_PUNCH`) avec dégâts continus et onde d'impact à l'atterrissage.
   - `kick` : dégâts `45.0`, coût `24.0`, portée `200.0`.
   - `upkick` : dégâts `55.0`, coût `30.0`, portée `225.0`.
   - `special_attack` : dégâts `85.0`, coût `48.0`, portée `255.0` (onde de choc visuelle).
3. **Soulèvement, Port & Lancer de Véhicules :**
   - Action `lever` / `catch` : soulève un véhicule proche non détruit (`HAUTEUR_PORT_AU_DESSUS_TETE = 245.0`).
   - Pendant le port : consommation continue d'endurance (`COUT_ENDURANCE_PORT_SEC = 16.0/s`), l'animation `lever` joue une seule fois et se fige sur sa dernière frame (`_figer_sur_derniere_frame(&"lever")`), le joueur peut s'orienter gauche/droite.
   - Action `throw` (ou `lever`/`catch` en portant) : projette le véhicule (`etre_jete(direction_regard, 120.0)`).
4. **Toit des Véhicules :**
   - En retombant sur un véhicule (`vitesse_z > 0.0`), le joueur atterrit sur le toit (`HAUTEUR_TOIT_VEHICULE = 242.0`, `DECALAGE_PIEDS_SUR_TOIT_Y = -24.0`), inflige `DEGATS_ATTERRISSAGE_TOIT = 18.0`, peut marcher/courir sur le toit et est transporté avec le véhicule.
5. **Gestion de l'Endurance & État KO :**
   - Régénération : `regen_endurance_sec = 14.0` après `delai_avant_regen = 0.6s`.
   - Si `endurance <= 0.0` : déclenchement de l'état `en_ko` (lâche le véhicule porté, joue `loose` figé sur la dernière frame, affiche `CompteurKOArcade`). Le joueur se relève dès que `endurance >= SEUIL_RECHARGE_KO` (`95.0`).

### Animations Attendues (`AnimatedSprite2D`)
- Repos : `idle1` (standard), `idle2` (posture combat).
- Déplacement : `walk_east`, `run_east`, `walk_up`, `run_up`, `run_down` (ou `walk_down`).
- Saut : `jump`.
- Combat & Interactions : `punch`, `down_punch`, `kick`, `upkick`, `special_attack`, `lever` (non bouclée), `load`.
- États spéciaux : `loose` (KO, non bouclée), `victoire` (fin de partie).

---

## 4. Contrats d'Interface & Items Bonus/Malus

### Contrôles Tactiles (`InterfaceTactile`)
- Lecture du stick virtuel via `set_joystick_direction(dir: Vector2)` ou inspection des enfants de `InterfaceTactile` (`vecteur_direction` / `direction`).
- Déclenchement des actions via `declencher_action(type_action: StringName)`.

### Items Bonus & Malus (`ItemBonusMalus.gd` / `GestionnaireBonusItems.gd`)
- **Bonus positifs :**
  - `score_add` : Gain immédiat de points multipliés.
  - `endurance_boost` (*Kebab Dr Zeb*) : Augmente temporairement `endurance_max` et élargit la barre d'endurance.
  - `vitesse_boost` (*Café*) : Augmente `multiplicateur_vitesse` du joueur.
  - `gel_temps` (*Chronomètre*) : Gèle temporairement le décompte du temps de partie.
  - `fury_postgre` (*Peluche Éléphant*) : Agrandit le joueur (x2), endurance infinie, dégâts `x3.5`, tremblements de sol à chaque pas, saut désactivé pendant la durée de l'effet.
  - `mult_x2` / `mult_x5` (*Constat amiable*) : Multiplie temporairement le multiplicateur de score.
  - `extrat_corpo_timer` : Gel du temps et bonus score x2 lors de dégâts corporels.
- **Malus :**
  - `score_sub` : Retrait de points proportionnel au multiplicateur actif.
  - `purge_bonus` : Annule immédiatement tous les bonus temporaires et réinitialise le multiplicateur à `x1`.


---

## 5. Mode PNJ (v2.3.0)

### Principe
- Troisième carte « MODE PNJ » de l'écran *Select Your Fighter* → écran `SelectionPNJ.gd` : grille du casting (14 PNJ), vitrine animée, fiche véhicule (action spéciale, stats), choix du camp.
- **Camp Hamou** : règles Maximum Sinistres (détruire). **Camp Assur** : règles Assur Pile Poil (réparer, dégâts collatéraux pénalisés). `MondeVillage.est_mode_assur_pile_poil()` renvoie vrai pour le camp Assur (cache `_camp_pnj_assur`) ; les scripts du décor appellent cette fonction au lieu de comparer `mode_personnage`.
- Session : `ConfigIA.definir_session_pnj()` / `lire_session_pnj()` / `lire_session_camp_pnj()` (repli sur les préférences `[pnj]` de `user://hamounator_settings.cfg`). Options : `charger_options_pnj()` (`duree_renfort` 15/20/25 s, `riposte_boss`, `course_auto`).

### Scripts
| Script | Rôle |
| --- | --- |
| `ModePNJ.gd` | Contrôleur greffé sur le Joueur (`joueur.mode_pnj`) : combat à pied, poches, véhicule, allié, riposte, carte HUD. |
| `EtatModePNJ.gd` | État pur : PNJ, camp, 2 poches fixes, statistiques du run. |
| `VisuelsPNJ.gd` | SpriteFrames du casting + animations composées (`pnj_punch`, `pnj_kick`, `pnj_special`, `pnj_repair`, `pnj_assist`, `pnj_jump`, `pnj_hit`, `pnj_ko`, `pnj_klaxon`, `pnj_victory`) à partir des frames existantes (course 3 = extension, 9 = garde) + `pose()` procédurale (rotation / décalage / étirement, repère PNJ tourné à gauche). |
| `AlliePNJ.gd` | Allié Hamou ou Assur : ARRIVEE (chute sismique / vol) → ACTIF (casse ou répare, boss rival prioritaire) → DEPART (salut puis envol). |
| `SelectionPNJ.gd` | Écran de choix (clavier, manette, tactile). |

### Contrats Joueur ↔ ModePNJ
- `actualiser_joueur(delta) -> bool` (début de `_physics_process`, vrai = au volant), `action(type) -> bool` (début de `declencher_action`), `animer(nom)` (`_jouer_anim`, `_figer_sur_derniere_frame`), `filtrer_vecteur_marche(v)` (`_lire_entrees` : marche par défaut, SPRINT = `upkick`, joystick tactile analogique).
- Choc subi au volant : `Vehicule.subir_choc_pilote(degats, dir)`.

### Commandes
| Action | À pied | Au volant |
| --- | --- | --- |
| Stick | marcher (courir avec SPRINT) | ◀ ▶ accélérer / demi-tour, ▲ ▼ voie par paliers (trottoir 700, 834, 906, 978) |
| `punch` Z/J | Poing (Assur : RÉPARER) | Klaxon (piétons fuient, voitures se rangent) |
| `kick` X/K | Pied | Phares on/off + appel de phares |
| `special_attack` B/O | Spécial de l'allié : onde Hamou / Assistance 0 km | Spécial du modèle (`Vehicule.SPECIAUX_JOUEUR`) |
| `jump` Espace | Saut | Frein (+ direction opposée = marche arrière) |
| `upkick` C/L | Sprint (maintenu) | Frein |
| `lever` U | Monter (car-jacking possible) | Sortir |
| `throw` Y / `down_punch` V | Consommer poche 1 / poche 2 | idem |

### Jauge de renfort, allié et boss rival
- La jauge Ascentiel devient « RENFORT » : pleine → `ModePNJ.invoquer_allie()` (au lieu du boss), intro musicale du personnage allié puis son thème tant qu'il est présent. Pendant le renfort la jauge affiche le temps restant ; au départ `sur_depart_allie_pnj()` remet à zéro avec 5 s de répit.
- Points des actions de l'allié crédités au joueur ×0,5 (`ModePNJ.MULT_POINTS_ALLIE`, via `_aide_allie_active`).
- Riposte : boss du camp adverse 6,5 s après l'arrivée d'un renfort (dès le 2e, dès le 1er en Difficile, désactivable). Le boss est percutable en voiture.

### Scores
- Catégorie `pnj` ; entrées enrichies `pnj_id` et `camp` (`GestionnaireScores.ajouter_entree(..., details)`), affichage `PNJ💥` / `PNJ🛡` et icône de compteur selon le camp. Pseudo par défaut = prénom du PNJ.

### Compléments (retours de test v2.3.0)
- **Jauge pleine** (Settings › PNJ, `pnj/mode_jauge`) : `allie` (renfort : intro + musique, panneau boss réutilisé en « jauge alliée » avec portrait Hamou / Pile Poil et temps restant, départ animé), `boss` (boss du camp adverse exactement comme en mode classique via `MondeVillage.declencher_boss_jauge_pnj()` ; `_boss_jauge_pnj` verrouille la jauge à 100 jusqu'à la victoire) ou `alterne`. Point d'entrée unique : `ModePNJ.jauge_pleine()`.
- **Sons véhicules** : le véhicule piloté passe `prioritaire = true` à `GestionnaireAudio.jouer()` (ignore l'interrupteur trafic et les anti-chevauchements par famille qui avalaient le klaxon) ; moteur continu procédural (`definir_moteur_joueur`, `AudioStreamGenerator`, coupure auto après 0,3 s sans appel) ; atténuation du trafic adoucie (audible jusqu'à 1 500 px, −8 dB max).
- **Intro de Hamou** (`Music/HamouBossIntro.mp3`) : jouée à +5 dB sur le bus Master (hors bus Musique, même musique coupée), bus SFX baissé de 9 dB pendant la voix.
- **Camp Assur** : poing = réparation seule (clé 🔧, jamais de frappe) ; caisse à outils (`repair_kit`) convertie en bonus de poche `caisse_outils_pnj` par `ModePNJ.convertir_item()` : réparation de 6 éléments dans 440 px + 50 000 × multiplicateur courant.
- **Au volant, touche C / L (ex-frein bis)** : `Vehicule.embarder_joueur()` (camp Hamou, coup de volant dans le véhicule le plus proche, 80–170 dégâts) / `Vehicule.depanner_joueur()` (camp Assur, gyrophare + onde, répare jusqu'à 3 véhicules, points). Le frein reste sur Espace.
- **À pied** : SALUER (G / bouton tactile 👋, anim `pnj_salut`) ; bâtiments : U devant une porte → visite de 1,6 s puis objet aléatoire (stock du commerce prioritaire) en poche, recharge 25 s par bâtiment ; poches : appui court = utiliser, maintien 0,5 s = jeter au sol (`reemettre_item_donnees`, `delai_ramassage` 1,2 s).
- **Écran de sélection PNJ** : fiche à taille fixe avec contenu défilant, vitrine à hauteur explicite (le PNJ ne sort plus de l'écran).


---

## 6. Correctif 2.4.1 — lisibilité des scores et trafic allégé

### Scores
- `GestionnaireScores.SCORE_MAX = 99_999_999_999` (11 chiffres), partagé avec le client `ScoreManager.gd` ; même borne dans `deploy/server.js`.
- Format arcade commun `formater_score_arcade()` : 11 positions avec zéros initiaux. HUD standard/compact/minimal, records, classements du menu et de fin de partie, panneau arcade et score final utilisent ce format.
- Police des listes portée à 22 px ; métadonnées sur une ligne séparée, retour à la ligne et défilement. La synthèse des records de fin de partie est dans la zone défilante pour préserver la place des commandes.
- Les totaux statistiques du Palmarès restent des cumuls sans plafond à 11 chiffres. Les sauvegardes locales existantes sont conservées ; les valeurs déjà tronquées par l'ancienne borne ne peuvent pas être reconstituées.
- Le serveur local est adapté ; cette modification ne déploie pas l'API en ligne. Il faudra déployer `deploy/server.js` pour accepter les nouvelles valeurs en production.

### Apparition des véhicules : règle commune à tous les modes
- Les réglages de difficulté et les préférences enregistrées gardent leurs valeurs de référence. Le spawner applique la réduction globale après les modificateurs de densité, d'accalmie et d'événement : `ceil(ancien_plafond / 2)`.
- Circulation hors événement, avec les presets actuels : Facile 3 → 2 ; Normal 6 → 3 ; Difficile 8 → 4. Accalmies : respectivement 1, 2 et 2. En événement, le plafond réduit peut monter à 6. La sécurité globale passe de 14 à 7 véhicules de circulation ; les véhicules garés ont leur propre budget réduit (4 → 2, 5 → 3).
- Intervalle entre arrivées régulières multiplié par 2, y compris pendant les événements. Vague initiale : 3 → 2 ; salves d'événement : 2 → 1 ou 3 → 2, toujours soumises au plafond commun. Les deux sens de circulation restent possibles.
- `MondeVillage._spawn_vehicule()` contrôle le plafond pour tous ses appelants. Les événements ne peuvent plus ajouter une salve au-delà de ce plafond. Quand un événement dense se termine, les véhicules présents terminent naturellement leur passage ; aucune suppression brusque.
- Stationnement : plafond divisé par 2 pour les chunks et le renouvellement ; probabilité initiale par chunk également divisée par 2. `_spawn_vehicule_gare()` vérifie systématiquement le budget.
- Les cinq événements routiers, leurs durées, leur fréquence, leurs effets sur les conducteurs et leurs statistiques sont conservés. Le véhicule de départ du joueur PNJ reste disponible. La réduction concerne les apparitions et les budgets : ce n'est pas une garantie d'exactement 50 % d'objets à chaque instant (arrondis, véhicule joueur, épaves, déplacement de caméra).
- Optimisations post-2.4.0 conservées : climat, création progressive des bâtiments, caches du décor et traitement simplifié des véhicules garés.
