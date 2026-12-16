# Desktop theme palette. Sourced by make-theme-accents.sh, make-theme-icons.sh,
# sway/toggle-theme.sh, sway/accent-picker.sh and the sway/apply-*.sh helpers.
#
# Three independent axes:
#   family   bubblegum | shhhed | milo | sway | apathy
#   variant  dark | light
#   accent   per family (see theme_accents)
#
# Bubblegum's pink is the accent baked into the source themes in themes/.
# Every other combination (all of shhhed, plus Bubblegum's other accents) is a
# generated copy with the colours remapped by make-theme-accents.sh.
# "mono" is the neutral accent: near-white on dark, charcoal on light.

THEME_FAMILIES="bubblegum shhhed milo sway apathy"
THEME_STATE_DIR="$HOME/.local/state/bubblegum"

theme_accents() {
    case "$1" in
        shhhed) echo "green blue rose mono" ;;
        milo)   echo "teal blue rose mono" ;;
        sway)   echo "blue mono" ;;
        apathy) echo "teal blue mono" ;;
        *)      echo "pink blue green mono" ;;
    esac
}

theme_default_accent() {
    case "$1" in
        shhhed) echo green ;;
        milo)   echo teal ;;
        sway)   echo blue ;;
        apathy) echo teal ;;
        *)      echo pink ;;
    esac
}

theme_family_label() {
    case "$1" in
        shhhed) echo "shhhed" ;;
        milo)   echo "Milo" ;;
        sway)   echo "Sway Spin" ;;
        apathy) echo "Base16 Apathy" ;;
        *)      echo "Bubblegum" ;;
    esac
}

# accent_color <family> <dark|light> <accent>  ->  hex colour
accent_color() {
    case "$1:$2:$3" in
        bubblegum:dark:pink)    echo "#d7afd7" ;;
        bubblegum:dark:blue)    echo "#87d7ff" ;;
        bubblegum:dark:green)   echo "#afd787" ;;
        bubblegum:dark:mono)    echo "#e8e8e8" ;;
        bubblegum:light:pink)   echo "#b060a0" ;;
        bubblegum:light:blue)   echo "#0088cc" ;;
        bubblegum:light:green)  echo "#357f55" ;;
        bubblegum:light:mono)   echo "#3a3a3a" ;;
        shhhed:dark:green)      echo "#6ca880" ;;
        shhhed:dark:blue)       echo "#729bcf" ;;
        shhhed:dark:rose)       echo "#ca8489" ;;
        shhhed:dark:mono)       echo "#e0e0e4" ;;
        shhhed:light:green)     echo "#2a7848" ;;
        shhhed:light:blue)      echo "#0050d8" ;;
        shhhed:light:rose)      echo "#b84e60" ;;
        shhhed:light:mono)      echo "#2a2a30" ;;
        milo:dark:teal)         echo "#79c6c0" ;;
        milo:dark:blue)         echo "#89bde9" ;;
        milo:dark:rose)         echo "#d992ae" ;;
        milo:dark:mono)         echo "#e4e6ea" ;;
        milo:light:teal)        echo "#24726c" ;;
        milo:light:blue)        echo "#2d6ba0" ;;
        milo:light:rose)        echo "#bb4c78" ;;
        milo:light:mono)        echo "#2e2f31" ;;
        sway:dark:blue)         echo "#2980b9" ;;
        sway:dark:mono)         echo "#ffffff" ;;
        sway:light:blue)        echo "#2980b9" ;;
        sway:light:mono)        echo "#2e3440" ;;
        apathy:dark:teal)       echo "#3e9688" ;;
        apathy:dark:blue)       echo "#3e7996" ;;
        apathy:dark:mono)       echo "#a7cec8" ;;
        apathy:light:teal)      echo "#2d766b" ;;
        apathy:light:blue)      echo "#2d6078" ;;
        apathy:light:mono)      echo "#365c57" ;;
        *) return 1 ;;
    esac
}

# theme_ui_accent <family> <dark|light> <accent> -> contrast-adjusted UI accent
# Used where accent text sits on a raised/module background rather than the
# general window background.
theme_ui_accent() {
    case "$1:$2:$3" in
        sway:dark:blue)   echo "#88c0d0" ;;
        sway:light:blue)  echo "#2d6078" ;;
        apathy:dark:teal) echo "#81b5ac" ;;
        apathy:light:teal) echo "#2d766b" ;;
        *) accent_color "$1" "$2" "$3" ;;
    esac
}

