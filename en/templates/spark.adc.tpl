--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      SPARK formal verification pragmas (gnatprove).
--                    Loaded only during formal proof analysis (SPARK_MODE=On).
--  ----------------------------------------------------------------------------
--  PATH:             data/configs/spark.adc
--  CREATED:          @DATE@
--  ============================================================================

--  Allow advanced 'Old attribute references in Post contracts.
pragma Unevaluated_Use_Of_Old (Allow);
