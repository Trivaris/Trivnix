{
  flake.nixosModules.system-core =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      session = pkgs.writeShellScript "hyprland-session" ''
        exec start-hyprland >/dev/null 2>&1
      '';
    in
    {
      security.pam.services.greetd.enableGnomeKeyring = true;
      services.gnome.gnome-keyring.enable = true;
      programs.seahorse.enable = true;
      environment.systemPackages = [ pkgs.libsecret ];

      services.greetd = {
        enable = true;
        settings.default_session = {
          user = "greeter";
          command = lib.escapeShellArgs [
            (lib.getExe pkgs.tuigreet)
            "--time"
            "--remember"
            "--asterisks"
            "--width"
            "40"
            "--window-padding"
            "0"
            "--container-padding"
            "2"
            "--prompt-padding"
            "1"
            "--theme"
            "border=magenta;title=cyan;greet=cyan;text=white;time=blue;prompt=green;input=white;action=black;button=black;container=black"
            "--cmd"
            "${session}"
          ];
        };
      };

      systemd.services.greetd.serviceConfig = {
        Type = "idle";
        StandardInput = "tty";
        StandardOutput = "tty";
        StandardError = "journal";
        TTYReset = true;
        TTYVHangup = true;
        TTYVTDisallocate = true;
      };

      console = {
        earlySetup = true;
        packages = [ pkgs.uw-ttyp0 ];
        font = "t0-22-uni.psf";
        colors =
          let
            c = name: lib.removePrefix "#" config.host.theming.scheme.${name};
          in
          map c [
            "base00"
            "base08"
            "base0B"
            "base0A"
            "base0D"
            "base0E"
            "base0C"
            "base05"
            "base03"
            "base08"
            "base0B"
            "base0A"
            "base0D"
            "base0E"
            "base0C"
            "base07"
          ];
      };
    };
}
