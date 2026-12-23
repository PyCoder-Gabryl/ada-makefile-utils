--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Implementacja wyjscia CLI z uzyciem AnsiAda.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;
with AnsiAda;

package body @PROJECT@_UI is

   procedure Run is
      Title : constant String := AnsiAda.Color_Wrap
        (Text       => "@PROJECT@ (CLI + AnsiAda)",
         Foreground => AnsiAda.Foreground (AnsiAda.Light_Cyan));
      Info  : constant String := AnsiAda.Color_Wrap
        (Text       => "Projekt CLI gotowy (kolory AnsiAda aktywne).",
         Foreground => AnsiAda.Foreground (AnsiAda.Green));
   begin
      Ada.Text_IO.Put_Line (Title);
      Ada.Text_IO.Put_Line (Info);
   end Run;

end @PROJECT@_UI;
