--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      CLI output implementation using AnsiAda.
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
        (Text       => "CLI project ready (AnsiAda colors active).",
         Foreground => AnsiAda.Foreground (AnsiAda.Green));
   begin
      Ada.Text_IO.Put_Line (Title);
      Ada.Text_IO.Put_Line (Info);
   end Run;

end @PROJECT@_UI;
