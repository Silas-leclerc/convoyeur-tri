FUNCTION_BLOCK FB_Simulation
  VAR_INPUT
    xMoteur : BOOL;
    xAlimentation : BOOL;
    xCmdV1 : BOOL;
    xCmdV2 : BOOL;
    xPanneV1 : BOOL;
    xPanneCodeur : BOOL;
    xPanneB1 : BOOL;
  END_VAR
  VAR_OUTPUT
    xB1 : BOOL;
    xHaut : BOOL;
    xMetal : BOOL;
    xCodeur : BOOL;
    xV1Sorti : BOOL;
    xV1Rentre : BOOL;
    xV2Sorti : BOOL;
    xV2Rentre : BOOL;
    diReel1 : DINT;
    diReel2 : DINT;
    diReel3 : DINT;
    diErreurs : DINT;
  END_VAR
  VAR
    aType : ARRAY [1..8] OF INT;
    aPos : ARRAY [1..8] OF REAL;
    rVitesse : REAL;
    rTapis : REAL;
    rDepuis : REAL := 700.0;
    rV1 : REAL;
    rV2 : REAL;
    iSuivant : INT := 1;
    xPlace : BOOL;
    i : INT;
  END_VAR

(* Procede simule, appele toutes les 20 ms.
   Tapis de 3000 mm a 200 mm/s, colis de 200 mm tous les 700 mm.
   B1 a 500 mm, verin 1 a 1500 mm, verin 2 a 2200 mm *)
IF xMoteur THEN
  rVitesse := MIN(200.0, rVitesse + 20.0);
ELSE
  rVitesse := MAX(0.0, rVitesse - 20.0);
END_IF;

(* Codeur : 10 mm a 1, puis 10 mm a 0 *)
rTapis := rTapis + rVitesse * 0.02;
IF rTapis >= 20.0 THEN rTapis := rTapis - 20.0; END_IF;
IF NOT xPanneCodeur THEN xCodeur := rTapis < 10.0; END_IF;

(* Verins : course de 300 ms, position de 0 a 1 *)
IF xCmdV1 AND NOT xPanneV1 THEN rV1 := MIN(1.0, rV1 + 0.0667);
ELSE rV1 := MAX(0.0, rV1 - 0.0667); END_IF;
IF xCmdV2 THEN rV2 := MIN(1.0, rV2 + 0.0667);
ELSE rV2 := MAX(0.0, rV2 - 0.0667); END_IF;
xV1Sorti := rV1 >= 0.99;
xV1Rentre := rV1 <= 0.01;
xV2Sorti := rV2 >= 0.99;
xV2Rentre := rV2 <= 0.01;

(* Arrivee des colis : metal, petit, grand, petit, puis on recommence *)
rDepuis := rDepuis + rVitesse * 0.02;
IF xAlimentation AND (rDepuis >= 700.0) THEN
  xPlace := FALSE;
  FOR i := 1 TO 8 DO
    IF (aType[i] = 0) AND NOT xPlace THEN
      xPlace := TRUE;
      aPos[i] := 0.0;
      CASE iSuivant OF
        1: aType[i] := 1;
        3: aType[i] := 2;
      ELSE
        aType[i] := 3;
      END_CASE;
    END_IF;
  END_FOR;
  iSuivant := iSuivant + 1;
  IF iSuivant > 4 THEN iSuivant := 1; END_IF;
  rDepuis := 0.0;
END_IF;

(* Deplacement, capteurs et chute dans les bacs *)
xB1 := xPanneB1;
xHaut := FALSE;
xMetal := FALSE;
FOR i := 1 TO 8 DO
  IF aType[i] > 0 THEN
    aPos[i] := aPos[i] + rVitesse * 0.02;
    IF ABS(aPos[i] - 500.0) <= 100.0 THEN
      xB1 := TRUE;
      IF aType[i] = 1 THEN xMetal := TRUE; END_IF;
      IF aType[i] = 2 THEN xHaut := TRUE; END_IF;
    END_IF;
    IF (rV1 >= 0.5) AND (ABS(aPos[i] - 1500.0) <= 100.0) THEN
      diReel1 := diReel1 + 1;
      IF aType[i] <> 1 THEN diErreurs := diErreurs + 1; END_IF;
      aType[i] := 0;
    ELSIF (rV2 >= 0.5) AND (ABS(aPos[i] - 2200.0) <= 100.0) THEN
      diReel2 := diReel2 + 1;
      IF aType[i] <> 2 THEN diErreurs := diErreurs + 1; END_IF;
      aType[i] := 0;
    ELSIF aPos[i] >= 3000.0 THEN
      diReel3 := diReel3 + 1;
      IF aType[i] <> 3 THEN diErreurs := diErreurs + 1; END_IF;
      aType[i] := 0;
    END_IF;
  END_IF;
END_FOR;

END_FUNCTION_BLOCK
