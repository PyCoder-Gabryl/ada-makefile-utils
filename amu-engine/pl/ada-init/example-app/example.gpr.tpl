--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Główny plik projektu GNAT (GPRbuild) dla @PROJECT@.
--                    Zarządza kompilacją Ada 2022, stylem (3 spacje), SPARK i OS.
--  ----------------------------------------------------------------------------
--  PATH:             example/@PROJECT_LOWER@_example.gpr
--  CREATED:          @DATE@
--  ============================================================================

with "@PROJECT_LOWER@";
with "ada_toml";

project @PROJECT@_Example is

   --  =========================================================================
   --  ZMIENNE ŚRODOWISKOWE I TRYBY BUDOWANIA
   --  =========================================================================

   --  EDUKACJA: Funkcja external pobiera wartość z otoczenia (Alire / -X).
   type Host_OS_Type is ("macos", "windows", "linux", "bsd", "others");
   Host_OS : Host_OS_Type := external ("ALIRE_HOST_OS", "others");

   --  EDUKACJA: Przełącznik trybu (debug: -O0/asercje, release: -O2/-gnatwe).
   type Build_Mode_Type is ("debug", "release", "validation");
   Build_Mode : Build_Mode_Type := external ("BUILD_MODE", "debug");

   --  EDUKACJA: Zmienna scenariusza dla dowodzenia formalnego gnatprove.
   type SPARK_Mode_Type is ("Off", "On");
   SPARK_Mode : SPARK_Mode_Type := external ("SPARK_MODE", "Off");

   Src_Dirs := ("src", "src/**");

   for Source_Dirs use Src_Dirs;
   for Object_Dir use "obj/" & Build_Mode;
   for Exec_Dir use "bin";
   for Main use ("main.adb");

   --  =========================================================================
   --  PAKIET COMPILER (Rygor techniczny i standard stylu)
   --  =========================================================================

   package Compiler is

      Config_Dir := @PROJECT@_Example'Project_Dir & "data/configs/";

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
         "-gnatec=" & Config_Dir & "@PROJECT_LOWER@_example.adc",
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
            Mode_Switches :=
              ("-g",
               "-gnata",
               "-gnato",
               "-O0");
         when "release" =>
            Mode_Switches :=
              ("-O2",
               "-gnatwe",
               "-gnatn");
      end case;

      for Default_Switches ("Ada") use
        Base_Switches &
        Style_Switches &
        Mode_Switches &
        Adc_Mode_Switches &
        Adc_SPARK_Switches;

   end Compiler;

   --  =========================================================================
   --  PAKIET BUILDER (Wydajność budowania)
   --  =========================================================================

   package Builder is
      for Global_Compilation_Switches ("Ada") use
        ("-fno-strict-aliasing", "-gnatwW");
      for Executable ("main.adb") use "@PROJECT_LOWER@_example";
      for Switches ("Ada") use ("-j0", "-k", "-s", "-m", "-gnatQ");

      case Host_OS is
         when "windows" => for Executable_Suffix use ".exe";
         when others    => for Executable_Suffix use "";
      end case;
   end Builder;

   --  =========================================================================
   --  PAKIET BINDER (Inicjalizacja i traceback)
   --  =========================================================================

   package Binder is
      for Switches ("Ada") use ("-Es");
   end Binder;

   --  =========================================================================
   --  PAKIET LINKER (Konsolidacja i optymalizacja binarki)
   --  =========================================================================

   package Linker is
      --  EDUKACJA: Opcja generowania mapy pamięci przy --create-map-file.
      case Host_OS is
         when "macos" =>
            for Map_File_Option use "-Wl,-map,@PROJECT_LOWER@_example.map";
            for Switches ("Ada") use (
               "-g",
               "-Wl,-dead_strip",
               "-lm",
               "-lpthread"
            );
         when "linux" | "windows" =>
            for Map_File_Option use "-Wl,-Map=@PROJECT_LOWER@_example.map";
            for Switches ("Ada") use (
               "-Wl,--gc-sections",
               "-Wl,--as-needed",
               "-lm"
            );
         when others =>
            for Switches ("Ada") use (
               "-L/usr/local/lib",
               "-lm"
            );
      end case;
   end Linker;

   --  =========================================================================
   --  PAKIET PRETTY PRINTER (Formatowanie kodu gnatpp)
   --  =========================================================================

   package Pretty_Printer is
      for Switches ("Ada") use (
         "-i3",
         "-W8",
         "-M120",
         "-cl3",
         "-nD",
         "-c3",
         "-A1", "-A2", "-A3", "-A4",
         "-kL",
         "-aM",
         "-pM",
         "-rnb"
      );
   end Pretty_Printer;

   --  =========================================================================
   --  PAKIET PROVE (Weryfikacja formalna SPARK)
   --  =========================================================================

   package Prove is
      Prove_Switches := (
         "--report=all",
         "-j0",
         "--prover=z3,cvc5",
         "--counterexamples=on",
         "--checks-as-errors=on"
      );

      case Build_Mode is
         when "debug" | "validation" =>
            for Proof_Switches ("Ada") use Prove_Switches &
              ("--level=1",
               "--timeout=15");
         when "release" =>
            for Proof_Switches ("Ada") use Prove_Switches &
              ("--level=2",
               "--steps=1000");
      end case;
   end Prove;

   --  =========================================================================
   --  PAKIET METRICS (Metryki inżynieryjne gnatmetric)
   --  =========================================================================

   package Metrics is
      for Default_Switches ("Ada") use (
         "-v",
         "-x",
         "-og", "@PROJECT_LOWER@_example_metrics.txt",
         "--complexity-all",
         "--lines-all",
         "--contract",
         "--post",
         "--contract-complexity",
         "--lines-spark"
      );
   end Metrics;

   --  =========================================================================
   --  PAKIET GNATTEST (Testy jednostkowe AUnit)
   --  =========================================================================

   package Gnattest is
      for Tests_Dir use "tests";
      for Harness_Dir use "tests/harness";
      for Switches use ("--keep-test-dirs", "--skeleton-default=fail");
   end Gnattest;

   --  =========================================================================
   --  NARZĘDZIA POMOCNICZE (Clean i Gnatls)
   --  =========================================================================

   package Clean is
      for Switches use ("-p", "-f");
   end Clean;

   package Gnatls is
      for Switches use ("-d");
   end Gnatls;

   --  =========================================================================
   --  PAKIET IDE (Integracja z JetBrains, GNAT Studio, VS Code)
   --  =========================================================================

   package Ide is
      for VCS_Kind use "git";
      for Documentation_Dir use "doc";

      case Host_OS is
         when "macos" =>
            for Debugger_Command use "lldb";
         when others =>
            for Debugger_Command use "gdb";
      end case;

      for Default_Switches ("gnatls") use ("-d");
   end Ide;

   --  =========================================================================
   --  PAKIET INSTALL (Dystrybucja zasobów gprinstall)
   --  =========================================================================

   --  Wskazówka ścieżki źródeł dla Ada Language Server (ALS).
   package Language_Server is
      for Runtime_Source_Dir ("Ada") use "src";
   end Language_Server;

   package Install is
      for Artifacts (".") use ("data");
      for Install_Name use "@PROJECT_LOWER@_example";
      for Doc_Subdir use "doc";
      for Exec_Subdir use "bin";
      for Mode use "usage";
      for Manifest use "@PROJECT_LOWER@_example_install_manifest.xml";
      for Active use "True";
      for Side_Builds use "False";
   end Install;

end @PROJECT@_Example;
