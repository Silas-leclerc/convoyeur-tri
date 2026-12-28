FUNCTION_BLOCK FB_Detection
  VAR_INPUT
    xMoteur : BOOL;
    xCodeur : BOOL;
    xB1 : BOOL;
  END_VAR
  VAR_OUTPUT
    xDefCodeur : BOOL;
    xDefBourrage : BOOL;
  END_VAR
  VAR
    xCodeurAvant : BOOL;
    tCodeur : TON;
    tBourrage : TON;
  END_VAR

(* Defauts qui demandent une temporisation.
   Codeur : plus de changement d'etat pendant 500 ms, tapis en marche.
   Bourrage : cellule B1 masquee 2 s (un colis normal la masque 1 s) *)
tCodeur(IN := xMoteur AND (xCodeur = xCodeurAvant), PT := T#500ms);
xCodeurAvant := xCodeur;
tBourrage(IN := xMoteur AND xB1, PT := T#2s);

xDefCodeur := tCodeur.Q;
xDefBourrage := tBourrage.Q;

END_FUNCTION_BLOCK
