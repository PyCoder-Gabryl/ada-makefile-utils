--  ============================================================================
--  PROJECT:          @PROJECT@ Tests
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Sample AUnit test case body for @PROJECT@.
--                    Contains a default sanity-check assertion verifying the test harness.
--  ----------------------------------------------------------------------------
--  PATH:             tests/test_sample.adb
--  CREATED:          @DATE@
--  ============================================================================

with AUnit.Assertions;

package body Test_Sample is

   procedure Test_Sanity (T : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (T);
   begin
      AUnit.Assertions.Assert (True, "Verify AUnit test harness works");
   end Test_Sanity;

   procedure Register_Tests (T : in out Test_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Test_Sanity'Access, "Starter environment sanity check");
   end Register_Tests;

   function Name (T : Test_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("@PROJECT@.Sanity_Check");
   end Name;

end Test_Sample;
