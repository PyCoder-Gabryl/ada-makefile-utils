--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Pragmy optymalizacyjne dla trybu produkcyjnego "release".
--                    Wyłącza instrukcje diagnostyczne pragma Debug.
--  ----------------------------------------------------------------------------
--  PATH:             data/configs/release.adc
--  CREATED:          @DATE@
--  ============================================================================

--  Ignorowanie pragm Debug (...) w zoptymalizowanym kodzie produkcyjnym.
pragma Debug_Policy (Ignore);
