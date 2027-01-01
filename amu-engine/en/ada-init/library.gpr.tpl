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
   type Build_Mode_Type is ("debug", "release", "validation", "sanitized");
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
         when "debug" | "validation" | "sanitized" =>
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
        ("-gnat2022",              --  Enable Ada 2022 standard
         "-gnatec=" & Config_Dir & "@PROJECT_LOWER@.adc",
         "-gnatW8",                --  UTF-8 source encoding
         "-gnatf",                 --  Full error reporting
         "-gnatU",                 --  Tag error messages with unit names
         "-gnatwa",                --  Enable almost all warnings
         "-gnatVa",                --  Full validity checks
         "-fstack-check",          --  Runtime stack overflow checking
         "-fstack-usage",          --  Static stack usage output
         "-ffunction-sections",    --  Separate function sections (dead_strip)
         "-fdata-sections",        --  Separate data sections
         "-fno-strict-aliasing");  --  Disable strict aliasing assumptions

      --  EDUCATION: 3-space style discipline, no tabs, 120-column line limit.
      Style_Switches :=
        ("-gnaty3",                --  Enforce 3-space indentation
         "-gnatya",                --  Check attribute casing
         "-gnatyb",                --  Forbid trailing whitespace
         "-gnatyc",                --  Require space after -- comments
         "-gnatyh",                --  Forbid horizontal tabs
         "-gnatyi",                --  Enforce if-then layout
         "-gnatyk",                --  Enforce lowercase keywords
         "-gnatyl",                --  Check declarative layout
         "-gnatym",                --  Check subprogram length
         "-gnatyn",                --  Check Standard identifier casing
         "-gnatyp",                --  Check pragma casing
         "-gnatyr",                --  Enforce identifier casing consistency
         "-gnatys",                --  Require separate .ads specs
         "-gnatyt",                --  Check token spacing
         "-gnatyM120");            --  Max line length: 120 columns

      Mode_Switches := ();
      case Build_Mode is
         when "sanitized" =>
            Mode_Switches :=
              ("-g",
               "-gnata",
               "-gnato",
               "-O1",
               "-fno-omit-frame-pointer",
               "-fsanitize=address",
               "-fsanitize=undefined");
         when "debug" | "validation" =>
            Mode_Switches :=
              ("-g",               --  Debug symbols (LLDB/GDB)
               "-gnata",           --  Enable assertions and contracts
               "-gnato",           --  Numeric overflow checks
               "-O0");             --  No optimization (debug friendly)
         when "release" =>
            Mode_Switches :=
              ("-O2",              --  Balanced production optimization
               "-gnatwe",          --  Treat warnings as fatal errors
               "-gnatn");          --  Enable subprogram inlining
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
        ("-i3",   --  3-space indentation
         "-W8",   --  UTF-8 encoding
         "-M120", --  120-column line limit
         "-cl3",  --  3-space comment indentation
         "-nD",   --  Preserve doc comment layout
         "-c3",   --  Align declaration colons
         "-A1", "-A2", "-A3", "-A4",
         "-kL",   --  Lowercase keywords
         "-aM",   --  MixedCase attributes (e.g. X'Length)
         "-pM",   --  MixedCase pragmas (e.g. SPARK_Mode)
         "-rnb"); --  Remove redundant blank lines
   end Pretty_Printer;

   --  EDUCATION: SPARK prover configuration (Z3/CVC5).
   package Prove is
      Prove_Switches :=
        ("--report=all",          --  Report every proved check
         "-j0",                   --  Parallel proofs across all CPU cores
         "--prover=z3,cvc5",      --  Z3 and CVC5 SMT provers
         "--counterexamples=on",  --  Show counterexamples on failure
         "--checks-as-errors=on"); --  Treat SPARK checks as errors

      case Build_Mode is
         when "debug" | "validation" | "sanitized" =>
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
   package Documentation is
      --  Uncomment to include only comments matching a prefix (e.g. "--<"):
      --  for Documentation_Pattern use "^<";
      --  Exclude local subprojects (relative to root dir; add e.g. vendor/ here):
      for Excluded_Project_Files use ("config/@PROJECT_LOWER@_config.gpr");
      for Output_Dir ("html") use "doc/api";
      for Resources_Dir ("html") use "doc/gnatdoc_html";
      --  for Image_Dirs ("html") use ("doc/images");
   end Documentation;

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
