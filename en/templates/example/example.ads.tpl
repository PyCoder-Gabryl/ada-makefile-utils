--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ============================================================================
--  DESCRIPTION:      Starter module for @PROJECT@.
--                    Demonstrates Ada 2022 package with SPARK mode enabled
--                    and formal contract verified by gnatprove.
--  ============================================================================
--  PATH:             src/example/@PROJECT_LOWER@_example.ads
--  CREATED:          @DATE@
--  ============================================================================

package @PROJECT@_Example is
   pragma SPARK_Mode (On);

   --  Starter procedure printing project metadata and src/ structure.
   procedure Run;

   --  Sample function with formal contract (verified in AUnit sanity test).
   function Add_Positive (A, B : in Natural) return Natural
     with
       Pre  => A <= 100_000 and then B <= 100_000,
       Post => Add_Positive'Result = A + B;

end @PROJECT@_Example;
