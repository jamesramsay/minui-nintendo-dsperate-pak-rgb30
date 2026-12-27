#!/usr/bin/env bats

load test_helper

setup() {
    setup_launch tg5040 brick
}

profile_for() {
    dsp_platform_profile "$1" "$2"
}

@test "the Brick is the one TrimUI device with no sticks" {
    profile_for tg5040 brick
    [ "$PROFILE_INI" = "no-sticks" ]
    [ "$PROFILE_MAP" = "$DSP_MAP_TRIMUI_BRICK" ]
}

@test "the Brick's F1 and F2 are mapped as L3 and R3 and named as on the device" {
    profile_for tg5040 brick
    case ",$PROFILE_MAP," in
    *,leftstick:b9,*) ;;
    *) return 1 ;;
    esac
    case ",$PROFILE_MAP," in
    *,rightstick:b10,*) ;;
    *) return 1 ;;
    esac
    [ "$PROFILE_LABELS" = "leftstick=F1 rightstick=F2" ]
    # Nothing else names its buttons its own way.
    profile_for tg5040 smartpro
    [ -z "$PROFILE_LABELS" ]
    profile_for h700 rg35xxplus
    [ -z "$PROFILE_LABELS" ]
}

@test "the Smart Pro and Brick Pro have two sticks" {
    profile_for tg5040 smartpro
    [ "$PROFILE_INI" = "two-sticks" ]
    profile_for tg5040 brickpro
    [ "$PROFILE_INI" = "two-sticks" ]
}

@test "tg5050 has two sticks whatever the device says" {
    profile_for tg5050 ""
    [ "$PROFILE_INI" = "two-sticks" ]
    [ "$PROFILE_MAP" = "$DSP_MAP_TRIMUI" ]
}

@test "the RGB30 has two sticks and its own mapping" {
    profile_for rgb30 rgb30
    [ "$PROFILE_INI" = "two-sticks" ]
    [ "$PROFILE_MAP" = "$DSP_MAP_RGB30" ]
    [ -z "$PROFILE_MAP_FIXED" ]
}

@test "the RGB30 has no MENU button, so R3 is guide and is named R3" {
    profile_for rgb30 rgb30
    case ",$PROFILE_MAP," in
    *,guide:b12,*) ;;
    *) return 1 ;;
    esac
    # R3 is the modifier, so it is not also the rightstick button.
    [ "${PROFILE_MAP#*rightstick}" = "$PROFILE_MAP" ]
    [ "$PROFILE_LABELS" = "guide=R3" ]
}

@test "the RGB30 mapping is positional over the kernel's keycode order" {
    # 304 (BTN_SOUTH, labelled B) is b0 and 305 (BTN_EAST, labelled A) is b1.
    case ",$DSP_MAP_RGB30," in
    *,a:b0,b:b1,x:b3,y:b2,*) ;;
    *) return 1 ;;
    esac
}

@test "only the RGB30 suspends through its launcher's script" {
    profile_for rgb30 rgb30
    [ "$PROFILE_SUSPEND" = "/mnt/SDCARD/.system/rgb30/bin/suspend" ]
    for p in tg5040:brick tg5040:smartpro tg5050: h700:rg35xxplus h700:rg40xxh; do
        profile_for "${p%%:*}" "${p##*:}"
        [ -z "$PROFILE_SUSPEND" ] || {
            echo "$p unexpectedly suspends through $PROFILE_SUSPEND"
            return 1
        }
    done
}

@test "the h700 two-stick models take the stick mapping" {
    for d in rg35xxh rg35xxpro rg40xxh rgcubexx rg34xxsp; do
        profile_for h700 "$d"
        [ "$PROFILE_INI" = "two-sticks" ] || {
            echo "$d gave $PROFILE_INI"
            return 1
        }
        [ "$PROFILE_MAP" = "$DSP_MAP_H700_STICKS" ]
    done
}

@test "the rg40xxv has a left stick only" {
    profile_for h700 rg40xxv
    [ "$PROFILE_INI" = "one-stick" ]
    [ "$PROFILE_MAP" = "$DSP_MAP_H700_LSTICK" ]
}

@test "the stickless h700 models take the no-stick mapping" {
    for d in rg28xx rg34xx rg35xxplus rg35xxsp rgsp; do
        profile_for h700 "$d"
        [ "$PROFILE_INI" = "no-sticks" ] || {
            echo "$d gave $PROFILE_INI"
            return 1
        }
        [ "$PROFILE_MAP" = "$DSP_MAP_H700_NOSTICK" ]
    done
}

@test "an unknown h700 device falls back to the stickless profile" {
    profile_for h700 ""
    [ "$PROFILE_INI" = "no-sticks" ]
    [ "$PROFILE_MAP_FIXED" = "$DSP_MAP_TRIMUI_NOSTICK" ]
}

@test "the fixed-layout GUID is the one NextUI h700-rc11 reports" {
    [ "$DSP_H700_FIXED_GUID" = "19000000010000000100000000016e01" ]
}

