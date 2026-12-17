--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Optimization pragmas for "release" production mode.
--                    Strips diagnostic pragma Debug statements.
--  ----------------------------------------------------------------------------
--  PATH:             data/configs/release.adc
--  CREATED:          @DATE@
--  ============================================================================

--  Ignore pragma Debug (...) statements in optimized production builds.
pragma Debug_Policy (Ignore);
