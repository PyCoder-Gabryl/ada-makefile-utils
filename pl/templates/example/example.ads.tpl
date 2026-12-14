--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ============================================================================
--  DESCRIPTION:      Przykładowy moduł startowy dla projektu @PROJECT@.
--                    Demonstruje poprawną strukturę pakietu Ada 2022 ze SPARK
--                    oraz kontraktem weryfikowanym przez gnatprove.
--  ============================================================================
--  PATH:             src/example/@PROJECT_LOWER@_example.ads
--  CREATED:          @DATE@
--  ============================================================================

package @PROJECT@_Example is
   pragma SPARK_Mode (On);

   --  Procedura startowa wypisująca metadane projektu oraz strukturę src/.
   procedure Run;

   --  Funkcja demonstracyjna z formalnym kontraktem SPARK (weryfikowana w teście AUnit).
   function Add_Positive (A, B : in Natural) return Natural
     with
       Pre  => A <= 100_000 and then B <= 100_000,
       Post => Add_Positive'Result = A + B;

end @PROJECT@_Example;