@test "h700 models with a stick take the TrimUI mapping on the fixed layout" {
    for d in rg35xxh rg35xxpro rg40xxh rgcubexx rg34xxsp rg40xxv; do
        profile_for h700 "$d"
        [ "$PROFILE_MAP_FIXED" = "$DSP_MAP_TRIMUI" ] || {
            echo "$d gave $PROFILE_MAP_FIXED"
            return 1
        }
    done
}

@test "stickless h700 models take the stickless TrimUI mapping on the fixed layout" {
    for d in rg28xx rg34xx rg35xxplus rg35xxsp rgsp; do
        profile_for h700 "$d"
        [ "$PROFILE_MAP_FIXED" = "$DSP_MAP_TRIMUI_NOSTICK" ] || {
            echo "$d gave $PROFILE_MAP_FIXED"
            return 1
        }
    done
}

@test "only h700 has a fixed-layout mapping" {
    for p in tg5040:brick tg5040:smartpro tg5050: rgb30:rgb30 miyoomini:; do
        profile_for "${p%%:*}" "${p##*:}"
        [ -z "$PROFILE_MAP_FIXED" ] || {
            echo "$p unexpectedly has $PROFILE_MAP_FIXED"
            return 1
        }
    done
}

@test "every profile the table can return exists in the pak" {
    for p in tg5040:brick tg5040:smartpro tg5050: h700:rg28xx h700:rg40xxv h700:rg40xxh h700: rgb30:rgb30; do
        profile_for "${p%%:*}" "${p##*:}"
        [ -f "$PAK_DIR/configs/$PROFILE_INI.ini" ] || {
            echo "$p -> missing configs/$PROFILE_INI.ini"
            return 1
        }
    done
}

@test "only the rg28xx asks for a rotation" {
    profile_for h700 rg28xx
    [ "$PROFILE_ROTATE" = "270" ]
    for p in tg5040:brick tg5050: h700:rg35xxplus h700:rg40xxh rgb30:rgb30; do
        profile_for "${p%%:*}" "${p##*:}"
        [ -z "$PROFILE_ROTATE" ] || {
            echo "$p unexpectedly rotates"
            return 1
        }
    done
}

@test "no platform marks a shader slow until it has been measured" {
    for p in tg5040:brick tg5040:smartpro tg5050: h700:rg35xxplus h700:rg40xxh h700:rg28xx rgb30:rgb30; do
        PROFILE_SLOW_SHADERS="stale"
        profile_for "${p%%:*}" "${p##*:}"
        [ -z "$PROFILE_SLOW_SHADERS" ] || {
            echo "$p marks $PROFILE_SLOW_SHADERS"
            return 1
        }
    done
}

@test "only TrimUI adds the system library directory" {
    profile_for tg5040 brick
    [ "$PROFILE_LD_DIRS" = "/usr/trimui/lib" ]
    profile_for tg5050 ""
    [ "$PROFILE_LD_DIRS" = "/usr/trimui/lib" ]
    profile_for h700 rg35xxplus
    [ -z "$PROFILE_LD_DIRS" ]
    profile_for rgb30 rgb30
    [ -z "$PROFILE_LD_DIRS" ]
}

@test "an unsupported platform yields no profile at all" {
    profile_for miyoomini ""
    [ -z "$PROFILE_INI" ]
    [ -z "$PROFILE_MAP" ]
}

@test "every mapping uses SDL positional names and binds MENU to guide" {
    for m in "$DSP_MAP_TRIMUI" "$DSP_MAP_TRIMUI_NOSTICK" "$DSP_MAP_TRIMUI_BRICK" "$DSP_MAP_H700_STICKS" \
        "$DSP_MAP_H700_LSTICK" "$DSP_MAP_H700_NOSTICK" "$DSP_MAP_RGB30"; do
        [ -n "$m" ]
        # DSperate reads the DS A button from SDL's "b", so both must be present
        # and distinct, and MENU has to be guide for padhotkeys.modifier.
        echo "$m" | grep -q "a:b" || return 1
        echo "$m" | grep -q "b:b" || return 1
        echo "$m" | grep -q "guide:b" || return 1
        echo "$m" | grep -q "back:b" || return 1
        echo "$m" | grep -q "dpup:" || return 1
    done
}

@test "only the stick profiles name stick axes" {
    [ "${DSP_MAP_TRIMUI_NOSTICK#*leftx}" = "$DSP_MAP_TRIMUI_NOSTICK" ]
    [ "${DSP_MAP_TRIMUI_BRICK#*leftx}" = "$DSP_MAP_TRIMUI_BRICK" ]
    [ "${DSP_MAP_H700_NOSTICK#*leftx}" = "$DSP_MAP_H700_NOSTICK" ]
    [ "${DSP_MAP_TRIMUI#*leftx}" != "$DSP_MAP_TRIMUI" ]
    [ "${DSP_MAP_H700_STICKS#*rightx}" != "$DSP_MAP_H700_STICKS" ]
    [ "${DSP_MAP_RGB30#*rightx}" != "$DSP_MAP_RGB30" ]
    # The rg40xxv has a left stick but no right one.
    [ "${DSP_MAP_H700_LSTICK#*leftx}" != "$DSP_MAP_H700_LSTICK" ]
    [ "${DSP_MAP_H700_LSTICK#*rightx}" = "$DSP_MAP_H700_LSTICK" ]
}
