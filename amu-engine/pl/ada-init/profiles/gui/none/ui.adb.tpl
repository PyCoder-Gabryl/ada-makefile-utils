--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Szkielet GUI bez zewnetrznych bibliotek.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;

package body @PROJECT@_UI is

   procedure Run is
   begin
      Ada.Text_IO.Put_Line ("@PROJECT@ (GUI - brak zewnetrznej biblioteki)");
      Ada.Text_IO.Put_Line ("Dodaj silnik GUI pozniej: make vendor-add (np. LIB=ada_gui, LIB=sdlada).");
   end Run;

end @PROJECT@_UI;
