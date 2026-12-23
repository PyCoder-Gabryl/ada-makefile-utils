--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Implementacja diagnostyki terminala z uzyciem Termicap.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;
with Termicap.Capabilities;
with Termicap.Color;

package body @PROJECT@_UI is

   procedure Run is
      Caps : constant Termicap.Capabilities.Terminal_Capabilities :=
        Termicap.Capabilities.Get;
   begin
      Ada.Text_IO.Put_Line ("@PROJECT@ (CLI + Termicap)");
      Ada.Text_IO.Put_Line ("TTY stdout: " & Boolean'Image (Caps.TTY_Stdout));
      Ada.Text_IO.Put_Line ("Poziom kolorow: " & Termicap.Color.Color_Level'Image (Caps.Color));
   end Run;

end @PROJECT@_UI;
