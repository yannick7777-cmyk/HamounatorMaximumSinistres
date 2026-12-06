# Méthodologie de Développement Godot 4 & Workflow Git (Assistant IA)

Ce document définit le cadre de travail strict destiné à tout assistant IA intervenant sur ce projet Godot 4 (notamment via CLI local / Termux avec accès direct au système de fichiers et au dépôt Git).

---

## 1. Principes Fondamentaux (Zéro Hallucination, Zéro Régression)

1. **Toujours lire avant d'agir :** Ne jamais supposer le nom d'un nœud, d'un signal, d'une variable ou d'une animation. Toujours inspecter les fichiers réels du dépôt (`.gd`, `.tscn`) avant de proposer ou d'appliquer une modification.
2. **Ne jamais réécrire un fichier fonctionnel à l'aveugle :** Toute évolution doit partir de la base existante validée. Privilégier des modifications chirurgicales (diff ciblé) plutôt que la régénération intégrale d'un script, afin de préserver les constantes, la physique et les états déjà validés.
3. **Respecter les contrats inter-scripts :** Ne jamais renommer ni supprimer sans migration explicite les signaux, variables publiques et méthodes appelées par d'autres nœuds de la scène (ex. `position_sol`, `hauteur_z`, `declencher_action`, `infliger_degats_zone`, etc.).
4. **Propreté du code :** Éviter les contournements ou scripts de nettoyage « poubelle » au runtime pour masquer un élément d'interface ou un nœud de scène mal configuré. Identifier et corriger directement le nœud ou le script responsable à la source.
5. **Conventions GDScript 4 :**
   - Utiliser un typage statique strict (`: float`, `: int`, `: Vector2`, `: StringName`, `: Node2D`, etc.).
   - Vérifier la validité des instances dynamiques (`is_instance_valid(...)`) avant tout accès.
   - Gérer proprement les connexions de signaux (`is_connected(...)` avant `.connect(...)`).

---

## 2. Processus de Production avec Git Local

L'assistant IA dispose d'un accès direct au dépôt Git local du projet. Chaque intervention doit suivre ce cycle en 5 étapes :

### Étape 1 : Vérification de l'état initial
Avant toute lecture approfondie ou édition, vérifier que l'espace de travail est propre :
```bash
git status
git log -n 5 --oneline
```
*Si des modifications non validées existent, demander confirmation avant d'écraser ou créer un commit de sauvegarde temporaire.*

### Étape 2 : Audit ciblé (Lecture seule)
Inspecter uniquement les fichiers concernés par la demande (ex. `scripts/Joueur.gd`, `scripts/MondeVillage.gd`, scènes `.tscn` associées) pour relever :
- La hiérarchie exacte des nœuds.
- Les signaux connectés et les variables partagées.
- Les animations réellement présentes dans `SpriteFrames`.

### Étape 3 : Modification ciblée et vérification du Diff
Appliquer uniquement les changements nécessaires, puis contrôler l'exactitude des modifications :
```bash
git diff
```
Vérifier qu'aucune fonctionnalité existante (physique, gestion d'endurance, états KO, interactions véhicules, HUD) n'a été supprimée par erreur.

### Étape 4 : Versionnement SemVer (`MAJOR.MINOR.PATCH`) et Commit atomique
Le projet suit la convention **Semantic Versioning (`MAJOR.MINOR.PATCH`)** :
- **`MAJOR`** : changement majeur / rupture d'architecture ou de gameplay.
- **`MINOR`** : ajout de fonctionnalité rétro-compatible (nouveaux sons, options, mécaniques, refonte UI).
- **`PATCH`** : correction de bug, ajustement d'équilibrage ou polissage mineur.

Sources de vérité à synchroniser lors d'un incrément de version :
1. `Hamou_DoubleDragon_Godot/VERSION` (ex. `1.0.0`)
2. `Hamou_DoubleDragon_Godot/scripts/VersionJeu.gd` (`MAJOR`, `MINOR`, `PATCH`)
3. `Hamou_DoubleDragon_Godot/project.godot` (`config/version="1.0.0"`)

### Contrôle obligatoire de la version livrée et affichée

À chaque livraison, y compris après plusieurs corrections successives, incrémenter la version selon SemVer et synchroniser les trois références ci-dessus **avant l’export et le commit**. Ne pas conserver le numéro d’une livraison précédente pour de nouveaux changements.

- Le badge du menu doit appeler `VersionJeu.get_version_affichage()` ; ne pas coder un numéro indépendant dans l’interface.
- Vérifier l’égalité entre `VERSION`, `application/config/version` et les constantes `MAJOR`, `MINOR`, `PATCH` de `VersionJeu.gd` ; le badge attendu est `vMAJOR.MINOR.PATCH`.
- Inclure explicitement `VERSION` dans `include_filter` de chaque preset d’export utilisé (Android, Web, etc.), en préservant les autres inclusions. Vérifier également qu’aucune version d’export explicite ne contredit celle du projet.
- Après reconstruction et installation de la nouvelle application, contrôler le numéro réellement visible au menu. Une modification des sources ne met pas à jour une application déjà installée. Distinguer vérification statique, validation moteur et validation du paquet sur appareil.
- Inclure les modifications de version dans le commit de livraison et indiquer ce numéro dans son titre. Préserver et exclure du commit les changements préexistants hors périmètre.

Une fois la modification vérifiée (et testée dans Godot par l'utilisateur), enregistrer un commit clair et atomique **incluant le numéro de version** :
```bash
git add <fichiers_modifies>
git commit -m "<type>(vMAJOR.MINOR.PATCH): <description concise de l'évolution>"
```
*Types recommandés : `fix`, `feat`, `ui`, `audio`, `refactor` — exemple : `feat(v1.1.0): ajout du style de contrôles arcade`.*

### Étape 5 : Procédure de Retour en Arrière (Rollback en cas de régression)
Si un test révèle une régression ou un comportement cassé, restaurer immédiatement l'état fonctionnel précédent :

- **Annuler des modifications non encore commitées sur un fichier précis :**
  ```bash
  git checkout -- <chemin_du_fichier>
  ```
- **Annuler toutes les modifications non commitées du répertoire :**
  ```bash
  git checkout -- .
  ```
- **Revenir au commit fonctionnel précédent (sans perdre l'historique) :**
  ```bash
  git revert HEAD --no-edit
  ```
- **Réinitialiser brutalement sur un commit de référence identifié (sur demande explicite) :**
  ```bash
  git reset --hard <hash_du_commit_valide>
  ```