--  ============================================================================
--  PROJECT:          @PROJECT@ Configuration Pragmas
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Bazowe pragmy kompilatora GNAT dla projektu @PROJECT@.
--                    Ładowany zawsze (we wszystkich trybach kompilacji).
--                    Wymusza sprawdzanie asercji, blokuje przestarzałe funkcje,
--                    zabezpiecza elaborację oraz eliminuje błędy arytmetyki.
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
