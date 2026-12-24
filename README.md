# Monde Libre — Médieval

Jeu de simulation de vie en **low-poly à la première personne**, avec **monde médiéval à génération procédurale**, **monde vivant** (il évolue sans vous) et liberté totale.

## Lancer le jeu

1. Ouvrez Godot 4.2+
2. Importez le projet (`project.godot`)
3. Appuyez sur **F6** ou cliquez sur **Play**

## Contrôles

| Action | Clavier / souris | Mobile |
| --- | --- | --- |
| Regarder | Souris | Glisser à droite |
| Se déplacer | ZQSD ou flèches | Joystick virtuel bas-gauche |
| **Interagir** | **Cliquer sur une icône PNG** (ou E près d'un bâtiment) | **Taper sur une icône PNG** |
| Régénérer le monde | G | — |
| Libérer/capturer la souris | Échap | — |

Les **icônes PNG** (`icons/`) flottent au-dessus des bâtiments interactables et restent toujours visibles. Visez-les avec le crosshair `+` et cliquez/tapez dessus pour interagir.

## Le monde médiéval (génération procédurale)

À chaque lancement (ou avec **G**), un nouveau seed génère :
- Un **terrain avec relief** (bruit de Perlin, village aplati au centre)
- Un **château** avec donjon et tours
- Une **taverne**, une **forge**, un **marché** et des **maisons** disposées procéduralement
- Des **forêts** d'arbres low-poly en périphérie

## Liberté totale : que faire ?

Cliquez sur l'icône d'un bâtiment :
- **Taverne** (chope) → vous reposer, passer au jour suivant
- **Forge** (marteau) → changer de métier
- **Marché** (pièce) → gagner des pièces
- **Maison** → changer de statut familial
- **Château** (épée) → prêter serment (Chevalier), puis **nommer un bras droit**

## 🌍 Un monde qui vit sans vous (WorldSim)

Toutes les ~20 secondes, le monde évolue tout seul et la **📜 Chronique** (en haut à droite) rapporte les nouvelles :
- **⚔️ Guerres** : une faction peut déclarer la guerre à votre royaume de Valdoria (bonheur -8, impôts de guerre)
- **🕊️ Paix** et **🤝 Alliances** : une alliance rapporte des pièces commerciales, une rupture l'inverse
- **🗡️ Trahison du bras droit** : sa loyauté évolue discrètement (statut qualitatif : *très loyal*, *loyal*, *inquiet*, *suspicieux* — pas de jauge précise). S'il devient trop suspect, il peut vous trahir et emporter la moitié de vos pièces. Un bras droit très loyal vous fait au contraire des cadeaux
- **Événements de village** : récoltes, épidémies, marchands, affrontements entre royaumes

## Structure du projet

```
├── project.godot               # Configuration Godot 4 + autoloads GameState, WorldSim
├── icon.svg
├── icons/                      # Icônes PNG cliquables (château, taverne, forge, marché, maison)
├── scenes/
│   └── main.tscn               # Seule scène : tout le monde est généré en code
└── scripts/
    ├── main.gd                 # Orchestration, régénération du monde
    ├── game_state.gd           # Autoload : métier, famille, pièces, bonheur, bras droit
    ├── world_sim.gd            # Autoload : monde vivant (guerres, alliances, trahisons)
    ├── world_generator.gd      # Procgen : terrain, château, village, forêts + icônes
    ├── player.gd               # Première personne, clavier/souris/tactile, raycast icônes
    └── hud.gd                  # Interface : stats, chronique, crosshair
```
