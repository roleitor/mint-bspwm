#!/bin/sh
# =============================================================================
# Module 01-bspwm — Apply bspwm configuration from rice variables
# =============================================================================

# Apply bspwm configuration
bspc config border_width         "${BORDER_WIDTH}"
bspc config window_gap           "${GAP}"
bspc config top_padding          "${TOP_PADDING}"
bspc config bottom_padding       "${BOTTOM_PADDING}"
bspc config left_padding         "${LEFT_PADDING}"
bspc config right_padding        "${RIGHT_PADDING}"

bspc config split_ratio          0.52
bspc config borderless_monocle   true
bspc config gapless_monocle      true
bspc config focus_follows_pointer true || true
bspc config pointer_follows_focus false || true
bspc config pointer_follows_monitor true || true
bspc config pointer_motion_interval 7
bspc config click_to_focus       button1

# Colors
bspc config normal_border_color  "${NORMAL_BC}"
bspc config active_border_color  "${blue}"
bspc config focused_border_color "${FOCUSED_BC}"
bspc config presel_feedback_color "${PRESEL_BC}"

# Rules
bspc rule -a Pavucontrol state=floating
bspc rule -a nm-connection-editor state=floating
bspc rule -a Blueman-manager state=floating
bspc rule -a Gpick state=floating
bspc rule -a kitty class=scratchpad sticky=on state=floating hidden=on rectangle=1200x700+center
bspc rule -a kitty class=scratchpad_editor sticky=on state=floating hidden=on rectangle=1200x700+center
bspc rule -a kitty class=scratchpad_calc sticky=on state=floating hidden=on rectangle=1200x700+center
bspc rule -a kitty class=scratchpad_notes sticky=on state=floating hidden=on rectangle=1200x700+center
bspc rule -a kitty class=scratchpad_music sticky=on state=floating hidden=on rectangle=1200x700+center

# =============================================================================