--  ============================================================================
--  PROJECT:          @PROJECT@_Example
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Implementacja wywołania biblioteki z example/.
--  ----------------------------------------------------------------------------
--  PATH:             example/src/app/example_app.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;
with @PROJECT@_Example;

package body Example_App is

   procedure Run
     with SPARK_Mode => Off
   is
      Sum : constant Natural := @PROJECT@_Example.Add_Positive (2, 3);
   begin
      Ada.Text_IO.New_Line;
      Ada.Text_IO.Put_Line ("[EXAMPLE]  Jestem programem uzywajacym biblioteki: @PROJECT@");
      @PROJECT@_Example.Identify;
      Ada.Text_IO.New_Line;
      Ada.Text_IO.Put_Line ("Wynik Add_Positive (2, 3) z biblioteki:" & Natural'Image (Sum));
   end Run;

end Example_App;
