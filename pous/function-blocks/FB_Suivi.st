FUNCTION_BLOCK FB_Suivi
  VAR_INPUT
    xB1 : BOOL;
    xHaut : BOOL;
    xMetal : BOOL;
    xCodeur : BOOL;
    xFait1 : BOOL;
    xFait2 : BOOL;
  END_VAR
  VAR_OUTPUT
    xDemande1 : BOOL;
    xDemande2 : BOOL;
    iNbColis : INT;
    diBac1 : DINT;
    diBac2 : DINT;
    diBac3 : DINT;
    diRejets : DINT;
  END_VAR
  VAR
    aType : ARRAY [1..8] OF INT;
    aPos : ARRAY [1..8] OF INT;
    fB1 : F_TRIG;
    fCodeur : R_TRIG;
    xVuHaut : BOOL;
    xVuMetal : BOOL;
    xPlace : BOOL;
    i : INT;
  END_VAR

(* Suivi des colis en mm depuis la sortie de la cellule B1.
   Types : 1 = metal (bac 1), 2 = grand (bac 2), 3 = petit (bac 3)
   Une impulsion du codeur = 20 mm de tapis *)
fB1(CLK := xB1);
fCodeur(CLK := xCodeur);

IF xB1 THEN
  xVuHaut := xVuHaut OR xHaut;
  xVuMetal := xVuMetal OR xMetal;
END_IF;

(* 1. Avance de tous les colis *)
IF fCodeur.Q THEN
  FOR i := 1 TO 8 DO
    IF aType[i] > 0 THEN aPos[i] := aPos[i] + 20; END_IF;
  END_FOR;
END_IF;

(* 2. Colis ejecte par un verin *)
FOR i := 1 TO 8 DO
  IF xFait1 AND (aType[i] = 1) AND (aPos[i] >= 900) THEN
    aType[i] := 0;
    diBac1 := diBac1 + 1;
  ELSIF xFait2 AND (aType[i] = 2) AND (aPos[i] >= 1600) THEN
    aType[i] := 0;
    diBac2 := diBac2 + 1;
  END_IF;
END_FOR;

(* 3. Fin de tapis, ou colis passe sans avoir ete ejecte *)
FOR i := 1 TO 8 DO
  IF (aType[i] = 3) AND (aPos[i] >= 2400) THEN
    aType[i] := 0;
    diBac3 := diBac3 + 1;
  ELSIF ((aType[i] = 1) AND (aPos[i] > 1000)) OR
        ((aType[i] = 2) AND (aPos[i] > 1700)) THEN
    aType[i] := 4;
    diRejets := diRejets + 1;
  ELSIF (aType[i] = 4) AND (aPos[i] >= 2400) THEN
    aType[i] := 0;
  END_IF;
END_FOR;

(* 4. Nouveau colis identifie *)
IF fB1.Q THEN
  xPlace := FALSE;
  FOR i := 1 TO 8 DO
    IF (aType[i] = 0) AND NOT xPlace THEN
      xPlace := TRUE;
      aPos[i] := 0;
      IF xVuMetal THEN aType[i] := 1;
      ELSIF xVuHaut THEN aType[i] := 2;
      ELSE aType[i] := 3;
      END_IF;
    END_IF;
  END_FOR;
  xVuHaut := FALSE;
  xVuMetal := FALSE;
END_IF;

(* 5. Demandes d'ejection *)
xDemande1 := FALSE;
xDemande2 := FALSE;
iNbColis := 0;
FOR i := 1 TO 8 DO
  IF aType[i] > 0 THEN iNbColis := iNbColis + 1; END_IF;
  IF (aType[i] = 1) AND (aPos[i] >= 900) THEN xDemande1 := TRUE; END_IF;
  IF (aType[i] = 2) AND (aPos[i] >= 1600) THEN xDemande2 := TRUE; END_IF;
END_FOR;

END_FUNCTION_BLOCK
