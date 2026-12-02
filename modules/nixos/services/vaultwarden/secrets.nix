{
  flake.nixosModules.services-vaultwarden =
    {
      config,
      lib,
      ...
    }:
    let
      vaultwardenPreferences = config.host.preferences.vaultwarden;
    in
    {
      config.sops = lib.mkIf vaultwardenPreferences.enable {
        secrets = {
          "vaultwarden/admin-token" = {
            sopsFile = config.host.private.secrets.commonSecretsFile;
            owner = "vaultwarden";
            group = "vaultwarden";
          };

          "vaultwarden/mail-password" = {
            sopsFile = config.host.private.secrets.hostSecretsFile;
            owner = "vaultwarden";
            group = "vaultwarden";
          };
        };
        templates."vaultwarden.env" = {
          restartUnits = [ "vaultwarden.service" ];
          content = ''
            ADMIN_TOKEN=${config.sops.placeholder."vaultwarden/admin-token"}
          '';
        };
      };
    };
}
