--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Implementacja ekranu TUI z AnsiAda i Termicap.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Characters.Latin_1;
with Ada.Text_IO;
with AnsiAda;
with Termicap.Capabilities;
with Termicap.Color;

package body @PROJECT@_UI is
   use type Termicap.Color.Color_Level;

   ESC          : constant Character := Ada.Characters.Latin_1.ESC;
   Clear_Screen : constant String := ESC & "[2J" & ESC & "[H";
   Hide_Cursor  : constant String := ESC & "[?25l";
   Show_Cursor  : constant String := ESC & "[?25h";

   procedure Draw_Screen (Use_Color : Boolean; Color_Info : String);
   procedure Cleanup_Terminal (Use_Color : Boolean);

   procedure Draw_Screen (Use_Color : Boolean; Color_Info : String) is
      Border : constant String := "+--------------------------------------+";
      Header : constant String := "|   @PROJECT@ (AnsiAda + Termicap)     |";
   begin
      if Use_Color then
         Ada.Text_IO.Put (Clear_Screen);
         Ada.Text_IO.Put_Line
           (AnsiAda.Color_Wrap (Border, Foreground => AnsiAda.Foreground (AnsiAda.Light_Cyan)));
         Ada.Text_IO.Put_Line
           (AnsiAda.Color_Wrap (Header, Foreground => AnsiAda.Foreground (AnsiAda.Light_Cyan)));
         Ada.Text_IO.Put_Line
           (AnsiAda.Color_Wrap (Border, Foreground => AnsiAda.Foreground (AnsiAda.Light_Cyan)));
         Ada.Text_IO.New_Line;
         Ada.Text_IO.Put_Line
           (AnsiAda.Color_Wrap (Color_Info, Foreground => AnsiAda.Foreground (AnsiAda.Green)));
      else
         Ada.Text_IO.Put_Line (Border);
         Ada.Text_IO.Put_Line (Header);
         Ada.Text_IO.Put_Line (Border);
         Ada.Text_IO.Put_Line (Color_Info);
      end if;
      Ada.Text_IO.Put ("Nacisnij 'q', aby wyjsc: ");
      Ada.Text_IO.Flush;
   end Draw_Screen;

   procedure Cleanup_Terminal (Use_Color : Boolean) is
   begin
      if Use_Color then
         Ada.Text_IO.Put (Show_Cursor & AnsiAda.Reset);
      else
         Ada.Text_IO.Put (Show_Cursor);
      end if;
      Ada.Text_IO.New_Line;
      Ada.Text_IO.Flush;
   end Cleanup_Terminal;

   procedure Run is
      Caps      : constant Termicap.Capabilities.Terminal_Capabilities :=
        Termicap.Capabilities.Get;
      Use_Color : constant Boolean :=
        Caps.TTY_Stdout and then Caps.Color >= Termicap.Color.Basic_16;
      Info      : constant String :=
        "Poziom kolorow: " & Termicap.Color.Color_Level'Image (Caps.Color);
      Key       : Character := ' ';
      Done      : Boolean := False;
   begin
      if Use_Color then
         Ada.Text_IO.Put (Hide_Cursor);
      end if;
      while not Done loop
         Draw_Screen (Use_Color, Info);
         if Ada.Text_IO.End_Of_File then
            Done := True;
         else
            Ada.Text_IO.Get_Immediate (Key);
            if Key = 'q' or else Key = 'Q' then
               Done := True;
            end if;
         end if;
      end loop;
      Cleanup_Terminal (Use_Color);
   exception
      when others =>
         Cleanup_Terminal (Use_Color);
         raise;
   end Run;

end @PROJECT@_UI;
