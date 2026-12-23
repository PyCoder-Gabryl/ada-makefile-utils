--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Szkielet startowy ASFML.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;

package body @PROJECT@_UI is

   procedure Run is
   begin
      Ada.Text_IO.Put_Line ("@PROJECT@ (ASFML GUI)");
      Ada.Text_IO.Put_Line ("Podepnij petle Sf.Graphics.RenderWindow (wymaga systemowego SFML/CSFML).");
   end Run;

end @PROJECT@_UI;
