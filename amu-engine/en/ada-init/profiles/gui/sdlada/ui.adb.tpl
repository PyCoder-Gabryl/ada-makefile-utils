--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      2D windowed application powered by SDLAda (requires sdl2).
--  ----------------------------------------------------------------------------
--  PATH:             src/ui/@PROJECT_LOWER@_ui.adb
--  CREATED:          @DATE@
--  ============================================================================

with SDL;
with SDL.Events.Events;
with SDL.Video.Renderers;
with SDL.Video.Renderers.Makers;
with SDL.Video.Windows;
with SDL.Video.Windows.Makers;

package body @PROJECT@_UI is

   procedure Run is
      use type SDL.Events.Event_Types;

      Window   : SDL.Video.Windows.Window;
      Renderer : SDL.Video.Renderers.Renderer;
      Event    : SDL.Events.Events.Events;
      Running  : Boolean := True;
   begin
      if not SDL.Initialise (Flags => SDL.Enable_Screen) then
         return;
      end if;

      SDL.Video.Windows.Makers.Create
        (Win      => Window,
         Title    => "@PROJECT@",
         Position => SDL.Natural_Coordinates'(X => 100, Y => 100),
         Size     => SDL.Positive_Sizes'(800, 600));
      SDL.Video.Renderers.Makers.Create (Renderer, Window);

      while Running loop
         while SDL.Events.Events.Poll (Event) loop
            if Event.Common.Event_Type = SDL.Events.Quit then
               Running := False;
            end if;
         end loop;
         SDL.Video.Renderers.Clear (Renderer);
         SDL.Video.Renderers.Present (Renderer);
         delay 0.016;
      end loop;

      SDL.Finalise;
   end Run;

end @PROJECT@_UI;
