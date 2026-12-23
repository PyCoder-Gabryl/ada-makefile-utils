--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Starter scaffold for AICWL.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;

package body @PROJECT@_UI is

   procedure Run is
   begin
      Ada.Text_IO.Put_Line ("@PROJECT@ (AICWL GUI)");
      Ada.Text_IO.Put_Line ("Wire your AICWL/GtkAda widgets (requires gtk+-3.0 / GtkAda).");
   end Run;

end @PROJECT@_UI;
