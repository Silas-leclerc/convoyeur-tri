# Convoyeur de tri automatisé

Programme automate d'un convoyeur qui trie trois types de colis vers trois bacs, avec
suivi de position par codeur, gestion des défauts et supervision web.

Projet personnel **entièrement simulé sur PC** avec OpenPLC Editor 4.4.1 : aucun
automate ni machine réels.

![Supervision](docs/supervision.png)

**[Essayer la supervision en ligne](https://silas-leclerc.github.io/convoyeur/)**

Vidéo de démonstration (79 s) : [`docs/demo.mp4`](docs/demo.mp4). Analyse fonctionnelle et cahier de recette : [`docs/analyse_fonctionnelle.md`](docs/analyse_fonctionnelle.md).

## Fonctions

- Tri par type : métal, grand, petit.
- Suivi au codeur : un colis garde sa position exacte après un arrêt.
- Modes automatique et manuel, vidange du tapis avant l'arrêt.
- Cinq alarmes mémorisées, avec acquittement, et arrêt sur bac plein.
- Pannes simulables : vérin bloqué, codeur coupé, cellule masquée.

## Programme

| Bloc | Langage | Rôle |
|---|---|---|
| main | ST | Appelle les blocs toutes les 20 ms |
| FB_Modes | ST | GRAFCET des modes, codé en CASE |
| FB_Suivi | ST | Identification et suivi de 8 colis au maximum |
| FB_Verin | ST | Commande et surveillance d'un vérin (2 instances) |
| FB_Bac | ST | Contenu et bac plein (3 instances) |
| FB_Detection | ST | Défauts temporisés |
| FB_Securites | Ladder | Alarmes, acquittement, chaîne de sécurité |
| FB_Simulation | ST | Tapis, colis, capteurs et pannes simulés |

![Sécurités en ladder](docs/ladder.png)

## Essayer

**Dans OpenPLC** : ouvrir ce dossier dans OpenPLC Editor, cliquer sur Play, puis forcer
`xMarche` à vrai et à faux. `iEtape` doit passer à 1, puis à 2 après 2 s.

**Dans un navigateur** : ouvrir `supervision/index.html`. Le programme automate y est
compilé en WebAssembly, c'est donc le même code qui tourne.

Après une modification du programme, cette page doit être recompilée pour rester à jour.

## Essais

12 essais automatiques, tous conformes (`docs/resultats_essais.txt`) : démarrage, tri,
arrêt d'urgence, reprise, vérin bloqué, codeur, bourrage, bac plein, mode manuel.

## Limites

- L'arrêt d'urgence est simulé. Sur une machine réelle, il passerait par un relais ou un
  automate de sécurité.
- En mode manuel, éjecter un colis encore suivi fausse les compteurs.

## Outils

OpenPLC Editor, STruC++, WebAssembly.

Silas KUIDJEU TCHOUA, élève ingénieur à l'ENIB. [Portfolio](https://silas-leclerc.github.io)
