--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ============================================================================
--  DESCRIPTION:      Implementacja modułu startowego @PROJECT@_Example.
--  ============================================================================
--  PATH:             src/example/@PROJECT_LOWER@_example.adb
--  CREATED:          @DATE@
--  ============================================================================

with Ada.Text_IO;

package body @PROJECT@_Example is

   procedure Run is
   begin
      Ada.Text_IO.Put_Line ("================================================================================");
      Ada.Text_IO.Put_Line ("  Projekt : @PROJECT@ (@PROJECT_LOWER@)");
      Ada.Text_IO.Put_Line ("  Autor   : @AUTHOR@ <@EMAIL@>");
      Ada.Text_IO.Put_Line ("  GitHub  : @GITHUB@/@PROJECT_LOWER@");
      Ada.Text_IO.Put_Line ("================================================================================");
      Ada.Text_IO.Put_Line ("Aplikacja uruchomiona pomyślnie ze szkieletu Ada Makefile Utils Framework (AMU).");
      Ada.Text_IO.New_Line;
      Ada.Text_IO.Put_Line ("Domyślna architektura katalogów w src/:");
      Ada.Text_IO.Put_Line ("  • src/app      - orkiestracja i punkty wejścia procesów");
      Ada.Text_IO.Put_Line ("  • src/configs  - konfiguracja kodu i odczyt TOML z fallbackiem");
      Ada.Text_IO.Put_Line ("  • src/core     - czysta logika dziedzinowa (SPARK, zero I/O)");
      Ada.Text_IO.Put_Line ("  • src/dbase    - repozytoria i bazy danych (SQLite, schematy)");
      Ada.Text_IO.Put_Line ("  • src/driver   - sterowniki systemowe i komunikacja zewnętrzna");
      Ada.Text_IO.Put_Line ("  • src/example  - przykładowy kod demonstracyjny (można usunąć)");
      Ada.Text_IO.Put_Line ("  • src/i18n     - warstwa internacjonalizacji i tekstów");
      Ada.Text_IO.Put_Line ("================================================================================");
   end Run;

   function Add_Positive (A, B : in Natural) return Natural is
   begin
      return A + B;
   end Add_Positive;

end @PROJECT@_Example;
