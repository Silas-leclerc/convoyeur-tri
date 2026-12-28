# Convoyeur de tri : analyse fonctionnelle et recette


## 1. Machine et choix techniques

Un tapis de 3 m transporte trois types de colis à 200 mm/s. Une cellule les identifie, un codeur suit leur position et deux vérins les poussent dans le bon bac. Les petits colis vont au bout du tapis.

| Colis | Détection | Destination |
| --- | --- | --- |
| Métallique | Capteur inductif | Bac 1, vérin 1 à 1500 mm |
| Grand | Capteur de hauteur | Bac 2, vérin 2 à 2200 mm |
| Petit | Aucun des deux capteurs | Bac 3, bout du tapis à 3000 mm |

Le projet est entièrement simulé sur PC, sans automate ni machine réels. Les dimensions et les vitesses sont des hypothèses de projet.

| Élément | Choix | Raison |
| --- | --- | --- |
| Automate | OpenPLC Editor 4.4.1 et son simulateur | Gratuit, langages de la norme CEI 61131-3 |
| Sécurités | Ladder | Lecture directe par un technicien de maintenance |
| Modes, suivi, vérins | Texte structuré (ST) | Tableaux et calculs plus lisibles qu’en ladder |
| GRAFCET | Instruction CASE en ST | L’éditeur SFC n’est pas disponible dans cette version |
| Supervision | Page web | Exécute le même programme, compilé pour le navigateur |

Le programme tourne toutes les 20 ms. Le tapis avance donc de 4 mm par cycle, bien moins que le pas du codeur (20 mm), et aucune impulsion n’est perdue.

## 2. GRAFCET des modes

La machine démarre à l’arrêt. Un klaxon de 2 s précède chaque mise en marche.

![GRAFCET des modes](grafcet.png)

Deux transitions complètent le schéma : une demande d’arrêt pendant le klaxon ramène à l’étape 0, et un nouvel ordre de marche pendant la vidange ramène en production.

Un bac plein (10 colis) compte comme une demande d’arrêt. Les colis déjà sur le tapis sont triés avant l’arrêt, donc un bac doit pouvoir en recevoir quelques-uns de plus que le seuil. La machine refuse de repartir tant que les bacs ne sont pas vidés.

## 3. Suivi des colis et éjection

Le suivi se fait au codeur et non avec une temporisation. Si le tapis s’arrête puis repart, chaque colis garde sa position exacte.

1. Pendant que le colis masque la cellule B1, le programme mémorise les signaux des capteurs inductif et de hauteur.
2. Quand le colis libère B1, il entre dans un tableau de 8 places avec son type et une position de 0 mm. Son centre se trouve alors à 600 mm du début du tapis.
3. Chaque impulsion du codeur ajoute 20 mm à la position de tous les colis.
4. À 900 mm, un colis métallique demande le vérin 1. À 1600 mm, un grand colis demande le vérin 2. À 2400 mm, un petit colis est compté dans le bac 3.
5. Un colis qui dépasse sa position d’éjection de plus de 100 mm devient un rejet. Il finit dans le bac 3 et il est compté à part.

Les vérins sont à simple effet : sans commande, le ressort les fait rentrer. Une coupure d’énergie les ramène donc en position sûre. Leur course dure 300 ms, et le programme signale un défaut au-delà de 450 ms.

En mode manuel, le suivi continue mais les éjections viennent du pupitre. Si l’opérateur éjecte à la main un colis encore suivi, les compteurs peuvent devenir faux. Il faut vider le tapis avant de travailler en manuel.

## 4. Alarmes et sécurités

Cinq alarmes bloquent la machine. Chacune reste mémorisée jusqu’à l’acquittement, qui n’a aucun effet si la cause est encore présente.

| Alarme | Cause | Délai |
| --- | --- | --- |
| A1 Arrêt d’urgence | xAU\_OK = 0 | Immédiat |
| A2 Vérin 1 | Course non terminée | 450 ms |
| A3 Vérin 2 | Course non terminée | 450 ms |
| A4 Codeur | Aucun changement d’état, tapis en marche | 500 ms |
| A5 Bourrage | Cellule B1 masquée, tapis en marche | 2 s |

