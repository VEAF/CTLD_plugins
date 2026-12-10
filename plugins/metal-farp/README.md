---
# Métadonnées documentaires du plugin.
# Ce fichier est la source de vérité pour la génération des pages docs/plugins/.
# Les fichiers docs/plugins/{nom}.md et {nom}.fr.md sont générés à partir d'ici
# via le skill generate-plugin-doc — ne pas les éditer à la main.

# Mods DCS requis pour ce plugin.
# Supprimer la section modUrls entière si le plugin n'utilise aucun mod.
# Chaque entrée : nom du type DCS tel que déclaré dans modTypes du .lua, + URL de téléchargement.
modUrls:
  - mod: FG_small_Helipad
    url: https://github.com/FullGas1/DCS-mods/tree/main/FG_small_Helipad
---

# Metal FARP

Ce plugin permet via CTLD de faire apparaître un héliport métallique de façon progressive pour simuler sa construction, en y ajoutant des objets pour obtenir un héliport "décoré" plus réaliste.

## Prérequis

- **CTLD** ≥ 2.0.0 chargé en premier.
- Le mod DCS **`FG_small_Helipad`** installé sur **tous** les clients.
  Sans lui, l'héliport ne peut pas apparaître.

## Installation

1. Téléchargez le fichier `.lua` du plugin (bouton ci-dessus).
2. Dans l'éditeur de mission, ajoutez un déclencheur `DO SCRIPT FILE` au **démarrage de la
   mission**, **après** le déclencheur qui charge `CTLD.lua`.
3. La scène ajoute une caisse dans le menu
   *Request Equipment* de CTLD ; déployez-la comme n'importe quelle caisse de scène FARP.

## Remarques

- DCS ne permet pas de supprimer un héliport : après le repack (*Pack Equipt*), la plateforme reste
  visible, en vue 3D et sur la carte F10. Son dépôt est vidé : le carburant repart avec la caisse.
- Si le serveur n'a pas le mod `FG_small_Helipad`, rien n'est déployé et un message le dit ;
  *Pack Equipt* rend la caisse. Le script ne peut pas détecter un mod absent chez un seul client.
- Une plateforme `FG_small_Helipad` posée n'importe où sur la carte dans l'éditeur de mission inscrit le mod
  dans les modules requis de la mission ; créée par le script seul, elle ne l'y inscrit pas. Annoncez aussi
  le mod aux joueurs.
