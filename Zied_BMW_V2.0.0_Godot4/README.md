# Étape 21 — Métadonnées Godot 4
Copier le dossier assets dans la racine du projet Godot. Les chemins res://assets/zied_bmw sont fixes. Charger la ressource SpriteFrames de la famille souhaitée dans AnimatedSprite2D (centered=true). Appliquer godot_offset du JSON à chaque changement d’animation, avant lecture. Les transitions et ancrages sont des données, pas un automate exécuté. Les dégâts restent sur la dernière frame; les effets sont des nœuds indépendants. Les ancrages proposés sont estimés et doivent être calibrés visuellement.

Contrôles Python : 166 frames comparées pixel à pixel à leur atlas, régions et offsets vérifiés, marge alpha >=32 px. Aucun test moteur Godot (exécutable absent). Les réserves visuelles de l’étape 20 restent applicables. Scènes et scripts prévus à l’étape 22.

## Étape 22
Voir AGENTS.md pour intégration IA. Ouvrir project.godot pour la démo autonome ; copier uniquement assets/zied_bmw dans un projet existant. Contrôleur visuel sans physique. Godot non exécuté.

## Release V2.0.0
Lire AGENTS.md avant intégration et VALIDATION.md pour les contrôles et limites.
