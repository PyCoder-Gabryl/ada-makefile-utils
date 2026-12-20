--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Specyfikacja pakietu demonstracyjnego @PROJECT@_Example.
--                    Zawiera kontrakt SPARK Pre/Post i prezentację pakietu.
--  ----------------------------------------------------------------------------
--  PATH:             src/example/@PROJECT_LOWER@_example.ads
--  CREATED:          @DATE@
--  ============================================================================

package @PROJECT@_Example is
   pragma SPARK_Mode (On);

   --  Procedura startowa wypisująca metadane projektu oraz strukturę src/.
   procedure Run;

   --  Prezentuje pakiet biblioteczny (używane przez aplikację example/).
   procedure Identify;

   --  Funkcja demonstracyjna z formalnym kontraktem SPARK (testy AUnit).
   function Add_Positive (A, B : in Natural) return Natural
     with
       Pre  => A <= 100_000 and then B <= 100_000,
       Post => Add_Positive'Result = A + B;

end @PROJECT@_Example;
