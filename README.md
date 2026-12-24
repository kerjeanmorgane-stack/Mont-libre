# Monde Libre — Médieval

Jeu de simulation de vie en **low-poly à la première personne**, avec **monde médiéval à génération procédurale**, **monde vivant** (il évolue sans vous) et liberté totale.

## Lancer le jeu

1. Ouvrez Godot 4.2+
2. Importez le projet (`project.godot`)
3. Appuyez sur **F6** ou cliquez sur **Play**
4. Sur mobile : glissez à droite pour regarder, zone bas-gauche pour le joystick, boutons à l'écran pour agir

## Contrôles

| Action | Clavier / souris | Mobile |
| --- | --- | --- |
| Regarder | Souris | Glisser à droite |
| Se déplacer | ZQSD ou flèches | Joystick virtuel bas-gauche |
| Interagir (près d'un bâtiment) | E | Bouton « ⚔ Interagir » |
| Régénérer le monde | G | Bouton « 🌍 Nouveau monde » |
| Libérer/capturer la souris | Échap | — |

## Le monde médiéval (génération procédurale)

À chaque lancement (ou avec **G** / le bouton 🌍), un nouveau seed génère :
- Un **terrain avec relief** (bruit de Perlin, village aplati au centre)
- Un **château** avec donjon et tours
- Une **taverne**, une **forge**, un **marché** et des **maisons** disposées procéduralement
- Des **forêts** d'arbres low-poly en périphérie

## Liberté totale : que faire ?

Approchez-vous d'un bâtiment et interagissez :
- **Taverne** → vous reposer, passer au jour suivant
- **Forge** → changer de métier
- **Marché** → gagner des pièces
- **Maison** → changer de statut familial
- **Château** → prêter serment (Chevalier), puis **nommer un bras droit**

## 🌍 Un monde qui vit sans vous (WorldSim)

Toutes les ~20 secondes, le monde évolue tout seul et la **📜 Chronique** (en haut à droite) rapporte les nouvelles :
- **⚔️ Guerres** : une faction peut déclarer la guerre à votre royaume de Valdoria (bonheur -8, impôts de guerre)
- **🕊️ Paix** et **🤝 Alliances** : une alliance rapporte des pièces commerciales, une rupture l'inverse
- **🗡️ Trahison du bras droit** : sa loyauté baisse avec le temps ; sous 30 %, il peut vous trahir et emporter la moitié de vos pièces. Une loyauté élevée (> 80 %) rapporte au contraire des cadeaux
- **Événements de village** : récoltes, épidémies, marchands, affrontements entre royaumes

## Structure du projet

```
├── project.godot               # Configuration Godot 4 + autoloads GameState, WorldSim
├── icon.svg
├── scenes/
│   └── main.tscn               # Seule scène : tout le monde est généré en code
└── scripts/
    ├── main.gd                 # Orchestration, régénération du monde
    ├── game_state.gd           # Autoload : métier, famille, pièces, bonheur, bras droit
    ├── world_sim.gd            # Autoload : monde vivant (guerres, alliances, trahisons)
    ├── world_generator.gd      # Procgen : terrain, château, village, forêts
    ├── player.gd               # Première personne, clavier/souris/tactile, interactions
    └── hud.gd                  # Interface : stats, chronique, boutons tactiles
```