# theme_color <family> <dark|light> <role>  ->  hex colour
# Roles (named after how the GTK themes use them):
#   bg      window background        base    entries, sidebars, lists
#   raised  headerbars, tooltips     border  separators, borders
#   hover   hover background         fg      normal text
#   muted   secondary text           dim     disabled / placeholder text
#   strong  emphasised text          error   errors, urgent
#   inactive  unfocused window border
#   critical_bg  background tint for critical notifications
theme_color() {
    case "$1:$2:$3" in
        bubblegum:dark:bg)       echo "#2a2a2a" ;;
        bubblegum:dark:base)     echo "#303030" ;;
        bubblegum:dark:raised)   echo "#3a3a3a" ;;
        bubblegum:dark:border)   echo "#454545" ;;
        bubblegum:dark:hover)    echo "#454545" ;;
        bubblegum:dark:fg)       echo "#d7d7d7" ;;
        bubblegum:dark:muted)    echo "#a7a7a7" ;;
        bubblegum:dark:dim)      echo "#808080" ;;
        bubblegum:dark:strong)   echo "#ffffff" ;;
        bubblegum:dark:error)    echo "#d78787" ;;
        bubblegum:dark:inactive) echo "#222222" ;;
        bubblegum:light:bg)      echo "#f5f5f5" ;;
        bubblegum:light:base)    echo "#ececec" ;;
        bubblegum:light:raised)  echo "#e0e0e0" ;;
        bubblegum:light:border)  echo "#c8c8c8" ;;
        bubblegum:light:hover)   echo "#d5d5d5" ;;
        bubblegum:light:fg)      echo "#2a2a2a" ;;
        bubblegum:light:muted)   echo "#666666" ;;
        bubblegum:light:dim)     echo "#999999" ;;
        bubblegum:light:strong)  echo "#000000" ;;
        bubblegum:light:error)   echo "#cc3333" ;;
        bubblegum:light:inactive) echo "#c8c8c8" ;;
        bubblegum:dark:critical_bg)  echo "#402020" ;;
        bubblegum:light:critical_bg) echo "#f3d4d4" ;;
        shhhed:dark:bg)          echo "#1a1a1e" ;;
        shhhed:dark:base)        echo "#1e1e22" ;;
        shhhed:dark:raised)      echo "#2a2a2f" ;;
        shhhed:dark:border)      echo "#38383d" ;;
        shhhed:dark:hover)       echo "#38383d" ;;
        shhhed:dark:fg)          echo "#cbcbcf" ;;
        shhhed:dark:muted)       echo "#85858b" ;;
        shhhed:dark:dim)         echo "#5c5c62" ;;
        shhhed:dark:strong)      echo "#dadadf" ;;
        shhhed:dark:error)       echo "#cc7078" ;;
        shhhed:dark:inactive)    echo "#2a2a2f" ;;
        shhhed:light:bg)         echo "#f1f6fb" ;;
        shhhed:light:base)       echo "#edf3f9" ;;
        shhhed:light:raised)     echo "#e1eaf3" ;;
        shhhed:light:border)     echo "#c6d2de" ;;
        shhhed:light:hover)      echo "#d7e1eb" ;;
        shhhed:light:fg)         echo "#1e1a14" ;;
        shhhed:light:muted)      echo "#656570" ;;
        shhhed:light:dim)        echo "#8a8a94" ;;
        shhhed:light:strong)     echo "#1e1a14" ;;
        shhhed:light:error)      echo "#b84e60" ;;
        shhhed:light:inactive)   echo "#c6d2de" ;;
        shhhed:dark:critical_bg)  echo "#3b2f32" ;;
        shhhed:light:critical_bg) echo "#f2e4e9" ;;
        milo:dark:bg)            echo "#242424" ;;
        milo:dark:base)          echo "#2a2a2a" ;;
        milo:dark:raised)        echo "#333333" ;;
        milo:dark:border)        echo "#404040" ;;
        milo:dark:hover)         echo "#404040" ;;
        milo:dark:fg)            echo "#d6dae0" ;;
        milo:dark:muted)         echo "#9ea5ae" ;;
        milo:dark:dim)           echo "#636870" ;;
        milo:dark:strong)        echo "#f7f8fa" ;;
        milo:dark:error)         echo "#d88989" ;;
        milo:dark:inactive)      echo "#303030" ;;
        milo:dark:critical_bg)   echo "#3d3030" ;;
        milo:light:bg)           echo "#f6f6f6" ;;
        milo:light:base)         echo "#ececec" ;;
        milo:light:raised)       echo "#e4e4e4" ;;
        milo:light:border)       echo "#cdcdcd" ;;
        milo:light:hover)        echo "#dadada" ;;
        milo:light:fg)           echo "#3c3d3f" ;;
        milo:light:muted)        echo "#5d6267" ;;
        milo:light:dim)          echo "#949ba7" ;;
        milo:light:strong)       echo "#1f2022" ;;
        milo:light:error)        echo "#c84646" ;;
        milo:light:inactive)     echo "#cdcdcd" ;;
        milo:light:critical_bg)  echo "#f3dede" ;;
        sway:dark:bg)           echo "#2b303b" ;;
        sway:dark:base)         echo "#3b4252" ;;
        sway:dark:raised)       echo "#64727d" ;;
        sway:dark:border)       echo "#64727d" ;;
        sway:dark:hover)        echo "#434c5e" ;;
        sway:dark:fg)           echo "#ffffff" ;;
        sway:dark:muted)        echo "#d8dee9" ;;
        sway:dark:dim)          echo "#a0a8b8" ;;
        sway:dark:strong)       echo "#ffffff" ;;
        sway:dark:error)        echo "#eb4d4b" ;;
        sway:dark:inactive)     echo "#3b4252" ;;
        sway:dark:critical_bg)  echo "#4c2b2b" ;;
        sway:light:bg)          echo "#f5f5f5" ;;
        sway:light:base)        echo "#e5e9f0" ;;
        sway:light:raised)      echo "#d8dee9" ;;
        sway:light:border)      echo "#c5ccd8" ;;
        sway:light:hover)       echo "#e5e9f0" ;;
        sway:light:fg)          echo "#2e3440" ;;
        sway:light:muted)       echo "#4c566a" ;;
        sway:light:dim)         echo "#7b88a0" ;;
        sway:light:strong)      echo "#2e3440" ;;
        sway:light:error)       echo "#c0392b" ;;
        sway:light:inactive)    echo "#c5ccd8" ;;
        sway:light:critical_bg) echo "#f8d7da" ;;
        apathy:dark:bg)           echo "#031a16" ;;
        apathy:dark:base)         echo "#0b342d" ;;
        apathy:dark:raised)       echo "#184e45" ;;
        apathy:dark:border)       echo "#2b685e" ;;
        apathy:dark:hover)        echo "#184e45" ;;
        apathy:dark:fg)           echo "#d2e7e4" ;;
        apathy:dark:muted)        echo "#81b5ac" ;;
        apathy:dark:dim)          echo "#5f9c92" ;;
        apathy:dark:strong)       echo "#d2e7e4" ;;
        apathy:dark:error)        echo "#963e4c" ;;
        apathy:dark:inactive)     echo "#0b342d" ;;
        apathy:dark:critical_bg)  echo "#321d24" ;;
        apathy:light:bg)          echo "#eef7f5" ;;
        apathy:light:base)        echo "#dcece8" ;;
        apathy:light:raised)      echo "#c9e0db" ;;
        apathy:light:border)      echo "#a7cec8" ;;
        apathy:light:hover)       echo "#c9e0db" ;;
        apathy:light:fg)          echo "#163b35" ;;
        apathy:light:muted)       echo "#35635b" ;;
        apathy:light:dim)         echo "#527d75" ;;
        apathy:light:strong)      echo "#163b35" ;;
        apathy:light:error)       echo "#7d3040" ;;
        apathy:light:inactive)    echo "#a7cec8" ;;
        apathy:light:critical_bg) echo "#f2dce1" ;;
        *) return 1 ;;
    esac
}

