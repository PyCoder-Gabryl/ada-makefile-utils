--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Pragmy diagnostyczne dla trybów "debug" oraz "validation".
--                    Inicjalizacja skalarów oraz włączenie instrukcji pragma Debug.
--  ----------------------------------------------------------------------------
--  PATH:             data/configs/debug.adc
--  CREATED:          @DATE@
--  ============================================================================

--  Inicjalizacja zmiennych skalarnych wartościami sygnalizującymi błąd odczytu.
pragma Initialize_Scalars;

--  Włączenie wykonywania pragm Debug (...) w kodzie deweloperskim.
pragma Debug_Policy (Check);
