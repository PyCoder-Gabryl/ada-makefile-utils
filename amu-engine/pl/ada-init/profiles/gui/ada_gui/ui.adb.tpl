--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Aplikacja GUI oparta na Ada_GUI (wewnętrzna Gnoga, bez C).
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada_GUI;

package body @PROJECT@_UI is

   procedure Run is
      Event : Ada_GUI.Next_Result_Info;
      use type Ada_GUI.Event_Kind_ID;
   begin
      Ada_GUI.Set_Up (Title => "@PROJECT@");
      loop
         Event := Ada_GUI.Next_Event;
         exit when not Event.Timed_Out and then Event.Event.Kind = Ada_GUI.Window_Closed;
      end loop;
      Ada_GUI.End_GUI;
   end Run;

end @PROJECT@_UI;
