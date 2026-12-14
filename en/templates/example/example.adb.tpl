--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ============================================================================
--  DESCRIPTION:      Implementation of @PROJECT@_Example starter module.
--  ============================================================================
--  PATH:             src/example/@PROJECT_LOWER@_example.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;

package body @PROJECT@_Example is

   procedure Run
     with SPARK_Mode => Off
   is
   begin
      Ada.Text_IO.Put_Line ("================================================================================");
      Ada.Text_IO.Put_Line ("  Project : @PROJECT@ (@PROJECT_LOWER@)");
      Ada.Text_IO.Put_Line ("  Author  : @AUTHOR@ <@EMAIL@>");
      Ada.Text_IO.Put_Line ("  GitHub  : @GITHUB@/@PROJECT_LOWER@");
      Ada.Text_IO.Put_Line ("================================================================================");
      Ada.Text_IO.Put_Line ("Application launched successfully from Ada Makefile Utils Framework (AMU).");
      Ada.Text_IO.New_Line;
      Ada.Text_IO.Put_Line ("Default directory architecture in src/:");
      Ada.Text_IO.Put_Line ("  - src/app      - orchestration and process entry points");
      Ada.Text_IO.Put_Line ("  - src/configs  - configuration code and TOML loaders with fallbacks");
      Ada.Text_IO.Put_Line ("  - src/core     - pure domain logic (SPARK, zero I/O)");
      Ada.Text_IO.Put_Line ("  - src/dbase    - repositories and databases (SQLite, schemas)");
      Ada.Text_IO.Put_Line ("  - src/driver   - system drivers and external interfaces");
      Ada.Text_IO.Put_Line ("  - src/example  - sample starter code (safe to remove)");
      Ada.Text_IO.Put_Line ("  - src/i18n     - internationalization and localized text");
      Ada.Text_IO.Put_Line ("================================================================================");
   end Run;

   function Add_Positive (A, B : in Natural) return Natural is
   begin
      return A + B;
   end Add_Positive;

end @PROJECT@_Example;
