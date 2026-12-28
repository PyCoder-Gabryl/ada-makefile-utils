with "../@PROJECT_LOWER@";

project Bench is

   for Source_Dirs use ("src");
   for Object_Dir use "obj";
   for Exec_Dir use "bin";
   for Main use ("bench_runner.adb");

   package Compiler is
      for Default_Switches ("Ada") use
        ("-gnat2022", "-O2", "-gnatn", "-gnatW8", "-gnatwa", "-gnatwe",
         "-gnaty3", "-gnatyb", "-gnatyc", "-gnatyh", "-gnatyk", "-gnatyl",
         "-gnatym", "-gnatyn", "-gnatyp", "-gnatyr", "-gnatyt", "-gnatyM120");
   end Compiler;

   package Builder is
      for Executable ("bench_runner.adb") use "bench_runner";
      for Switches ("Ada") use ("-j0", "-s");
   end Builder;

end Bench;