# Names of the generated/installed themes for a family + variant + accent.
#   gtk_theme_name bubblegum dark pink  -> "Bubblegum"
#   gtk_theme_name shhhed light blue    -> "Shhhed Light Blue"
gtk_theme_name() {
    local base="${1^}"
    [ "$2" = light ] && base="$base Light"
    if [ "$3" = "$(theme_default_accent "$1")" ]; then echo "$base"; else echo "$base ${3^}"; fi
}

#   icon_theme_name bubblegum dark pink -> "Colloid-Bubblegum-Dark"
#   icon_theme_name shhhed dark blue    -> "Colloid-Shhhed-Blue-Dark"
icon_theme_name() {
    local mid="" var="Dark"
    [ "$3" != "$(theme_default_accent "$1")" ] && mid="-${3^}"
    [ "$2" = light ] && var="Light"
    echo "Colloid-${1^}${mid}-${var}"
}

# gtk_remap_pairs <family> <variant> <accent>
# Prints "from to" hex pairs that turn the source Bubblegum GTK theme (themes/)
# of that variant into <family>/<accent>. Used by make-theme-accents.sh.
gtk_remap_pairs() {
    local fam="$1" var="$2" acc="$3" role
    local roles="bg base raised border fg muted dim strong error"
    [ "$var" = light ] && roles="bg base raised border hover fg muted dim strong error"
    for role in $roles; do
        printf '%s %s\n' "$(theme_color bubblegum "$var" "$role")" "$(theme_color "$fam" "$var" "$role")"
    done
    printf '%s %s\n' "$(accent_color bubblegum "$var" pink)" "$(accent_color "$fam" "$var" "$acc")"
}

# --- saved selection ---------------------------------------------------------------

theme_current_family() {
    local f
    f=$(cat "$THEME_STATE_DIR/family" 2>/dev/null)
    case " $THEME_FAMILIES " in *" $f "*) echo "$f" ;; *) echo bubblegum ;; esac
}

# theme_current_accent <family>  -> the saved accent for that family (or its default)
theme_current_accent() {
    local fam="$1" a
    a=$(cat "$THEME_STATE_DIR/accent.$fam" 2>/dev/null)
    # Before per-family accents existed there was one shared "accent" file; it
    # only ever described Bubblegum, so it must not seed other families.
    if [ -z "$a" ] && [ "$fam" = bubblegum ]; then a=$(cat "$THEME_STATE_DIR/accent" 2>/dev/null); fi
    case " $(theme_accents "$fam") " in *" $a "*) echo "$a" ;; *) theme_default_accent "$fam" ;; esac
}

theme_current_variant() {
    case "$(gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null)" in
        *Light*) echo light ;;
        *)       echo dark ;;
    esac
}
