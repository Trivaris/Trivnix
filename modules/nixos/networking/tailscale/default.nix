{
  flake.nixosModules.networking-tailscale =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      tsPreferences = config.host.preferences.tailscale;
    in
    {
      options.host.preferences.tailscale = {
        enable = lib.mkEnableOption "Tailscale client";
        exitNode = lib.mkEnableOption "This node as an exit node";
        loginServer = lib.mkOption {
          type = lib.types.str;
          description = "URL of the Headscale server";
        };
        operator = lib.mkOption {
          type = lib.types.str;
          description = "Username of the operator";
        };
      };

      config = lib.mkIf tsPreferences.enable {
        environment.systemPackages = [ pkgs.trayscale ];
        networking.firewall.trustedInterfaces = [ "tailscale0" ];
        sops.secrets."tailscale/auth-key" = {
          sopsFile = config.host.private.secrets.commonSecretsFile;
          owner = "root";
          group = "root";
        };

        services.tailscale = {
          enable = true;
          openFirewall = true;
          useRoutingFeatures = if tsPreferences.exitNode then "both" else "client";
          authKeyFile = config.sops.secrets."tailscale/auth-key".path;
          extraUpFlags = [
            "--login-server=${tsPreferences.loginServer}"
            "--accept-routes"
            "--operator=${tsPreferences.operator}"
          ];
          extraSetFlags = lib.optionals tsPreferences.exitNode [
            "--advertise-exit-node"
          ];
        };
      };
    };
}
