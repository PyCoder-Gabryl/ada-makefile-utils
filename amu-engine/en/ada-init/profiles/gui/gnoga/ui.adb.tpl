--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      GUI application powered by Gnoga (lib_gnoga.gpr).
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with Gnoga.Application.Singleton;
with Gnoga.Gui.View.Console;
with Gnoga.Gui.Window;

package body @PROJECT@_UI is

   procedure Run is
      Main_Window : Gnoga.Gui.Window.Window_Type;
      Main_View   : Gnoga.Gui.View.Console.Console_View_Type;
   begin
      Gnoga.Application.Title ("@PROJECT@");
      Gnoga.Application.Singleton.Initialize (Main_Window => Main_Window);
      Main_View.Create (Main_Window);
      Main_View.Put_Line ("@PROJECT@ (Gnoga GUI)");
      Gnoga.Application.Singleton.Message_Loop;
   end Run;

end @PROJECT@_UI;
