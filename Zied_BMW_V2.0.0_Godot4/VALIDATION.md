# Validation finale V2.0.0

- 19 atlas, 166 frames (98 véhicule, 32 conducteur, 36 effets).
- Comparaison RGBA exacte entre chaque région et PNG individuel : OK.
- Marge alpha minimale mesurée : 32 px.
- Dimensions, régions, pivots, offsets, FPS, boucles et chemins res:// : contrôlés statiquement.
- car_drive : 24 FPS dans les sources effectives, conservés (une synthèse antérieure indiquait 16).
- Aucun test moteur : Godot absent. Les scripts et scènes restent à tester.
- Les marges ne réparent pas les coupures présentes dans les dessins sources. Raccords, cycles de marche/course et ancrages estimés à valider visuellement. Pas de physique ni collisions ; pas de cycles de conduite endommagée.
