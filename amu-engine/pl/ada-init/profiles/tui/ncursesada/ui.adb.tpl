--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Implementacja ekranu TUI w Ncursesada.
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Terminal_Interface.Curses;

package body @PROJECT@_UI is
   package Curses renames Terminal_Interface.Curses;
   use type Curses.Key_Code;

   procedure Run is
      Key : Curses.Key_Code;
   begin
      Curses.Init_Screen;
      Curses.Set_Cbreak_Mode (True);
      Curses.Set_Echo_Mode (False);
      Curses.Set_KeyPad_Mode (Curses.Standard_Window, True);
      Curses.Clear;
      Curses.Box;
      Curses.Move_Cursor (Line => 1, Column => 2);
      Curses.Add (Str => "@PROJECT@ (Ncursesada TUI)");
      Curses.Move_Cursor (Line => 3, Column => 2);
      Curses.Add (Str => "Nacisnij 'q', aby wyjsc...");
      Curses.Refresh;
      loop
         Key := Curses.Get_Keystroke;
         exit when Key = Character'Pos ('q') or else Key = Character'Pos ('Q');
      end loop;
      Curses.End_Windows;
   exception
      when others =>
         Curses.End_Windows;
         raise;
   end Run;

end @PROJECT@_UI;
