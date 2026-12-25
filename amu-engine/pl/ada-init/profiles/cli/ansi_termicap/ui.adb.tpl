--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Implementacja kolorowego wyjścia CLI świadomego TTY.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;
with AnsiAda;
with Termicap.Capabilities;
with Termicap.Color;

package body @PROJECT@_UI is
   use type Termicap.Color.Color_Level;

   procedure Run is
      Caps      : constant Termicap.Capabilities.Terminal_Capabilities :=
        Termicap.Capabilities.Get;
      Use_Color : constant Boolean :=
        Caps.TTY_Stdout and then Caps.Color >= Termicap.Color.Basic_16;
      Title     : constant String := "@PROJECT@ (CLI + AnsiAda + Termicap)";
      Status    : constant String :=
        "Poziom kolorow: " & Termicap.Color.Color_Level'Image (Caps.Color);
   begin
      if Use_Color then
         Ada.Text_IO.Put_Line
           (AnsiAda.Color_Wrap (Title, Foreground => AnsiAda.Foreground (AnsiAda.Light_Cyan)));
         Ada.Text_IO.Put_Line
           (AnsiAda.Color_Wrap (Status, Foreground => AnsiAda.Foreground (AnsiAda.Green)));
      else
         Ada.Text_IO.Put_Line (Title);
         Ada.Text_IO.Put_Line (Status);
      end if;
   end Run;

end @PROJECT@_UI;
