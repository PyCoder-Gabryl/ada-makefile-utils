with Ada.Text_IO;
with @PROJECT@_Example;

package body Example_App is

   procedure Run
     with SPARK_Mode => Off
   is
      Sum : constant Natural := @PROJECT@_Example.Add_Positive (2, 3);
   begin
      Ada.Text_IO.New_Line;
      Ada.Text_IO.Put_Line ("[EXAMPLE]  I am a program using library: @PROJECT@");
      @PROJECT@_Example.Identify;
      Ada.Text_IO.New_Line;
      Ada.Text_IO.Put_Line ("Add_Positive (2, 3) result from library:" & Natural'Image (Sum));
   end Run;

end Example_App;
