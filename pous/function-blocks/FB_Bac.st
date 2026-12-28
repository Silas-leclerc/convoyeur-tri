FUNCTION_BLOCK FB_Bac
  VAR_INPUT
    diTotal : DINT;
    iCapacite : INT;
    xVider : BOOL;
  END_VAR
  VAR_OUTPUT
    iContenu : INT;
    xPlein : BOOL;
  END_VAR
  VAR
    diBase : DINT;
  END_VAR

(* Contenu du bac depuis le dernier vidage *)
IF xVider THEN diBase := diTotal; END_IF;
iContenu := DINT_TO_INT(diTotal - diBase);
xPlein := iContenu >= iCapacite;

END_FUNCTION_BLOCK
