# AGENTS.md — Zied BMW V2 / Godot 4

## Mission
Intégrer cet asset 2D cel-shading dans un jeu side-scrolling existant. Ne pas recréer les images ni remplacer les animations. Copier `assets/zied_bmw/` à la racine du projet en conservant les chemins res://. Ne pas écraser le project.godot du jeu : celui fourni sert uniquement à la démonstration.

## Sources de vérité
- `assets/zied_bmw/animations.json` : régions, FPS, boucles, pivots, offsets, états persistants.
- Trois ressources SpriteFrames : vehicle_sprite_frames.tres, driver_sprite_frames.tres, effects_sprite_frames.tres.
- `vehicle.tscn` et `vehicle.gd` : contrôleur visuel de référence, pas un contrôleur physique.
- RAPPORT_ETAPE20.md : réserves et normalisation.

## Catalogue exact
| Animation | Groupe | Frames | FPS | Boucle | Cellule | Offset |
|---|---|---:|---:|---|---|---|
| `car_empty` | vehicle | 1 | 1 | non | [1088, 554] | [0.0, -224.0] |
| `car_occupied` | vehicle | 1 | 1 | non | [1088, 554] | [0.0, -224.0] |
| `car_idle` | vehicle | 8 | 8 | oui | [1088, 554] | [0.0, -224.0] |
| `car_drive` | vehicle | 12 | 24 | oui | [1088, 554] | [0.0, -224.0] |
| `car_accel` | vehicle | 8 | 16 | non | [1088, 554] | [0.0, -224.0] |
| `car_brake` | vehicle | 8 | 16 | non | [1088, 554] | [0.0, -224.0] |
| `car_reverse` | vehicle | 12 | 16 | oui | [1088, 554] | [0.0, -224.0] |
| `driver_exit` | vehicle | 12 | 12 | non | [1088, 810] | [0.0, -352.0] |
| `driver_enter` | vehicle | 12 | 12 | non | [1088, 810] | [0.0, -352.0] |
| `damage_light` | vehicle | 6 | 12 | non | [1088, 554] | [0.0, -224.0] |
| `damage_medium` | vehicle | 6 | 12 | non | [1088, 554] | [0.0, -224.0] |
| `damage_heavy` | vehicle | 6 | 12 | non | [1088, 554] | [0.0, -224.0] |
| `wreck_idle` | vehicle | 6 | 8 | oui | [1088, 554] | [0.0, -224.0] |
| `driver_idle` | driver | 8 | 8 | oui | [528, 768] | [0.0, -352.0] |
| `driver_walk` | driver | 12 | 12 | oui | [528, 768] | [0.0, -352.0] |
| `driver_run` | driver | 12 | 18 | oui | [528, 768] | [0.0, -352.0] |
| `smoke` | effects | 12 | 12 | oui | [512, 512] | [0.0, -224.0] |
| `fire` | effects | 12 | 18 | oui | [512, 512] | [0.0, -224.0] |
| `explosion` | effects | 12 | 24 | non | [1024, 1024] | [0.0, 0.0] |

## Contrat d'intégration
Instancier `res://assets/zied_bmw/vehicle.tscn` sous un Node2D ou CharacterBody2D du jeu. Positionner son origine au sol. Le véhicule regarde à gauche. Pour inverser la direction, retourner un parent visuel entier (y compris les points d'attache), pas uniquement la texture. Ne pas retourner les collisions par inadvertance. Appliquer une échelle uniforme commune au conducteur et au véhicule. Conserver centered=true et appliquer l'offset JSON à chaque changement d'animation. Ne jamais rogner les marges alpha de 32 px ni recalculer les régions à partir de la silhouette. Ne pas activer de mipmaps sans vérifier les fuites entre cellules.

```gdscript
var visual = preload("res://assets/zied_bmw/vehicle.tscn").instantiate()
add_child(visual)
# Après _ready :
visual.play_vehicle("car_accel")
```

API : `play_vehicle(anim)`, `exit_vehicle()`, `enter_vehicle()`, `play_driver(anim)`, `apply_damage()`, `destroy_vehicle()`, `reset_visuals()`. Signaux : `driver_changed(outside)`, `state_changed(animation)` (ce dernier n'est pas exhaustif). Les appels interdits par l'état courant sont ignorés. Ne pas attendre animation_finished pour une animation en boucle.

## États et limites
Accélération → conduite ; freinage → arrêt ; sortie → voiture vide + conducteur indépendant ; entrée → voiture occupée. Les dégâts s'accumulent par trois appels, le quatrième déclenche l'explosion. Conserver la dernière frame de chaque dégât ; ne pas revenir à un sprite intact. Le contrôleur de référence bloque la conduite et l'entrée/sortie après dégâts car aucun cycle de roues endommagées n'est fourni. Le jeu peut déplacer l'état persistant si nécessaire, sans inventer de sprite. Fumée et feu utilisent deux nœuds distincts ; explosion utilise un troisième. Les ancrages capot (-300,-200), explosion (0,-180) et conducteur (-220,0) sont des estimations à calibrer. L'explosion remplace le véhicule par l'épave à sa fin. Le jeu hôte doit décider du sort du conducteur et des règles de gameplay ; aucun dommage aux personnages n'est simulé.

## Travail à réaliser dans le jeu hôte
- Connecter entrées, vitesse, collisions, hitboxes, caméra et logique de santé au contrôleur visuel. Ne pas déplacer les sprites par frame pour simuler le mouvement du jeu.
- Transférer le conducteur à un acteur indépendant si nécessaire ; éviter les doublons pendant entrée/sortie. Le demo ne déplace pas le conducteur.
- Pour un export Godot, inclure explicitement animations.json dans les filtres d'export des fichiers non ressources.
- Tester les 19 animations, les transitions, la persistance des dégâts, la réinitialisation et les effets superposés. Tester le retournement et les raccords à l'échelle du jeu. Vérifier les marges et l'absence de cisaillement visuel sur fond contrasté.
- Ne pas déclarer l'intégration validée sans exécuter Godot. Les cycles de marche/course et les raccords graphiques comportent des réserves historiques ; les marges alpha ne reconstruisent pas les coupures sources.

## Démo autonome
Importer project.godot fourni dans un dossier séparé. F6 sur demo.tscn ou F5. Touches 1 arrêt, 2 accélération, 3 freinage, 4 recul, E entrée/sortie, W marche, S attente, R course, D dégâts, X destruction, 0 reset. Aucun déplacement physique dans cette démo.

## Release V2.0.0
Voir VALIDATION.md à la racine du package. Le référentiel effectif car_drive est à 24 FPS. Les contrôles sont statiques, aucun test moteur effectué.
