--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Specification of @PROJECT@_Example starter package.
--                    Zawiera kontrakt SPARK Pre/Post i prezentację pakietu.
--  ----------------------------------------------------------------------------
--  PATH:             src/example/@PROJECT_LOWER@_example.ads
--  CREATED:          @DATE@
--  ============================================================================

package @PROJECT@_Example is
   pragma SPARK_Mode (On);

   --  Starter procedure printing project metadata and src/ structure.
   procedure Run;

   --  Identifies the library package (called by example/ demo app).
   procedure Identify;

   --  Sample function with formal SPARK contract (AUnit tests).
   function Add_Positive (A, B : in Natural) return Natural
     with
       Pre  => A <= 100_000 and then B <= 100_000,
       Post => Add_Positive'Result = A + B;

end @PROJECT@_Example;
