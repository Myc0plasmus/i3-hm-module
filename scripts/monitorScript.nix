{ pkgs }:

pkgs.writeShellScriptBin "monitorScript" ''
  xrandrBin=${pkgs.xrandr}/bin/xrandr
  hwinfoBin=${pkgs.hwinfo}/bin/hwinfo 

  # if ${pkgs.xrandr}/bin/xrandr --query | grep "HDMI-1 connected"
  # then
  #   if ${pkgs.hwinfo}/bin/hwinfo --monitor | grep "Dell AW3420DW"
  #   then
  #     ${pkgs.xrandr}/bin/xrandr --newmode "3440x1440_60.00r" 319.75  3440 3488 3520 3600  1440 1443 1453 1481 +hsync -vsync 
  #     ${pkgs.xrandr}/bin/xrandr --addmode HDMI-1 "3440x1440_60.00r"
  #     ${pkgs.xrandr}/bin/xrandr --output HDMI-1 --mode "3440x1440_60.00r" --above eDP-1
  #   else
  #     ${pkgs.xrandr}/bin/xrandr --output HDMI-1 --auto --above eDP-1
  #   fi
  # else
  # 	${pkgs.xrandr}/bin/xrandr --output HDMI-1 --off
  # fi

  connected() {
    xrandr | awk '/ connected/{print $1}'
  }

  is_connected() {
      xrandr | grep -q "^$1 connected"
  }

  pi_layout() {
    if is_connected "HDMI-A-2"; then
        xrandr \
            --output "HDMI-A-2" --auto --below "HDMI-A-1"
    else
        xrandr \
            --output "HDMI-A-2" --off \
            --output "HDMI-A-1" --auto --primary
    fi
  }


  laptop_layout() {
      INTERNAL="eDP-1"
      HDMI="HDMI-1"

      LID_STATE=$(cat /proc/acpi/button/lid/*/state 2>/dev/null | awk '{print $2}' | head -n1)

      if is_connected "$HDMI"; then
          if [ "$LID_STATE" = "closed" ]; then
              # Lid closed: external display only
              xrandr \
                  --output "$INTERNAL" --off \
                  --output "$HDMI" --auto --primary
          else
              # Lid open: both displays
              xrandr \
                  --output "$HDMI" --auto --primary \
                  --output "$INTERNAL" --auto --below "$HDMI"
          fi
      else
          # No external display: internal only
          xrandr \
              --output "$HDMI" --off \
              --output "$INTERNAL" --auto --primary
      fi
  }


  pc_layout() {
    DUMMY="HDMI-0"        # dummy plug
    BIG_DP="DP-2"         # big ultrawide
    SMALL_HDMI="HDMI-1"   # small screen
    #
    # # Always bring up dummy as primary
    # # xrandr --output "$DUMMY" --auto --primary
    # xrandr --output "$DUMMY" --off
    #
    #
    # if is_connected "$BIG_DP"; then
    #     # xrandr \
    #         # --output "$BIG_DP" --auto --left-of "$DUMMY"
    #
    #     if is_connected "$SMALL_HDMI"; then
    #         xrandr \
    #             --output "$SMALL_HDMI" --auto --below "$BIG_DP"
    #     else
    #         xrandr --output "$SMALL_HDMI" --off
    #     fi
    # else
    #     xrandr \
    #         --output "$BIG_DP" --off \
    #         --output "$SMALL_HDMI" --off
    # fi
  }

  case "$1" in
    myc0plasmus)
        laptop_layout
        ;;
    cordyceps)
        pc_layout
        ;;
    nanoarchaeum)
        pi_layout
        ;;
    *)
        echo "Usage: $0 {laptop|pc|pi}"
        exit 1
        ;;
    esac
  
  
''
