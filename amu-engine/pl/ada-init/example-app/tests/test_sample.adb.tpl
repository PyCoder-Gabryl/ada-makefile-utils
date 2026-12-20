--  ============================================================================
--  PROJECT:          @PROJECT@_Example
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Implementacja testu integracyjnego example/.
--  ----------------------------------------------------------------------------
--  PATH:             example/tests/test_sample.adb
--  CREATED:          @DATE@
--  ============================================================================

with AUnit.Assertions;
with @PROJECT@_Example;

package body Test_Sample is

   procedure Test_Sanity (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
   begin
      AUnit.Assertions.Assert (@PROJECT@_Example.Add_Positive (2, 3) = 5, "Weryfikacja wywolania funkcji biblioteki z example/");
   end Test_Sanity;

   procedure Register_Tests (T : in out Test_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine (T, Test_Sanity'Access, "Weryfikacja wywolania funkcji biblioteki z example/");
   end Register_Tests;

   function Name (T : Test_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("@PROJECT@_Example.Integration");
   end Name;

end Test_Sample;
