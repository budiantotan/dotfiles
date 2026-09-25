# =============================================================================
# Catppuccin Macchiato palette: https://github.com/catppuccin/palette
# =============================================================================

# Accents
export CTP_ROSEWATER="f4dbd6"
export CTP_FLAMINGO="f0c6c6"
export CTP_PINK="f5bde6"
export CTP_MAUVE="c6a0f6"
export CTP_RED="ed8796"
export CTP_MAROON="ee99a0"
export CTP_PEACH="f5a97f"
export CTP_YELLOW="eed49f"
export CTP_GREEN="a6da95"
export CTP_TEAL="8bd5ca"
export CTP_SKY="91d7e3"
export CTP_SAPPHIRE="7dc4e4"
export CTP_BLUE="8aadf4"
export CTP_LAVENDER="b7bdf8"

# Text
export CTP_TEXT="cad3f5"
export CTP_SUBTEXT1="b8c0e0"
export CTP_SUBTEXT0="a5adcb"

# Overlays
export CTP_OVERLAY2="939ab7"
export CTP_OVERLAY1="8087a2"
export CTP_OVERLAY0="6e738d"

# Surfaces
export CTP_SURFACE2="5b6078"
export CTP_SURFACE1="494d64"
export CTP_SURFACE0="363a4f"

# Base
export CTP_BASE="24273a"
export CTP_MANTLE="1e2030"
export CTP_CRUST="181926"

# =============================================================================
# Format helpers
# =============================================================================
# This file defines the storage format (bare hex), so it also owns converting
# out of it. Consumers should not hand-assemble colour strings.
#
#   ctp_argb "$CTP_MAUVE"      -> 0xffc6a0f6
#   ctp_argb "$CTP_CRUST" 80   -> 0xcc181926    ...at 80% opacity
#   ctp_rgb  "$CTP_MAUVE"      -> 198,160,246   anything wanting decimals

ctp_argb() {
    printf '0x%02x%s' "$(((${2:-100} * 255) / 100))" "$1"
}

ctp_rgb() {
    printf '%d,%d,%d' "0x${1:0:2}" "0x${1:2:2}" "0x${1:4:2}"
}
