--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Główny plik projektu biblioteki GNAT (GPRbuild) dla @PROJECT@.
--                    Zarządza kompilacją biblioteki Ada 2022, stylem, SPARK i gprinstall.
--  ----------------------------------------------------------------------------
--  PATH:             @PROJECT_LOWER@.gpr
--  CREATED:          @DATE@
--  ============================================================================

with "ada_toml";

library project @PROJECT@ is

   --  EDUKACJA: Funkcja external pobiera wartość z otoczenia (Alire / -X).
   type Host_OS_Type is ("macos", "windows", "linux", "bsd", "others");
   Host_OS : Host_OS_Type := external ("ALIRE_HOST_OS", "others");

   --  EDUKACJA: Przełącznik trybu (debug: -O0/asercje, release: -O2/-gnatwe).
   type Build_Mode_Type is ("debug", "release", "validation");
   Build_Mode : Build_Mode_Type := external ("BUILD_MODE", "debug");

   --  EDUKACJA: Zmienna scenariusza dla dowodzenia formalnego gnatprove.
   type SPARK_Mode_Type is ("Off", "On");
   SPARK_Mode : SPARK_Mode_Type := external ("SPARK_MODE", "Off");

   type Library_Kind_Type is ("static", "relocatable", "static-pic");
   Library_Type : Library_Kind_Type := external ("LIBRARY_TYPE", "static");

   for Source_Dirs use ("src", "src/**");
   for Object_Dir use "obj/" & Build_Mode;
   for Library_Name use "@PROJECT_LOWER@";
   for Library_Dir use "lib";
   for Library_Kind use Library_Type;

   package Compiler is

      Config_Dir := @PROJECT@'Project_Dir & "data/configs/";

      Adc_Mode_Switches := ();
      case Build_Mode is
         when "debug" | "validation" =>
            Adc_Mode_Switches := ("-gnatec=" & Config_Dir & "debug.adc");
         when "release" =>
            Adc_Mode_Switches := ("-gnatec=" & Config_Dir & "release.adc");
      end case;

      Adc_SPARK_Switches := ();
      case SPARK_Mode is
         when "On" =>
            Adc_SPARK_Switches := ("-gnatec=" & Config_Dir & "spark.adc", "-gnatd.F");
         when others =>
            null;
      end case;

      --  EDUKACJA: Flagi rygoru kompilatora (Ada 2022, UTF-8, pełna walidacja).
      Base_Switches :=
        ("-gnat2022",
         "-gnatec=" & Config_Dir & "@PROJECT_LOWER@.adc",
         "-gnatW8",
         "-gnatf",
         "-gnatU",
         "-gnatwa",
         "-gnatVa",
         "-fstack-check",
         "-fstack-usage",
         "-ffunction-sections",
         "-fdata-sections",
         "-fno-strict-aliasing");

      --  EDUKACJA: Styl 3-spacjowy, brak tabulacji, limit 120 znaków.
      Style_Switches :=
        ("-gnaty3",
         "-gnatya",
         "-gnatyb",
         "-gnatyc",
         "-gnatyh",
         "-gnatyi",
         "-gnatyk",
         "-gnatyl",
         "-gnatym",
         "-gnatyn",
         "-gnatyp",
         "-gnatyr",
         "-gnatys",
         "-gnatyt",
         "-gnatyM120");

      Mode_Switches := ();
      case Build_Mode is
         when "debug" | "validation" =>
            Mode_Switches := ("-g", "-gnata", "-gnato", "-O0");
         when "release" =>
            Mode_Switches := ("-O2", "-gnatwe", "-gnatn");
      end case;

      for Default_Switches ("Ada") use
        Base_Switches & Style_Switches & Mode_Switches & Adc_Mode_Switches & Adc_SPARK_Switches;

   end Compiler;

   --  EDUKACJA: Optymalizacja równoległej kompilacji biblioteki.
   package Builder is
      for Global_Compilation_Switches ("Ada") use
        ("-fno-strict-aliasing", "-gnatwW");
      for Switches ("Ada") use ("-j0", "-k", "-s", "-m", "-gnatQ");
   end Builder;

   --  EDUKACJA: Reguły formatera gnatpp (3 spacje, MixedCase, UTF-8).
   package Pretty_Printer is
      for Switches ("Ada") use
        ("-i3", "-W8", "-M120", "-cl3", "-nD", "-c3",
         "-A1", "-A2", "-A3", "-A4", "-kL", "-aM", "-pM", "-rnb");
   end Pretty_Printer;

   --  EDUKACJA: Konfiguracja dowodzenia SPARK (Z3/CVC5).
   package Prove is
      Prove_Switches :=
        ("--report=all", "-j0", "--prover=z3,cvc5",
         "--counterexamples=on", "--checks-as-errors=on");

      case Build_Mode is
         when "debug" | "validation" =>
            for Proof_Switches ("Ada") use
              Prove_Switches & ("--level=1", "--timeout=15");
         when "release" =>
            for Proof_Switches ("Ada") use
              Prove_Switches & ("--level=2", "--steps=1000");
      end case;
   end Prove;

   package Metrics is
      for Default_Switches ("Ada") use
        ("-v", "-x", "-og", "@PROJECT_LOWER@_metrics.txt",
         "--complexity-all", "--lines-all", "--contract",
         "--post", "--contract-complexity", "--lines-spark");
   end Metrics;

   package Gnattest is
      for Tests_Dir use "tests";
      for Harness_Dir use "tests/harness";
      for Switches use ("--keep-test-dirs", "--skeleton-default=fail");
   end Gnattest;

   package Clean is
      for Switches use ("-p", "-f");
   end Clean;

   package Gnatls is
      for Switches use ("-d");
   end Gnatls;

   --  EDUKACJA: Integracja z Git, dokumentacją i debuggerem (lldb/gdb).
   package Ide is
      for VCS_Kind use "git";
      for Documentation_Dir use "doc";

      case Host_OS is
         when "macos" => for Debugger_Command use "lldb";
         when others  => for Debugger_Command use "gdb";
      end case;

      for Default_Switches ("gnatls") use ("-d");
   end Ide;

   --  Wskazówka ścieżki źródeł dla Ada Language Server (ALS).
   package Language_Server is
      for Runtime_Source_Dir ("Ada") use "src";
   end Language_Server;

   package Install is
      for Artifacts (".") use ("data");
      for Install_Name use "@PROJECT_LOWER@";
      for Doc_Subdir use "doc";

      case Host_OS is
         when "windows" => for Lib_Subdir use "bin";
         when others    => for Lib_Subdir use "lib";
      end case;

      for Sources_Subdir use "include/@PROJECT_LOWER@";
      for Ali_Subdir use "lib/@PROJECT_LOWER@/ali";
      for Project_Subdir use "share/gpr";
      for Manifest use "@PROJECT_LOWER@_install_manifest.xml";
      for Active use "True";
      for Side_Builds use "False";
   end Install;

end @PROJECT@;
