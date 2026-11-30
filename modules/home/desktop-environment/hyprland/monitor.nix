{
  flake.homeModules.desktop-environment-hyprland =
    {
      lib,
      osConfig,
      config,
      ...
    }:
    let
      mkFunction = vars: { _args = vars; };
    in
    {
      config = lib.mkIf (!osConfig.host.preferences.headless) {
        wayland.windowManager.hyprland = {
          extraConfig = (builtins.readFile ./_workspaces.lua) + ''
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

          settings.on = [
            (mkFunction [
              "hyprland.start"
              (lib.generators.mkLuaInline ''
                function()
                  _G.initMonitorWorkspaces()
                  local second = (#hl.get_monitors() > 1) and 11 or 4
                  hl.exec_cmd("librewolf",   { workspace = "1 silent" })
                  hl.exec_cmd("kitty",       { workspace = "2 silent" })
                  hl.exec_cmd("thunderbird", { workspace = "3 silent" })
                  hl.exec_cmd("spotify",     { workspace = second .. " silent" })
                end
              '')
            ])
          ];

          settings.monitor = [
            (mkFunction [
              {
                output = "";
                mode = "preferred";
                position = "auto";
                scale = "auto";
              }
            ])
          ];
        };
      };
    };
}
