--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Implementacja ekranu TUI z AnsiAda.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Characters.Latin_1;
with Ada.Text_IO;
with AnsiAda;

package body @PROJECT@_UI is

   ESC          : constant Character := Ada.Characters.Latin_1.ESC;
   Clear_Screen : constant String := ESC & "[2J" & ESC & "[H";
   Hide_Cursor  : constant String := ESC & "[?25l";
   Show_Cursor  : constant String := ESC & "[?25h";

   procedure Draw_Screen;
   procedure Cleanup_Terminal;

   procedure Draw_Screen is
      Border : constant String := AnsiAda.Color_Wrap
        (Text       => "+----------------------------------+",
         Foreground => AnsiAda.Foreground (AnsiAda.Light_Cyan));
      Header : constant String := AnsiAda.Color_Wrap
        (Text       => "|   @PROJECT@ (TUI + AnsiAda)      |",
         Foreground => AnsiAda.Foreground (AnsiAda.Light_Cyan));
      Status : constant String := AnsiAda.Color_Wrap
        (Text       => "Tryb TUI (AnsiAda).",
         Foreground => AnsiAda.Foreground (AnsiAda.Green));
   begin
      Ada.Text_IO.Put (Clear_Screen);
      Ada.Text_IO.Put_Line (Border);
      Ada.Text_IO.Put_Line (Header);
      Ada.Text_IO.Put_Line (Border);
      Ada.Text_IO.New_Line;
      Ada.Text_IO.Put_Line (Status);
      Ada.Text_IO.Put ("Nacisnij 'q', aby wyjsc: ");
      Ada.Text_IO.Flush;
   end Draw_Screen;

   procedure Cleanup_Terminal is
   begin
      Ada.Text_IO.Put (Show_Cursor & AnsiAda.Reset);
      Ada.Text_IO.New_Line;
      Ada.Text_IO.Flush;
   end Cleanup_Terminal;

   procedure Run is
      Key  : Character := ' ';
      Done : Boolean := False;
   begin
      Ada.Text_IO.Put (Hide_Cursor);
      while not Done loop
         Draw_Screen;
         if Ada.Text_IO.End_Of_File then
            Done := True;
         else
            Ada.Text_IO.Get_Immediate (Key);
            if Key = 'q' or else Key = 'Q' then
               Done := True;
            end if;
         end if;
      end loop;
      Cleanup_Terminal;
   exception
      when others =>
         Cleanup_Terminal;
         raise;
   end Run;

end @PROJECT@_UI;
