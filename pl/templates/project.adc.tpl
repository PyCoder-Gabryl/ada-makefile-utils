--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Bazowe pragmy kompilatora GNAT dla projektu @PROJECT@.
--                    Ładowane zawsze (asercje, brak przestarzałych funkcji, Overflow).
--  ----------------------------------------------------------------------------
--  PATH:             data/configs/@PROJECT_LOWER@.adc
--  CREATED:          @DATE@
--  ============================================================================

--  Wymuszenie sprawdzania asercji i kontraktów Pre/Post we wszystkich trybach.
pragma Assertion_Policy (Check);

--  Blokada przestarzałych funkcji języka Ada.
pragma Restrictions (No_Obsolescent_Features);

--  Wymuszenie bezpiecznej inicjalizacji (elaboracji) kodu.
pragma Restrictions (No_Entry_Calls_In_Elaboration_Code);

--  Precyzyjne obliczanie operacji pośrednich (zapobiega fałszywym przepełnieniom).
pragma Overflow_Mode (General => Minimized, Assertions => Eliminated);
