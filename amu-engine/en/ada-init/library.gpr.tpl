--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Main GNAT library project file (GPRbuild) for @PROJECT@.
--                    Manages Ada 2022 library compilation, style, SPARK, and gprinstall.
--  ----------------------------------------------------------------------------
--  PATH:             @PROJECT_LOWER@.gpr
--  CREATED:          @DATE@
--  ============================================================================

with "ada_toml";

library project @PROJECT@ is

   --  EDUCATION: external() reads environment variables (Alire / -X flags).
   type Host_OS_Type is ("macos", "windows", "linux", "bsd", "others");
   Host_OS : Host_OS_Type := external ("ALIRE_HOST_OS", "others");

   --  EDUCATION: Mode switch (debug: -O0/assertions, release: -O2/-gnatwe).
   type Build_Mode_Type is ("debug", "release", "validation");
   Build_Mode : Build_Mode_Type := external ("BUILD_MODE", "debug");

   --  EDUCATION: Scenario variable for gnatprove formal verification.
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

      --  EDUCATION: Strict compiler switches (Ada 2022, UTF-8, validity checks).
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

      --  EDUCATION: 3-space style discipline, no tabs, 120-column line limit.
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

   --  EDUCATION: Parallel library compilation settings.
   package Builder is
      for Global_Compilation_Switches ("Ada") use
        ("-fno-strict-aliasing", "-gnatwW");
      for Switches ("Ada") use ("-j0", "-k", "-s", "-m", "-gnatQ");
   end Builder;

   --  EDUCATION: gnatpp formatting rules (3 spaces, MixedCase, UTF-8).
   package Pretty_Printer is
      for Switches ("Ada") use
        ("-i3", "-W8", "-M120", "-cl3", "-nD", "-c3",
         "-A1", "-A2", "-A3", "-A4", "-kL", "-aM", "-pM", "-rnb");
   end Pretty_Printer;

   --  EDUCATION: SPARK prover configuration (Z3/CVC5).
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

   --  EDUCATION: Git integration, docs path, and debugger (lldb/gdb).
   package Ide is
      for VCS_Kind use "git";
      for Documentation_Dir use "doc";

      case Host_OS is
         when "macos" => for Debugger_Command use "lldb";
         when others  => for Debugger_Command use "gdb";
      end case;

      for Default_Switches ("gnatls") use ("-d");
   end Ide;

   --  Source directory hint for Ada Language Server (ALS).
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
