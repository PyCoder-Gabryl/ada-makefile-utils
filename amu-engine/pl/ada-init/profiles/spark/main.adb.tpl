--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Punkt wejścia projektu SPARK (zero I/O, weryfikacja AoRTE).
--  ----------------------------------------------------------------------------
--  PATH:             src/@MAIN_FILE@
--  CREATED:          @DATE@
--  ============================================================================

with @PROJECT@_Core;

procedure @MAIN_PROCEDURE@ is
   pragma SPARK_Mode (On);

   Sum     : constant @PROJECT@_Core.Safe_Count :=
      @PROJECT@_Core.Add_Safe (20, 22);
   Clamped : constant Integer := @PROJECT@_Core.Clamp (Sum, 0, 100);
begin
   pragma Assert (Clamped = 42);
end @MAIN_PROCEDURE@;
