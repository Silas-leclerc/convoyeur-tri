PROGRAM main
  VAR
    xMarche : BOOL;
    xArret : BOOL;
    xAU_OK : BOOL := TRUE;
    xAcquit : BOOL;
    xModeManu : BOOL;
    xManuTapis : BOOL;
    xManuV1 : BOOL;
    xManuV2 : BOOL;
    xVideBacs : BOOL;
    iCapacite : INT := 10;
    xPanneV1 : BOOL;
    xPanneCodeur : BOOL;
    xPanneB1 : BOOL;
    iEtape : INT;
    diMetal : DINT;
    diGrand : DINT;
    diPetit : DINT;
    diRejets : DINT;
    xBacPlein : BOOL;
    xVoyantMarche : BOOL;
    xVoyantDefaut : BOOL;
    Sim : FB_Simulation;
    Suivi : FB_Suivi;
    Verin1 : FB_Verin;
    Verin2 : FB_Verin;
    Detection : FB_Detection;
    Securites : FB_Securites;
    Bac1 : FB_Bac;
    Bac2 : FB_Bac;
    Bac3 : FB_Bac;
    Modes : FB_Modes;
    fAcquit : R_TRIG;
    fManuV1 : R_TRIG;
    fManuV2 : R_TRIG;
    tVide : TON;
    xManu : BOOL;
  END_VAR

fAcquit(CLK := xAcquit);
xManu := Modes.iEtape = 4;
fManuV1(CLK := xManuV1 AND xManu);
fManuV2(CLK := xManuV2 AND xManu);

(* 1. Procede simule, a remplacer par les entrees reelles *)
Sim(xMoteur := Modes.xMoteur, xAlimentation := Modes.xAlimentation,
    xCmdV1 := Verin1.xCmd, xCmdV2 := Verin2.xCmd,
    xPanneV1 := xPanneV1, xPanneCodeur := xPanneCodeur, xPanneB1 := xPanneB1);

(* 2. Suivi des colis *)
Suivi(xB1 := Sim.xB1, xHaut := Sim.xHaut, xMetal := Sim.xMetal,
      xCodeur := Sim.xCodeur, xFait1 := Verin1.xFait, xFait2 := Verin2.xFait);

(* 3. Verins : demande du suivi en automatique, du pupitre en manuel *)
Verin1(xDemande := (Suivi.xDemande1 AND NOT xManu) OR fManuV1.Q,
       xAutorise := Modes.xAutorise AND xAU_OK,
       xSorti := Sim.xV1Sorti, xRentre := Sim.xV1Rentre, xAcquit := fAcquit.Q);
Verin2(xDemande := (Suivi.xDemande2 AND NOT xManu) OR fManuV2.Q,
       xAutorise := Modes.xAutorise AND xAU_OK,
       xSorti := Sim.xV2Sorti, xRentre := Sim.xV2Rentre, xAcquit := fAcquit.Q);

(* 4. Bacs : un colis rejete finit dans le bac 3 *)
Bac1(diTotal := Suivi.diBac1, iCapacite := iCapacite, xVider := xVideBacs);
Bac2(diTotal := Suivi.diBac2, iCapacite := iCapacite, xVider := xVideBacs);
Bac3(diTotal := Suivi.diBac3 + Suivi.diRejets, iCapacite := iCapacite, xVider := xVideBacs);
xBacPlein := Bac1.xPlein OR Bac2.xPlein OR Bac3.xPlein;

(* 5. Defauts, securites en ladder, puis modes *)
Detection(xMoteur := Modes.xMoteur, xCodeur := Sim.xCodeur, xB1 := Sim.xB1);
Securites(xAU_OK := xAU_OK, xDefVerin1 := Verin1.xDefaut, xDefVerin2 := Verin2.xDefaut,
          xDefCodeur := Detection.xDefCodeur, xDefBourrage := Detection.xDefBourrage,
          xAcquit := fAcquit.Q);

(* Vide = aucun colis suivi et cellule B1 libre depuis 4 s *)
tVide(IN := (Suivi.iNbColis = 0) AND NOT Sim.xB1 AND (Modes.iEtape = 3), PT := T#4s);
Modes(xMarche := xMarche, xArret := xArret, xModeManu := xModeManu,
      xManuTapis := xManuTapis, xBacPlein := xBacPlein,
      xBloquant := Securites.xBloquant, xVide := tVide.Q);

(* 6. Valeurs a afficher *)
iEtape := Modes.iEtape;
diMetal := Suivi.diBac1;
diGrand := Suivi.diBac2;
diPetit := Suivi.diBac3;
diRejets := Suivi.diRejets;
xVoyantMarche := Modes.xMoteur;
xVoyantDefaut := Securites.xBloquant;

END_PROGRAM
