{
  flake.homeModules.desktop-environment-hyprland =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      mkKeyBind = vars: { _args = vars; };
      mkLua = lib.generators.mkLuaInline;
      term = config.user.vars.terminalEmulator;
      main_mod = "SUPER";
      alt_mod = "ALT";
      wsKeys = [
        "U"
        "I"
        "O"
        "P"
        "bracketleft"
      ];
    in
    {
      config = lib.mkIf (!osConfig.host.preferences.headless) {
        wayland.windowManager.hyprland.settings = {
          config.binds.drag_threshold = 10;
          config.input = {
            kb_layout = "eu";
            kb_options = "caps:super,lv3:switch";
          };

          bind = [
            # windowMove
            (mkKeyBind [
              "${main_mod} + ${alt_mod} + H"
              (mkLua ''hl.dsp.window.move({ direction = "l" })'')
            ])
            (mkKeyBind [
              "${main_mod} + ${alt_mod} + J"
              (mkLua ''hl.dsp.window.move({ direction = "d" })'')
            ])
            (mkKeyBind [
              "${main_mod} + ${alt_mod} + K"
              (mkLua ''hl.dsp.window.move({ direction = "u" })'')
            ])
            (mkKeyBind [
              "${main_mod} + ${alt_mod} + L"
              (mkLua ''hl.dsp.window.move({ direction = "r" })'')
            ])
            (mkKeyBind [
              "${main_mod}  + Y"
              (mkLua ''hl.dsp.layout("togglesplit")'')
            ])
            (mkKeyBind [
              "F11"
              (mkLua "hl.dsp.window.fullscreen()")
            ])

            # workspaceChange
            (mkKeyBind [
              "${main_mod} + TAB"
              (mkLua ''hl.dsp.focus({ workspace = "e+1" })'')
            ])
            (mkKeyBind [
              "${main_mod} + SHIFT + TAB"
              (mkLua ''hl.dsp.focus({ workspace = "e-1" })'')
            ])

            # windowFocus
            (mkKeyBind [
              "${main_mod} + H"
              (mkLua ''hl.dsp.focus({ direction = "l" })'')
            ])
            (mkKeyBind [
              "${main_mod} + J"
              (mkLua ''hl.dsp.focus({ direction = "d" })'')
            ])
            (mkKeyBind [
              "${main_mod} + K"
              (mkLua ''hl.dsp.focus({ direction = "u" })'')
            ])
            (mkKeyBind [
              "${main_mod} + L"
              (mkLua ''hl.dsp.focus({ direction = "r" })'')
            ])

            # programs
            (mkKeyBind [
              "${main_mod} + Q"
              (mkLua "hl.dsp.window.close()")
            ])
            (mkKeyBind [
              "${main_mod} + RETURN"
              (mkLua ''hl.dsp.exec_cmd("${term}")'')
            ])
            (mkKeyBind [
              "${main_mod} + M"
              (mkLua ''hl.dsp.exec_cmd("${lib.getExe pkgs.rofi} -show drun")'')
            ])
            (mkKeyBind [
              "${main_mod} + ${alt_mod} + F"
              (mkLua ''hl.dsp.exec_cmd("${lib.getExe pkgs.rofi-rbw-wayland}")'')
            ])
            (mkKeyBind [
              "${main_mod} + E"
              (mkLua ''hl.dsp.exec_cmd("nautilus")'')
            ])
            (mkKeyBind [
              "${main_mod} + CTRL + L"
              (mkLua ''hl.dsp.exec_cmd("qs ipc call lock lock")'')
            ])
            (mkKeyBind [
              "${main_mod} + ${alt_mod} + A"
              (mkLua ''hl.dsp.exec_cmd("code")'')
            ])
            (mkKeyBind [
              "${main_mod} + ${alt_mod} + D"
              (mkLua ''hl.dsp.exec_cmd("vesktop")'')
            ])
            (mkKeyBind [
              "${main_mod} + ${alt_mod} + S"
              (mkLua ''hl.dsp.exec_cmd("spotify")'')
            ])
            (mkKeyBind [
              "${main_mod} + ${alt_mod} + Z"
              (mkLua ''hl.dsp.exec_cmd("thunderbird")'')
            ])
            (mkKeyBind [
              "${main_mod} + ${alt_mod} + W"
              (mkLua ''hl.dsp.exec_cmd("librewolf")'')
            ])

            (mkKeyBind [
              "${main_mod} + ${alt_mod} + RETURN"
              (mkLua ''hl.dsp.focus({ window = "class:${term}"})'')
            ])
            (mkKeyBind [
              "${main_mod} + A"
              (mkLua ''hl.dsp.focus({ window = "class:code"})'')
            ])
            (mkKeyBind [
              "${main_mod} + D"
              (mkLua ''hl.dsp.focus({ window = "class:vesktop"})'')
            ])
            (mkKeyBind [
              "${main_mod} + S"
              (mkLua ''hl.dsp.focus({ window = "class:spotify"})'')
            ])
            (mkKeyBind [
              "${main_mod} + Z"
              (mkLua ''hl.dsp.focus({ window = "class:thunderbird"})'')
            ])
            (mkKeyBind [
              "${main_mod} + W"
              (mkLua ''hl.dsp.focus({ window = "class:librewolf"})'')
            ])
            (mkKeyBind [
              "${main_mod} + CTRL + M"
              (mkLua ''hl.dsp.exec_cmd("hyprctl output remove SUNSHINE; hyprctl reload")'')
            ])

            # screenshot
            (mkKeyBind [
              "Print"
              (mkLua ''hl.dsp.exec_cmd("HYPRSHOT_DIR=~/Pictures/Screenshots/ hyprshot -m region")'')
            ])

            # volume
            (mkKeyBind [
              "XF86AudioRaiseVolume"
              (mkLua ''hl.dsp.exec_cmd("wpctl set-volume -l 1.1 @DEFAULT_AUDIO_SINK@ 5%+")'')
            ])
            (mkKeyBind [
              "XF86AudioLowerVolume"
              (mkLua ''hl.dsp.exec_cmd("wpctl set-volume -l 1.1 @DEFAULT_AUDIO_SINK@ 5%-")'')
            ])
            (mkKeyBind [
              "XF86AudioMute"
              (mkLua ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")'')
            ])

            # backlight
            (mkKeyBind [
              "XF86MonBrightnessUp"
              (mkLua ''hl.dsp.exec_cmd("brightnessctl s +5%")'')
            ])
            (mkKeyBind [
              "XF86MonBrightnessDown"
              (mkLua ''hl.dsp.exec_cmd("brightnessctl s 5%-")'')
            ])

            # mouseAction
            (mkKeyBind [
              "${main_mod} + mouse:272"
              (mkLua "hl.dsp.window.drag()")
            ])
            (mkKeyBind [
              "${main_mod} + mouse:273"
              (mkLua "hl.dsp.window.resize()")
            ])
            (mkKeyBind [
              "${main_mod} + SHIFT + mouse:272"
              (mkLua ''hl.dsp.window.float({ action = "set" })'')
            ])
          ]
          ++ lib.concatMap (
            index:
            let
              n = toString index;
              key = builtins.elemAt wsKeys (index - 1);
              focus = mkLua "function() hl.dispatch(hl.dsp.focus({ workspace = _G.wsTarget(${n}) })) end";
              move = mkLua "function() hl.dispatch(hl.dsp.window.move({ workspace = _G.wsTarget(${n}) })) end";
            in
            [
              {
                _args = [
                  "${main_mod} + ${key}"
                  focus
                ];
              }
              {
                _args = [
                  "${main_mod} + ${n}"
                  focus
                ];
              }
              {
                _args = [
                  "${main_mod} + ${alt_mod} + ${key}"
                  move
                ];
              }
              {
                _args = [
                  "${main_mod} + ${alt_mod} + ${n}"
                  move
                ];
              }
            ]
          ) (lib.range 1 5);
        };
      };
    };
}
