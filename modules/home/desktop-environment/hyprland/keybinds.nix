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

          bind =
            (import ./_keybinds-misc.nix {
              inherit
                main_mod
                alt_mod
                mkKeyBind
                mkLua
                ;
            })
            ++ (import ./_keybinds-mouse.nix { inherit main_mod mkKeyBind mkLua; })
            ++ (import ./_keybinds-programs.nix {
              inherit
                main_mod
                alt_mod
                term
                mkKeyBind
                mkLua
                lib
                pkgs
                ;
            })
            ++ lib.concatMap (
              index:
              let
                n = toString index;
                key = builtins.elemAt wsKeys (index - 1);
                focus = mkLua "function() hl.dispatch(hl.dsp.focus({ workspace = _G.wsTarget(${n}), on_current_monitor = true })) end";
                move = mkLua "function() hl.dispatch(hl.dsp.window.move({ workspace = _G.wsTarget(${n}) })) end";
              in
              [
                (mkKeyBind [
                  "${main_mod} + ${key}"
                  focus
                ])
                (mkKeyBind [
                  "${main_mod} + ${n}"
                  focus
                ])
                (mkKeyBind [
                  "${main_mod} + ${alt_mod} + ${key}"
                  move
                ])
                (mkKeyBind [
                  "${main_mod} + ${alt_mod} + ${n}"
                  move
                ])
              ]
            ) (lib.range 1 5);
        };
      };
    };
}
