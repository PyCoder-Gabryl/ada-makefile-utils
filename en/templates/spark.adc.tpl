--  ============================================================================
--  PROJECT:          @PROJECT@ SPARK Configuration Pragmas
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Pragmy formalnej weryfikacji SPARK (gnatprove).
--                    Ładowane wyłącznie przy analizie dowodowej (SPARK_MODE=On).
--  ----------------------------------------------------------------------------
--  PATH:             data/configs/spark.adc
--  CREATED:          @DATE@
--  ============================================================================

--  Zezwolenie na bezpieczne odwołania do atrybutu 'Old w warunkach Post.
pragma Unevaluated_Use_Of_Old (Allow);
