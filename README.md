# poe-utils

Scripts AutoHotkey v2 pour automatiser des actions répétitives dans **Path of Exile**.

---

## Scripts

### `utils/poe_utils.ahk` — Clics en grille

Parcourt automatiquement une zone de l'écran en grille et effectue des Ctrl+Clic ou Shift+Clic sur chaque cellule.

- Définir jusqu'à 2 zones via sélection visuelle à l'écran
- Configurer les dimensions de la grille (colonnes / lignes) et ignorer certaines cellules
- 3 macros : `F2` (zone 1, clic gauche), `Shift+F2` (zone 1, clic droit), `F3` (zone 2)
- `*` pour annuler à tout moment

→ Voir [utils/README.md](utils/README.md) pour le détail complet.

---

### `beasts/delete beast.ahk` — Suppression de bêtes

Interface graphique pour supprimer des bêtes en masse dans la ménagerie.

- Sélectionner une coordonnée cible à la souris
- Définir le nombre de Ctrl+Clics à effectuer (défaut : 50)
- Choisir une touche d'arrêt parmi une liste (sauvegardée entre sessions)
- Préférences persistées dans `beasts/delete_beast.ini`

---

### `beasts/REAMED.md` — Référence bêtes

Liste des bêtes à vendre et à supprimer avec les regex de recherche associées.

---

## Prérequis

- [AutoHotkey v2](https://www.autohotkey.com/v2/)

## Utilisation

Double-cliquer sur le fichier `.ahk` voulu pour le lancer. Les scripts sont indépendants et peuvent tourner simultanément.
