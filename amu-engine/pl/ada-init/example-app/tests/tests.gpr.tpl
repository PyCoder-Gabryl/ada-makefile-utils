--  ============================================================================
--  PROJECT:          @PROJECT@ Tests
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Projekt GNAT dla testów jednostkowych AUnit projektu @PROJECT@.
--                    Kompiluje i uruchamia niezależną uprząż testową test_runner.
--  ----------------------------------------------------------------------------
--  PATH:             tests/tests.gpr
--  CREATED:          @DATE@
--  ============================================================================

with "aunit";
with "@PROJECT_LOWER@";
with "ada_toml";

project Tests is

   type Build_Mode_Type is ("debug", "release", "validation", "sanitized");
   Build_Mode : Build_Mode_Type := external ("BUILD_MODE", "debug");

   for Source_Dirs use ("../src", "../src/**", ".");
   for Object_Dir use "obj";
   for Exec_Dir use "bin";
   for Main use ("test_runner.adb");

   package Compiler is
      Sanitizer_Switches := ();
      case Build_Mode is
         when "sanitized" =>
            Sanitizer_Switches := ("-O1", "-fno-omit-frame-pointer", "-fsanitize=address", "-fsanitize=undefined");
         when others =>
            null;
      end case;

      for Default_Switches ("Ada") use
        ("-gnat2022",
         "-gnatec=" & Tests'Project_Dir & "../data/configs/@PROJECT_LOWER@_example.adc",
         "-gnatW8",
         "-g",
         "-gnata",
         "-gnatwa",
         "-gnatwe") & Sanitizer_Switches;
   end Compiler;

   package Linker is
      case Build_Mode is
         when "sanitized" =>
            for Switches ("Ada") use ("-fsanitize=address", "-fsanitize=undefined");
         when others =>
            null;
      end case;
   end Linker;

   package Builder is
      for Executable ("test_runner.adb") use "test_runner";
      for Switches ("Ada") use ("-j0", "-s");
   end Builder;

   package Pretty_Printer is
      for Switches ("Ada") use
        ("-i3", "-W8", "-M120", "-cl3", "-nD", "-c3",
         "-A1", "-A2", "-A3", "-A4", "-kL", "-aM", "-pM", "-rnb");
   end Pretty_Printer;

end Tests;
