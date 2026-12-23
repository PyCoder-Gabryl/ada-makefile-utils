--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Zero-dependency GUI scaffold.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;

package body @PROJECT@_UI is

   procedure Run is
   begin
      Ada.Text_IO.Put_Line ("@PROJECT@ (GUI - no external library)");
      Ada.Text_IO.Put_Line ("Add a GUI library later via: make vendor-add (e.g. LIB=ada_gui, LIB=sdlada).");
   end Run;

end @PROJECT@_UI;
