{
  lib,
  pkgs,
  username,
  ...
}:

let
  startScript = pkgs.writeShellScriptBin "start" ''
    ${pkgs.waybar}/bin/waybar &
    ${pkgs.dunst}/bin/dunst &
    ${pkgs.walker}/bin/walker --gapplication-service
  '';

  lua = lib.generators.mkLuaInline;

  workspaceBinds = builtins.concatLists (
    builtins.genList (
      key:
      let
        workspace = if key == 0 then 10 else key;
        ws = toString workspace;
        k = toString key;
      in
      [
        {
          _args = [
            (lua ''"SUPER + ${k}"'')
            (lua "hl.dsp.focus({ workspace = ${ws} })")
          ];
        }
        {
          _args = [
            (lua ''"SUPER + SHIFT + ${k}"'')
            (lua "hl.dsp.window.move({ workspace = ${ws} })")
          ];
        }
      ]
    ) 10
  );

in
{
  programs.hyprland.enable = true;

  home-manager.users.${username} = _: {
    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";

      settings = {
        # Monitors
        monitor = [
          {
            output = "eDP-1";
            mode = "preferred";
            position = "1920x0";
            scale = 1;
          }
          {
            output = "DP-2";
            mode = "preferred";
            position = "0x0";
            scale = 1;
          }
        ];

        # Startup
        on = {
          _args = [
            "hyprland.start"
            (lua ''
              function()
                hl.exec_cmd("${startScript}/bin/start")
              end
            '')
          ];
        };

        # Input
        config = {
          input = {
            kb_layout = "us,ru";
            kb_options = "grp:toggle";
            follow_mouse = 1;

            touchpad = {
              natural_scroll = true;
            };
          };

          # General
          general = {
            gaps_in = 3;
            gaps_out = 3;
          };

          # Decoration
          decoration = {
            rounding = 7;
          };

          # Animations
          animations = {
            enabled = true;
          };

          # Misc
          misc = {
            disable_autoreload = true;
            force_default_wallpaper = 2;
            disable_hyprland_logo = lib.mkForce false;
          };
        };

        # Mouse bindings
        bind = [
          {
            _args = [
              (lua ''"SUPER + mouse:272"'')
              (lua "hl.dsp.window.drag()")
            ];
          }
          {
            _args = [
              (lua ''"SUPER + mouse:273"'')
              (lua "hl.dsp.window.resize()")
            ];
          }

          # Applications
          {
            _args = [
              (lua ''"SUPER + BACKSPACE"'')
              (lua "hl.dsp.exit()")
            ];
          }
          {
            _args = [
              (lua ''"SUPER + SPACE"'')
              (lua ''hl.dsp.exec_cmd("walker")'')
            ];
          }
          {
            _args = [
              (lua ''"SUPER + ESCAPE"'')
              (lua ''hl.dsp.exec_cmd("hyprlock")'')
            ];
          }
          {
            _args = [
              (lua ''"SUPER + S"'')
              (lua ''hl.dsp.exec_cmd("kitty")'')
            ];
          }
          {
            _args = [
              (lua ''"SUPER + D"'')
              (lua ''hl.dsp.exec_cmd("zen")'')
            ];
          }

          # Screenshots
          {
            _args = [
              (lua ''"Print"'')
              (lua ''hl.dsp.exec_cmd("grim - | wl-copy --type=image/png")'')
            ];
          }
          {
            _args = [
              (lua ''"SUPER + Print"'')
              (lua ''hl.dsp.exec_cmd("slurp | grim -g - - | wl-copy --type=image/png")'')
            ];
          }

          # Window management
          {
            _args = [
              (lua ''"SUPER + R"'')
              (lua "hl.dsp.window.close()")
            ];
          }
          {
            _args = [
              (lua ''"SUPER + F"'')
              (lua "hl.dsp.window.fullscreen()")
            ];
          }
          {
            _args = [
              (lua ''"SUPER + V"'')
              (lua ''hl.dsp.window.float({ action = "toggle" })'')
            ];
          }
          {
            _args = [
              (lua ''"SUPER + C"'')
              (lua "hl.dsp.window.pin()")
            ];
          }

          # Focus
          {
            _args = [
              (lua ''"SUPER + H"'')
              (lua ''hl.dsp.focus({ direction = "left" })'')
            ];
          }
          {
            _args = [
              (lua ''"SUPER + L"'')
              (lua ''hl.dsp.focus({ direction = "right" })'')
            ];
          }
          {
            _args = [
              (lua ''"SUPER + K"'')
              (lua ''hl.dsp.focus({ direction = "up" })'')
            ];
          }
          {
            _args = [
              (lua ''"SUPER + J"'')
              (lua ''hl.dsp.focus({ direction = "down" })'')
            ];
          }

          # Audio
          {
            _args = [
              (lua ''"XF86AudioRaiseVolume"'')
              (lua ''hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +5%")'')
              { repeating = true; }
            ];
          }
          {
            _args = [
              (lua ''"XF86AudioLowerVolume"'')
              (lua ''hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%")'')
              { repeating = true; }
            ];
          }
          {
            _args = [
              (lua ''"XF86AudioMute"'')
              (lua ''hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle")'')
            ];
          }
          {
            _args = [
              (lua ''"XF86AudioMicMute"'')
              (lua ''hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle")'')
            ];
          }

          # Brightness
          {
            _args = [
              (lua ''"XF86MonBrightnessUp"'')
              (lua ''hl.dsp.exec_cmd("brightnessctl s 5%+")'')
              { repeating = true; }
            ];
          }
          {
            _args = [
              (lua ''"XF86MonBrightnessDown"'')
              (lua ''hl.dsp.exec_cmd("brightnessctl s 5%-")'')
              { repeating = true; }
            ];
          }
        ]
        ++ workspaceBinds;

        # Gestures
        gesture = [
          {
            fingers = 3;
            direction = "horizontal";
            action = "workspace";
          }
          {
            fingers = 3;
            direction = "vertical";
            action = "fullscreen";
          }
          {
            fingers = 4;
            direction = "down";
            action = "close";
          }
        ];
      };
    };
  };
}
