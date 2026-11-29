{
  flake.homeModules.desktop-environment-hyprland =
    {
      lib,
      osConfig,
      config,
      ...
    }:
    let
      wsOffsetsLua = lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          desc: mon: "  [${builtins.toJSON desc}] = ${toString mon.offset},"
        ) osConfig.host.info.monitors
      );
      mkFunction = vars: { _args = vars; };
    in
    {
      config = lib.mkIf (!osConfig.host.preferences.headless) {
        wayland.windowManager.hyprland.extraConfig = ''
          -- per-monitor workspace offsets, keyed by description so port changes don't matter
          local wsOffsets = {
            ${wsOffsetsLua}
          }

          function _G.wsTarget(base)
            local mon = hl.get_active_monitor()
            return base + (wsOffsets[mon.description] or 0)
          end

          -- monitor layout managed by nwg-displays, not Nix
          for _, name in ipairs({ "monitors", "workspaces" }) do
            local path = "${config.xdg.configHome}/hypr/" .. name .. ".lua"
            local ok, err = pcall(dofile, path)
            if not ok and not tostring(err):find("No such file") then
              hl.notification.create({
                text = "Failed to load " .. path .. ": " .. tostring(err),
                timeout = 10000,
                type = "error",
              })
            end
          end
        '';
        wayland.windowManager.hyprland.settings = {
          on = [
            (mkFunction [
              "hyprland.start"
              (lib.generators.mkLuaInline ''
                function()
                  hl.exec_cmd("librewolf",      { workspace =  "1 silent" })
                  hl.exec_cmd("kitty",          { workspace =  "2 silent" })
                  hl.exec_cmd("thunderbird",    { workspace =  "3 silent" })
                  hl.exec_cmd("spotify",        { workspace = "11 silent" })
                end
              '')
            ])
          ];

          monitor = [
            (mkFunction [
              {
                output = "";
                mode = "preferred";
                position = "auto";
                scale = "auto";
              }
            ])
          ];

          workspace_rule = lib.flatten (
            lib.mapAttrsToList (
              desc: m:
              map (i: {
                _args = [
                  (
                    {
                      workspace = toString (i + m.offset);
                      monitor = "desc:${desc}";
                    }
                    // lib.optionalAttrs (i == 1) { default = true; }
                  )
                ];
              }) (lib.range 1 5)
            ) osConfig.host.info.monitors
          );
        };
      };
    };
}