Le bloc FB\_Securites contient 12 réseaux en ladder : 5 mémorisations, 5 acquittements, une chaîne de sécurité et le blocage. La chaîne met en série les cinq contacts d’alarme, comme une chaîne de sécurité câblée.

L’arrêt d’urgence vaut 1 quand tout va bien. Un fil coupé donne 0 et arrête la machine. Il est ici simulé dans un programme standard. Sur une machine réelle, il passerait par un relais ou un automate de sécurité.

## 5. Entrées, sorties et blocs

Les signaux de la machine sont produits par FB\_Simulation. Pour passer sur un automate réel, on remplace ce bloc par les entrées et sorties câblées.

| Signal | Sens | Rôle |
| --- | --- | --- |
| xMarche, xArret, xAcquit | Entrée | Boutons du pupitre |
| xAU\_OK | Entrée | Arrêt d’urgence, 1 = non actionné |
| xModeManu, xManuTapis, xManuV1, xManuV2 | Entrée | Mode manuel et ses commandes |
| xVideBacs | Entrée | Bacs vidés par l’opérateur |
| xB1, xHaut, xMetal | Entrée | Cellule, hauteur, capteur inductif |
| xCodeur | Entrée | Une impulsion tous les 20 mm |
| xV1Sorti, xV1Rentre, xV2Sorti, xV2Rentre | Entrée | Fins de course des vérins |
| Modes.xMoteur | Sortie | Moteur du tapis |
| Verin1.xCmd, Verin2.xCmd | Sortie | Électrovannes |
| Modes.xKlaxon | Sortie | Avertisseur sonore |
| xVoyantMarche, xVoyantDefaut | Sortie | Voyants |

| Bloc | Langage | Rôle |
| --- | --- | --- |
| main | ST | Appelle les blocs dans l’ordre |
| FB\_Modes | ST | GRAFCET des modes |
| FB\_Suivi | ST | Identification et suivi des colis |
| FB\_Verin | ST | Commande et surveillance, 2 instances |
| FB\_Bac | ST | Contenu et bac plein, 3 instances |
| FB\_Detection | ST | Défauts temporisés (codeur, bourrage) |
| FB\_Securites | Ladder | Mémorisation, acquittement, blocage |
| FB\_Simulation | ST | Tapis, colis, capteurs et pannes simulés |

## 6. Cahier de recette

Les 12 essais automatiques sont conformes au 28 décembre 2026. Ils ont été exécutés sur le programme généré par OpenPLC, avec STruC++ 1.0.0, le compilateur de l’éditeur.

| N° | Essai | Résultat attendu | Résultat |
|---|---|---|---|
| R01 | Ordre de marche | Klaxon 2 s, puis tapis en marche | Conforme |
| R02 | Tri pendant 2 min 30, puis arrêt | Aucun colis mal trié, tapis vidé, étape 0 | Conforme |
| R03 | Arrêt d’urgence en production | Tapis et vérins coupés, pas de redémarrage seul | Conforme |
| R04 | Reprise après arrêt d’urgence | Positions conservées, aucun colis mal trié | Conforme |
| R05 | Vérin 1 bloqué | Alarme A2, un colis en rejet, reprise normale | Conforme |
| R06 | Codeur coupé | Alarme A4 en moins de 0,6 s | Conforme |
| R07 | Cellule B1 masquée | Alarme A5 | Conforme |
| R08 | Bac plein | Arrêt après vidange, marche refusée jusqu’au vidage | Conforme |
| R09 | Mode manuel | Marche ignorée, tapis et vérin 1 commandés à la main | Conforme |
| R10 | Passage en manuel pendant la production | Tapis vidé avant l’étape 4 | Conforme |
| R11 | Commande manuelle hors mode manuel | Aucun effet | Conforme |
| R12 | Arrêt pendant le klaxon | Retour à l’étape 0, tapis immobile | Conforme |

Les essais R02, R03, R04, R05 et R10 sont faits avec une capacité de bac de 500 colis, pour que le bac plein n’interrompe pas la mesure. Une position d’éjection volontairement faussée fait échouer les essais de tri : ils détectent donc bien ce type d’erreur.
