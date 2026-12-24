# Monde Libre — Médieval

Jeu de simulation de vie en **low-poly à la première personne**, avec **monde médiéval à génération procédurale** et liberté totale :
- Choix de métier (fermier, forgeron, chevalier...)
- Vie familiale
- Pièces, bonheur, jours qui passent
- Monde différent à chaque partie (ou à régénérer à volonté)

## Lancer le jeu

1. Ouvrez Godot 4.2+
2. Importez le projet (`project.godot`)
3. Appuyez sur **F6** ou cliquez sur **Play**
4. Cliquez dans la fenêtre pour capturer la souris

## Contrôles

| Action | Touche |
| --- | --- |
| Regarder | Souris |
| Se déplacer | ZQSD ou flèches |
| Interagir (près d'un bâtiment) | E |
| Régénérer le monde | G |
| Libérer/capturer la souris | Échap |

## Le monde médiéval (génération procédurale)

À chaque lancement (ou avec **G**), un nouveau seed génère :
- Un **terrain avec relief** (bruit de Perlin, village aplati au centre)
- Un **château** avec donjon et tours
- Une **taverne**, une **forge**, un **marché** et des **maisons** disposées procéduralement
- Des **forêts** d'arbres low-poly en périphérie

## Liberté totale : que faire ?

Approchez-vous d'un bâtiment et appuyez sur **E** :
- **Taverne** → vous reposer, passer au jour suivant
- **Forge** → changer de métier
- **Marché** → gagner des pièces
- **Maison** → changer de statut familial
- **Château** → prêter serment et devenir Chevalier

Les statistiques s'affichent en haut à gauche, les messages en haut de l'écran.

## Structure du projet

```
├── project.godot               # Configuration Godot 4 + autoload GameState
├── icon.svg
├── scenes/
│   └── main.tscn               # Seule scène : tout le monde est généré en code
└── scripts/
    ├── main.gd                 # Orchestration, régénération du monde (G)
    ├── game_state.gd           # Autoload : métier, famille, pièces, bonheur, jours
    ├── world_generator.gd      # Procgen : terrain, château, village, forêts
    ├── player.gd               # Première personne, déplacement, interactions
    └── hud.gd                  # Interface construite en code
```
