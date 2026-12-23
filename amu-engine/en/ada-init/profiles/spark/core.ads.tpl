--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Pure SPARK domain package (zero I/O, Pre/Post contracts, AoRTE).
--  ----------------------------------------------------------------------------
--  PATH:             src/core/@PROJECT_LOWER@_core.ads
--  CREATED:          @DATE@
--  ============================================================================

package @PROJECT@_Core is
   pragma SPARK_Mode (On);

   subtype Safe_Count is Natural range 0 .. 1_000_000;

   function Add_Safe (Left, Right : Safe_Count) return Safe_Count with
      Pre  => Left <= Safe_Count'Last - Right,
      Post => Add_Safe'Result = Left + Right;

   function Clamp (Value, Low, High : Integer) return Integer with
      Pre  => Low <= High,
      Post => Clamp'Result in Low .. High;

end @PROJECT@_Core;
