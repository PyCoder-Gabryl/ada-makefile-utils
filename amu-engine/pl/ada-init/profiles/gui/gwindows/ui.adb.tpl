--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Szkielet startowy GWindows.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;

package body @PROJECT@_UI is

   procedure Run is
   begin
      Ada.Text_IO.Put_Line ("@PROJECT@ (GWindows GUI)");
      Ada.Text_IO.Put_Line ("Uzyj pakietow GWindows na systemie Windows (indeks Alire).");
   end Run;

end @PROJECT@_UI;
