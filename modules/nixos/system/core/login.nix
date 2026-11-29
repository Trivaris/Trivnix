{
  flake.nixosModules.system-core = { pkgs, lib, config, ...}: {
    security.pam.services.greetd.enableGnomeKeyring = true;
    services.gnome.gnome-keyring.enable = true;
    programs.seahorse.enable = true;
    environment.systemPackages = [ pkgs.libsecret ];
    services.greetd = {
      enable = true;
      settings.default_session = {
        user = "greeter";
        command = lib.concatStringsSep " " [
          (lib.getExe pkgs.tuigreet)
          "--time --remember --asterisks"
          "--theme 'border=magenta;title=cyan;greet=cyan;text=white;time=blue;prompt=green;input=white;action=blue;button=yellow;container=black'"
          "--cmd start-hyprland"
        ];
      };
    };
    console.colors =
      let c = name: lib.removePrefix "#" config.host.theming.scheme.${name};
      in map c [
        "base00" "base08" "base0B" "base0A" "base0D" "base0E" "base0C" "base05"
        "base03" "base08" "base0B" "base0A" "base0D" "base0E" "base0C" "base07"
      ];
  };
}
