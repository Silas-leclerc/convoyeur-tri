FUNCTION_BLOCK FB_Verin
  VAR_INPUT
    xDemande : BOOL;
    xAutorise : BOOL;
    xSorti : BOOL;
    xRentre : BOOL;
    xAcquit : BOOL;
  END_VAR
  VAR_OUTPUT
    xCmd : BOOL;
    xFait : BOOL;
    xDefaut : BOOL;
  END_VAR
  VAR
    iPhase : INT;
    tCourse : TON;
  END_VAR

(* Verin simple effet a rappel par ressort : sans commande, il rentre.
   Phases : 0 = repos, 1 = sortie, 2 = rentree *)
xFait := FALSE;

IF xAcquit THEN xDefaut := FALSE; END_IF;

IF xDefaut OR NOT xAutorise THEN
  iPhase := 0;
ELSE
  CASE iPhase OF
    0: IF xDemande AND xRentre THEN iPhase := 1; END_IF;
    1: IF xSorti THEN
         iPhase := 2;
         xFait := TRUE;
       ELSIF tCourse.Q THEN
         xDefaut := TRUE;
         iPhase := 0;
       END_IF;
    2: IF xRentre THEN
         iPhase := 0;
       ELSIF tCourse.Q THEN
         xDefaut := TRUE;
         iPhase := 0;
       END_IF;
  END_CASE;
END_IF;

(* La course dure 300 ms, on tolere 450 ms *)
tCourse(IN := (iPhase > 0) AND NOT xFait, PT := T#450ms);
xCmd := iPhase = 1;

END_FUNCTION_BLOCK
