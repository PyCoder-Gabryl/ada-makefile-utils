--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Szkielet startowy AICWL.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;

package body @PROJECT@_UI is

   procedure Run is
   begin
      Ada.Text_IO.Put_Line ("@PROJECT@ (AICWL GUI)");
      Ada.Text_IO.Put_Line ("Podepnij widgety AICWL/GtkAda (wymaga gtk+-3.0 / GtkAda).");
   end Run;

end @PROJECT@_UI;
