FUNCTION_BLOCK FB_Modes
  VAR_INPUT
    xMarche : BOOL;
    xArret : BOOL;
    xModeManu : BOOL;
    xManuTapis : BOOL;
    xBacPlein : BOOL;
    xBloquant : BOOL;
    xVide : BOOL;
  END_VAR
  VAR_OUTPUT
    iEtape : INT;
    xMoteur : BOOL;
    xAlimentation : BOOL;
    xAutorise : BOOL;
    xKlaxon : BOOL;
  END_VAR
  VAR
    fMarche : R_TRIG;
    tKlaxon : TON;
    xDemandeArret : BOOL;
  END_VAR

(* GRAFCET des modes code en CASE
   0 = arret, 1 = avertissement sonore, 2 = production,
   3 = vidange du tapis, 4 = manuel, 9 = defaut *)
fMarche(CLK := xMarche);
tKlaxon(IN := iEtape = 1, PT := T#2s);
xDemandeArret := xArret OR xModeManu OR xBacPlein;

IF xBloquant THEN
  iEtape := 9;
ELSE
  CASE iEtape OF
    0: IF xModeManu THEN iEtape := 4;
       ELSIF fMarche.Q AND NOT xDemandeArret THEN iEtape := 1; END_IF;
    1: IF xDemandeArret THEN iEtape := 0;
       ELSIF tKlaxon.Q THEN iEtape := 2; END_IF;
    2: IF xDemandeArret THEN iEtape := 3; END_IF;
    3: IF xVide THEN iEtape := 0;
       ELSIF fMarche.Q AND NOT xDemandeArret THEN iEtape := 2; END_IF;
    4: IF NOT xModeManu THEN iEtape := 0; END_IF;
    9: iEtape := 0;
  ELSE
    iEtape := 0;
  END_CASE;
END_IF;

xKlaxon := iEtape = 1;
xMoteur := (iEtape = 2) OR (iEtape = 3) OR ((iEtape = 4) AND xManuTapis);
xAlimentation := iEtape = 2;
xAutorise := (iEtape = 2) OR (iEtape = 3) OR (iEtape = 4);

END_FUNCTION_BLOCK
