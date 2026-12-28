with Ada.Real_Time;
with Ada.Text_IO;

procedure Bench_Runner is
   use Ada.Real_Time;

   Iterations : constant Positive := 100_000;
   T0, T1     : Time;
   Elapsed_S  : Duration;
   Ns_Per_Op  : Long_Float;
   Acc        : Long_Integer := 0;
   pragma Volatile (Acc);
begin
   T0 := Clock;
   for I in 1 .. Iterations loop
      Acc := Acc + Long_Integer (I mod 97);
   end loop;
   T1 := Clock;

   Elapsed_S := To_Duration (T1 - T0);
   Ns_Per_Op := (Long_Float (Elapsed_S) * 1.0E9) / Long_Float (Iterations);

   Ada.Text_IO.Put_Line ("=== AMU Microbenchmark (@PROJECT@) ===");
   Ada.Text_IO.Put_Line ("Iterations :" & Positive'Image (Iterations));
   Ada.Text_IO.Put_Line ("Elapsed (s):" & Duration'Image (Elapsed_S));
   Ada.Text_IO.Put_Line ("ns/op      :" & Long_Float'Image (Ns_Per_Op));
   Ada.Text_IO.Put_Line ("Checksum   :" & Long_Integer'Image (Acc));
end Bench_Runner;
