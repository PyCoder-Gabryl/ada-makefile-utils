--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      GUI application powered by Ada_GUI (internal Gnoga, no C deps).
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
