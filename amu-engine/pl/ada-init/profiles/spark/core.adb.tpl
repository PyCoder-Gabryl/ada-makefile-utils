--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          @LICENSE@
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Implementacja czystej domeny SPARK dla @PROJECT@.
--  ----------------------------------------------------------------------------
--  PATH:             src/core/@PROJECT_LOWER@_core.adb
--  CREATED:          @DATE@
--  ============================================================================

package body @PROJECT@_Core is
   pragma SPARK_Mode (On);

   function Add_Safe (Left, Right : Safe_Count) return Safe_Count is
   begin
      return Left + Right;
   end Add_Safe;

   function Clamp (Value, Low, High : Integer) return Integer is
   begin
      if Value < Low then
         return Low;
      elsif Value > High then
         return High;
      else
         return Value;
      end if;
   end Clamp;

end @PROJECT@_Core;
