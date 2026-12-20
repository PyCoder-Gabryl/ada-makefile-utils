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
