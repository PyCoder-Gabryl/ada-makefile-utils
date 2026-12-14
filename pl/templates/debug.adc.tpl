--  ============================================================================
--  PROJECT:          @PROJECT@ Debug Configuration Pragmas
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Pragmy diagnostyczne dla trybów "debug" oraz "validation".
--                    Wymusza deterministyczną inicjalizację skalarów oraz
--                    włącza pragmy Debug w kodzie źródłowym.
--  ----------------------------------------------------------------------------
--  PATH:             data/configs/debug.adc
--  CREATED:          @DATE@
--  ============================================================================

--  Inicjalizacja zmiennych skalarnych wartościami sygnalizującymi błąd odczytu.
pragma Initialize_Scalars;

--  Włączenie wykonywania pragm Debug (...) w kodzie deweloperskim.
pragma Debug_Policy (Check);
