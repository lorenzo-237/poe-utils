# poe_utils.ahk — Guide d'utilisation

## Raccourcis

| Touche       | Action                                     |
| ------------ | ------------------------------------------ |
| `Ctrl + F1`  | Enregistrer la zone 1 (sélection visuelle) |
| `Ctrl + F2`  | Enregistrer la zone 2 (sélection visuelle) |
| `F2`         | Parcourir la zone 1 — Ctrl+clic gauche     |
| `Shift + F2` | Parcourir la zone 1 — Ctrl+clic droit      |
| `F3`         | Parcourir la zone 2 — Shift+clic gauche    |
| `*`          | Annuler la macro ou la sélection en cours  |

---

## 1. Enregistrer une zone

1. Lance `poe_utils.ahk`
2. Place-toi dans le jeu sur l'écran voulu
3. Appuie sur `Ctrl+F1` (ou `Ctrl+F2` pour la zone 2)
4. L'écran s'assombrit — un bandeau blanc/vert au centre indique la zone en cours
5. **Clique et maintiens** depuis le coin haut-gauche de la grille, glisse jusqu'au coin bas-droite, puis relâche
6. Une fenêtre de configuration s'ouvre

> Appuyer sur `*` avant ou pendant le drag annule la sélection sans sauvegarder.

---

## 2. Fenêtre de configuration de la grille

Après chaque sélection, une fenêtre s'ouvre pour chaque macro associée à la zone :

```
▸ F2  (clic gauche)
Colonnes : [12]   Lignes : [5]

   1  2  3  4  5  6  7  8  9  10 11 12
1  □  □  □  □  □  □  □  □  □  □  □  □
2  □  □  □  □  □  □  □  □  □  □  □  □
...

[ ↺ Actualiser ]
```

- **Colonnes / Lignes** : modifier les dimensions de la grille
- **↺ Actualiser** : sauvegarde et rouvre la fenêtre avec la grille reconstruite
- **Cliquer une cellule** : la marquer `✗` (ignorée) — recliquer pour la réactiver
- **OK** : sauvegarde tout et ferme

---

## 3. Lancer une macro

- `F2` → toutes les cellules de la **zone 1**, `Ctrl+Clic` gauche
- `Shift+F2` → toutes les cellules de la **zone 1**, `Ctrl+Clic` droit
- `F3` → toutes les cellules de la **zone 2**, `Shift+Clic` gauche
- 120ms de délai entre chaque cellule

Pour annuler : **`*`** — s'arrête proprement et relâche le modificateur.

---

## 4. Structure de `zone.ini`

```ini
[ZONE]           ← coordonnées zone 1
x1=...
y1=...
x2=...
y2=...

[PARAM_F2]       ← paramètres F2 (ctrl+clic gauche, zone 1)
cols=12
rows=5
ignore_cells=    ← format : col,row;col,row  (1-based)

[PARAM_SF2]      ← paramètres Shift+F2 (ctrl+clic droit, zone 1)
cols=12
rows=5
ignore_cells=

[ZONE2]          ← coordonnées zone 2

[PARAM_F3]       ← paramètres F3 (shift+clic gauche, zone 2)
cols=12
rows=5
ignore_cells=
```

> Les sections `PARAM_*` sont gérées automatiquement via la fenêtre de configuration.

---

## Exemple — ignorer la dernière colonne pour F2

```ini
[PARAM_F2]
cols=12
rows=5
ignore_cells=12,1;12,2;12,3;12,4;12,5
```
