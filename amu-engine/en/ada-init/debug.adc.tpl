--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Diagnostic pragmas for "debug" and "validation" modes.
--                    Initializes scalars and enables pragma Debug checks.
--  ----------------------------------------------------------------------------
--  PATH:             data/configs/debug.adc
--  CREATED:          @DATE@
--  ============================================================================

--  Initialize scalar variables with invalid values to detect uninitialized reads.
pragma Initialize_Scalars;

--  Enable pragma Debug (...) statements in development builds.
pragma Debug_Policy (Check);
