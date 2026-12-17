--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Base GNAT configuration pragmas for @PROJECT@ (loaded in all modes).
--                    Enforces assertions, blocks obsolescent features, secures elaboration.
--  ----------------------------------------------------------------------------
--  PATH:             data/configs/@PROJECT_LOWER@.adc
--  CREATED:          @DATE@
--  ============================================================================

--  Enforce assertions and Pre/Post contracts in all build modes.
pragma Assertion_Policy (Check);

--  Block obsolescent Ada language features.
pragma Restrictions (No_Obsolescent_Features);

--  Enforce safe elaboration code.
pragma Restrictions (No_Entry_Calls_In_Elaboration_Code);

--  Prevent spurious intermediate arithmetic overflows.
pragma Overflow_Mode (General => Minimized, Assertions => Eliminated);
